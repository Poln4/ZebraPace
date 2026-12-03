import 'package:supabase_flutter/supabase_flutter.dart';

/// What came back from the ai-generate Edge Function.
sealed class AiResult {
  const AiResult();
}

class AiText extends AiResult {
  const AiText({required this.text, required this.free, this.balance, this.nextFreeAt});

  final String text;

  /// Paid by this week's free use rather than a credit.
  final bool free;

  /// Credits left after a paid use; null after a free one.
  final int? balance;
  final DateTime? nextFreeAt;
}

/// This week's free use is taken and there are no credits.
class AiNoCredits extends AiResult {
  const AiNoCredits({this.nextFreeAt});
  final DateTime? nextFreeAt;
}

enum AiFailure { signedOut, offline, busy, refused, failed }

class AiError extends AiResult {
  const AiError(this.failure);
  final AiFailure failure;
}

/// Calls ai-generate (supabase/functions/ai-generate). The app sends only
/// facts plus a task name and language; the server owns the instructions,
/// spends the free use or a credit, and stores nothing.
class AiGenerateService {
  AiGenerateService(this._client);

  final SupabaseClient _client;

  static const weeklyTask = 'zebrapace_weekly';

  Future<AiResult> generate({
    required String task,
    required String language,
    required String facts,
  }) async {
    if (_client.auth.currentSession == null) return const AiError(AiFailure.signedOut);
    try {
      final res = await _client.functions.invoke(
        'ai-generate',
        body: {'task': task, 'language': language, 'facts': facts},
      );
      return parse(res.status, res.data);
    } on FunctionException catch (e) {
      return parse(e.status, e.details);
    } catch (_) {
      // Socket/timeout: the request never reached the function, so nothing
      // was spent.
      return const AiError(AiFailure.offline);
    }
  }

  /// Pure mapping of a response, kept separate so it's testable.
  static AiResult parse(int status, Object? data) {
    final body = data is Map ? data : const {};
    DateTime? nextFree() => DateTime.tryParse(body['next_free_at'] as String? ?? '');
    if (status == 200) {
      final text = body['text'];
      if (text is! String || text.trim().isEmpty) return const AiError(AiFailure.failed);
      return AiText(
        text: text.trim(),
        free: body['free'] == true,
        balance: (body['balance'] as num?)?.toInt(),
        nextFreeAt: nextFree(),
      );
    }
    return switch (status) {
      402 => AiNoCredits(nextFreeAt: nextFree()),
      401 => const AiError(AiFailure.signedOut),
      422 => const AiError(AiFailure.refused),
      503 || 429 => const AiError(AiFailure.busy),
      _ => const AiError(AiFailure.failed),
    };
  }
}
