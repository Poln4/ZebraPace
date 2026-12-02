// Cloud AI, paid with credits (business_plan.md § 4.5; ZebraUp's
// docs/design_decisions/monetization_implementation.md § 3.6).
//
// Flow for every request:
//   1. The caller must be signed in (Supabase verifies the JWT; we read
//      the user id from it).
//   2. The body is checked: a known task, a language, and facts within
//      the size cap. Apps never send instructions — the server owns them
//      (logic.ts).
//   3. One credit is spent atomically (spend_ai_credit, migration 012)
//      BEFORE calling the model. No credit, no call.
//   4. Claude Haiku 5.5 drafts the text. If the call fails, or the model
//      declines, the credit is given back (refund_ai_credit).
//
// Nothing is stored: no prompt, no output. Nothing about the request is
// logged except error types — never the facts or the text.
//
// Deploy with JWT verification ON (the default).
//
// Secrets (Dashboard → Edge Functions → Secrets):
//   ANTHROPIC_API_KEY   Anthropic API key. Lives only here, never in an app.
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided automatically.

import Anthropic from "npm:@anthropic-ai/sdk@1.5.0";
import { createClient } from "jsr:@supabase/supabase-js@2";
import { bearerToken, MODEL, parseRequest, promptFor, textFromContent } from "./logic.ts";

const supabase = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);
const apiKey = Deno.env.get("ANTHROPIC_API_KEY") ?? "";
const anthropic = new Anthropic({ apiKey, maxRetries: 1, timeout: 60_000 });

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  if (!apiKey) {
    console.error("ai-generate: ANTHROPIC_API_KEY not set");
    return json(500, { error: "not_configured" });
  }

  const token = bearerToken(req.headers.get("Authorization"));
  if (!token) return json(401, { error: "signed_out" });
  const { data: auth, error: authError } = await supabase.auth.getUser(token);
  const userId = auth?.user?.id;
  if (authError || !userId) return json(401, { error: "signed_out" });

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return json(400, { error: "bad_body" });
  }
  const parsed = parseRequest(body);
  if ("error" in parsed) return json(400, { error: parsed.error });

  const { data: spent, error: spendError } = await supabase.rpc("spend_ai_credit", {
    p_user_id: userId,
  });
  if (spendError) {
    console.error("ai-generate: spend failed", spendError.code);
    return json(500, { error: "failed" });
  }
  if (typeof spent !== "number" || spent < 0) {
    return json(402, { error: "no_credits", balance: 0 });
  }

  const refund = async (): Promise<number | null> => {
    const { data, error } = await supabase.rpc("refund_ai_credit", { p_user_id: userId });
    if (error) {
      console.error("ai-generate: refund failed", error.code);
      return null;
    }
    return typeof data === "number" ? data : null;
  };

  const { system, user } = promptFor(parsed);
  try {
    const response = await anthropic.messages.create({
      model: MODEL,
      max_tokens: 4000,
      output_config: { effort: "low" },
      system,
      messages: [{ role: "user", content: user }],
    });

    if (response.stop_reason === "refusal") {
      const balance = await refund();
      console.error("ai-generate: refusal", response.stop_details?.category ?? null);
      return json(422, { error: "refused", balance });
    }
    const text = textFromContent(response.content);
    if (!text) {
      const balance = await refund();
      console.error("ai-generate: empty response", response.stop_reason);
      return json(502, { error: "failed", balance });
    }
    return json(200, { text, balance: spent });
  } catch (e) {
    const balance = await refund();
    if (e instanceof Anthropic.RateLimitError || e instanceof Anthropic.InternalServerError) {
      console.error("ai-generate: model busy", e.status);
      return json(503, { error: "busy", balance });
    }
    if (e instanceof Anthropic.APIError) {
      console.error("ai-generate: model error", e.status);
      return json(502, { error: "failed", balance });
    }
    console.error("ai-generate: unexpected error", e instanceof Error ? e.name : "unknown");
    return json(502, { error: "failed", balance });
  }
});
