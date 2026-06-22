import '../domain/entities/quiz_question.dart';

/// Data-layer representation of a quiz question.
///
/// Responsibility: JSON ↔ Dart mapping.  No business logic lives here.
///
/// Production upgrade path: add `@freezed` annotation + `factory QuizModel.fromJson`
/// and run `dart run build_runner build` to get immutable copyWith + equality for free.
final class QuizModel {
  const QuizModel({
    required this.question,
    required this.options,
    required this.answer,
  });

  final String question;
  final List<String> options;
  final String answer;

  factory QuizModel.fromJson(Map<String, dynamic> json) => QuizModel(
    question: json['question'] as String,
    options: List<String>.from(json['options'] as List),
    answer: json['answer'] as String,
  );

  Map<String, dynamic> toJson() => {
    'question': question,
    'options': options,
    'answer': answer,
  };

  /// Maps to domain entity — the data layer's only dependency on domain.
  QuizQuestion toDomain() => QuizQuestion(
    question: question,
    options: options,
    answer: answer,
  );
}