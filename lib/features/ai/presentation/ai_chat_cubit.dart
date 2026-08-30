import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/firebase_ai_explanation_service.dart';

enum AiChatAuthor { tutor, learner }

class AiChatMessage extends Equatable {
  const AiChatMessage({required this.author, required this.text});

  final AiChatAuthor author;
  final String text;

  @override
  List<Object> get props => [author, text];
}

class AiChatState extends Equatable {
  const AiChatState({required this.messages, this.isSending = false});

  factory AiChatState.initial() => const AiChatState(
    messages: [
      AiChatMessage(
        author: AiChatAuthor.tutor,
        text:
            'Hi! I am your AlgoVision tutor. Ask me about any DSA concept, '
            'algorithm, complexity, or interview question.',
      ),
    ],
  );

  final List<AiChatMessage> messages;
  final bool isSending;

  @override
  List<Object> get props => [messages, isSending];
}

class AiChatCubit extends Cubit<AiChatState> {
  AiChatCubit({FirebaseAiExplanationService? service})
    : _service = service ?? FirebaseAiExplanationService(),
      super(AiChatState.initial());

  final FirebaseAiExplanationService _service;

  Future<void> send(String input) async {
    final question = input.trim();
    if (question.isEmpty || state.isSending) return;

    final withQuestion = [
      ...state.messages,
      AiChatMessage(author: AiChatAuthor.learner, text: question),
    ];
    emit(AiChatState(messages: withQuestion, isSending: true));

    try {
      final answer = await _service.chat(_prompt(withQuestion));
      emit(
        AiChatState(
          messages: [
            ...withQuestion,
            AiChatMessage(author: AiChatAuthor.tutor, text: answer),
          ],
        ),
      );
    } on AiTutorException catch (error) {
      emit(
        AiChatState(
          messages: [
            ...withQuestion,
            AiChatMessage(author: AiChatAuthor.tutor, text: error.message),
          ],
        ),
      );
    } catch (_) {
      emit(
        AiChatState(
          messages: [
            ...withQuestion,
            const AiChatMessage(
              author: AiChatAuthor.tutor,
              text: 'I could not answer right now. Please try again.',
            ),
          ],
        ),
      );
    }
  }

  void clear() => emit(AiChatState.initial());

  String _prompt(List<AiChatMessage> messages) {
    final recent = messages.length <= 9
        ? messages
        : [messages.first, ...messages.skip(messages.length - 8)];
    final conversation = recent
        .map(
          (message) =>
              '${message.author == AiChatAuthor.learner ? 'Learner' : 'Tutor'}: ${message.text}',
        )
        .join('\n');
    return '''You are AlgoVision's friendly DSA and coding-interview tutor.
Answer the learner's latest question directly and accurately. Use simple language, teach the reasoning before giving an answer, and use a short example when useful. If asked for code, state the language you choose and explain its complexity. Do not claim you can see the learner's screen, graph, or private files unless they pasted the information into this conversation. Keep the answer focused and under 500 words.

Conversation:
$conversation''';
  }
}
