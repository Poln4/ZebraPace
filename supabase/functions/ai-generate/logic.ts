// Pure logic for the ai-generate Edge Function — no Deno or network APIs,
// so it can be tested on its own (see logic_test.ts).
//
// The server owns the instructions for every task. Apps send only the
// facts, never a prompt, so the function can't be used as a general
// chatbot paid with someone's credits, and the "never interpret" rules
// can't be changed from a phone.

export const MODEL = "claude-haiku-5-5";

/// Same cap as ZebraUp's kNarrativeFactsMaxChars (narrative_summary.dart).
export const MAX_FACTS_CHARS = 6000;

export const LANGUAGES = ["es", "en", "zh", "pt"] as const;
export type Language = (typeof LANGUAGES)[number];

/// Tasks this function knows, each with its own server-side instructions.
export const TASKS = ["zebraup_narrative", "zebrapace_weekly"] as const;
export type Task = (typeof TASKS)[number];

/// Tasks with one free use per account per week (UTC, Monday start)
/// before credits are spent (migration 013). Decided 2026-12-03 for
/// ZebraPace's weekly summary; ZebraUp's narrative is credits only.
export const FREE_WEEKLY_TASKS: readonly Task[] = ["zebrapace_weekly"];

/// Monday 00:00 UTC of the week after [now], as an ISO string — when the
/// next free weekly use becomes available.
export function nextFreeWeekStart(now: Date): string {
  const day = now.getUTCDay(); // 0 = Sunday
  const daysToMonday = ((8 - day) % 7) || 7;
  const next = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() + daysToMonday));
  return next.toISOString();
}

export type GenerateRequest = {
  task: Task;
  language: Language;
  facts: string;
};

/// Checks the body an app sent. Returns the request, or an error code for
/// a 400. Never echoes the facts back.
export function parseRequest(body: unknown): GenerateRequest | { error: string } {
  if (!body || typeof body !== "object") return { error: "bad_body" };
  const b = body as Record<string, unknown>;
  if (!TASKS.includes(b.task as Task)) return { error: "unknown_task" };
  if (!LANGUAGES.includes(b.language as Language)) return { error: "bad_language" };
  if (typeof b.facts !== "string") return { error: "no_facts" };
  const facts = b.facts.trim();
  if (facts.length === 0) return { error: "no_facts" };
  if (facts.length > MAX_FACTS_CHARS) return { error: "facts_too_long" };
  return { task: b.task as Task, language: b.language as Language, facts };
}

function languageName(code: Language): string {
  switch (code) {
    case "en":
      return "English";
    case "zh":
      return "Traditional Chinese (Taiwan)";
    case "pt":
      return "Brazilian Portuguese";
    default:
      return "neutral Latin American Spanish";
  }
}

/// MIRROR of ZebraUp's buildNarrativeInstructions (lib/services/
/// narrative_summary.dart), which the free on-device version uses. Keep
/// the two identical: the cloud summary must follow the same rules.
export function narrativeInstructions(language: Language): string {
  const genderNote = language === "es" || language === "pt"
    ? " Avoid words that mark gender: describe what happened, not how " +
      'the person is (for example "tuve mucho cansancio", not ' +
      '"estuve cansada").'
    : "";
  return `You help a person with a rare, complex chronic condition get ready for a medical appointment. Write a short summary of their own health log, in the first person, as if they wrote it, for their doctor to read in under a minute.

Rules:
- Use only the facts given. Never add symptoms, numbers, dates, causes or events. Keep every number exactly as given.
- Do not interpret. No diagnoses, no possible causes, no advice, no predictions, and no words like "suggests", "indicates", "may be due to" or "worrying".
- Plain, calm language. No headings, no lists, no markdown. Two to four short paragraphs, under 220 words in total.
- Start with the most frequent or most intense symptoms, then medications, then anything else that stands out, such as ER visits, falls or long episodes. Leave out topics with no data.
- Intensity uses a 0 to 4 scale (0 none, 4 very intense). Say it in words, not as a score.
- No greeting and no sign-off.
- Write in ${languageName(language)}.${genderNote}`;
}

/// MIRROR of ZebraUp's buildNarrativePrompt.
export function narrativePrompt(facts: string): string {
  return `Facts from the health log:\n${facts}\nWrite the summary now.`;
}

/// ZebraPace's weekly look-back, written TO the person (second person),
/// about their own pacing log. Business plan § 3: the AI may summarize
/// the week and encourage, but never decides to raise the load and never
/// overrides a ceiling or post-exertional-malaise warning.
export function zebrapaceWeeklyInstructions(language: Language): string {
  const genderNote = language === "es" || language === "pt"
    ? " Avoid words that mark gender: describe what happened, not how " +
      'the person is (for example "tuviste días de mucho cansancio", not ' +
      '"estuviste cansada").'
    : "";
  return `You help a person who paces their energy (Ehlers-Danlos syndrome, post-exertional malaise or dysautonomia) look back on their past week. Write a short, warm summary of their own pacing log, speaking to them as "you".

Rules:
- Use only the facts given. Never add symptoms, numbers, dates, causes or events. Keep every number exactly as given.
- Do not interpret medically. No diagnoses, no possible causes, no predictions, and no words like "suggests", "indicates" or "worrying".
- Never suggest doing more: no raising steps, goals or load, no pushing through, no "you could try more next week". Never downplay or contradict a caution-line or crash warning. Do not give advice of any kind.
- Rest days and flare days count as showing up for yourself. Never frame them, or a low-step day, as a failure. No guilt and no "should".
- Body and mental scores use a 1 to 5 scale (1 hardest, 5 best). Say them in words, not as numbers.
- Plain, calm language. No headings, no lists, no markdown. Two or three short paragraphs, under 180 words in total.
- Start with how the week went overall, then rest and flare days and any soreness checks that looked like a possible crash. Leave out topics with no data.
- End with one sentence that appreciates something the person actually did this week, such as logging, resting or pacing. Not about future performance.
- No greeting and no sign-off.
- Write in ${languageName(language)}.${genderNote}`;
}

export function zebrapaceWeeklyPrompt(facts: string): string {
  return `Facts from this week's pacing log:\n${facts}\nWrite the summary now.`;
}

export function promptFor(req: GenerateRequest): { system: string; user: string } {
  switch (req.task) {
    case "zebraup_narrative":
      return {
        system: narrativeInstructions(req.language),
        user: narrativePrompt(req.facts),
      };
    case "zebrapace_weekly":
      return {
        system: zebrapaceWeeklyInstructions(req.language),
        user: zebrapaceWeeklyPrompt(req.facts),
      };
  }
}

/// The text of a model response, or null when there's nothing usable.
export function textFromContent(content: Array<{ type: string; text?: string }>): string | null {
  const text = content
    .filter((b) => b.type === "text" && typeof b.text === "string")
    .map((b) => b.text!)
    .join("")
    .trim();
  return text.length > 0 ? text : null;
}

/// Bearer token from an Authorization header, or null.
export function bearerToken(header: string | null): string | null {
  if (!header) return null;
  const m = /^Bearer\s+(.+)$/i.exec(header.trim());
  return m ? m[1] : null;
}
