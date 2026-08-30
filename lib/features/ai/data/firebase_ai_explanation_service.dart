import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

class AiTutorException implements Exception {
  const AiTutorException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Sends tutor prompts through Firebase AI Logic instead of a Gemini API key
/// stored in the Flutter app.
class FirebaseAiExplanationService {
  FirebaseAiExplanationService({GenerativeModel? model})
    : _model =
          model ??
          FirebaseAI.googleAI(
            appCheck: FirebaseAppCheck.instance,
          ).generativeModel(model: _defaultModel);

  static const _defaultModel = 'gemini-3.7-flash';
  final GenerativeModel _model;

  Future<String> chat(String prompt) => _respond(prompt, maxOutputTokens: 1024);

  Future<String> _respond(String prompt, {required int maxOutputTokens}) async {
    GenerateContentResponse response;
    try {
      response = await _generate(prompt, maxOutputTokens: maxOutputTokens);
    } on FirebaseAIException catch (firstError) {
      if (!_isTemporaryFailure(firstError)) {
        throw AiTutorException(_friendlyFirebaseMessage(firstError));
      }
      await Future<void>.delayed(const Duration(seconds: 1));
      try {
        response = await _generate(prompt, maxOutputTokens: maxOutputTokens);
      } on FirebaseAIException catch (retryError) {
        throw AiTutorException(_friendlyFirebaseMessage(retryError));
      }
    }

    try {
      final explanation = response.text?.trim();
      if (explanation == null || explanation.isEmpty) {
        throw const AiTutorException(
          'Firebase AI returned no explanation. Please try again.',
        );
      }
      return explanation;
    } on FirebaseAIException catch (error) {
      throw AiTutorException(_friendlyFirebaseMessage(error));
    }
  }

  Future<GenerateContentResponse> _generate(
    String prompt, {
    required int maxOutputTokens,
  }) => _model
      .generateContent(
        [Content.text(prompt)],
        generationConfig: GenerationConfig(
          temperature: 0.2,
          maxOutputTokens: maxOutputTokens,
        ),
      )
      .timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw const AiTutorException(
          'The AI request timed out. Check that the emulator has internet '
          'access, then try again.',
        ),
      );

  bool _isTemporaryFailure(FirebaseAIException error) {
    final message = error.message.toLowerCase();
    return message.contains('"code": 503') ||
        message.contains('unavailable') ||
        message.contains('deadline expired');
  }

  String _friendlyFirebaseMessage(FirebaseAIException error) {
    final message = error.message.toLowerCase();
    if (message.contains('not enabled') ||
        message.contains('firebase ai logic')) {
      return 'Firebase AI Logic is not enabled for this Firebase project. '
          'Open Firebase Console → Build → Firebase AI Logic, complete Get '
          'started, then try again.';
    }
    if (message.contains('quota') || message.contains('resource exhausted')) {
      return 'The Firebase AI quota has been reached. Please try again later.';
    }
    if (_isTemporaryFailure(error)) {
      return 'Firebase AI is temporarily unavailable. Please try again in a '
          'moment.';
    }
    if (error is UnsupportedUserLocation) {
      return 'Firebase AI Logic is not available from this location.';
    }
    return error.message;
  }
}
