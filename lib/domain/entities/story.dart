import 'package:equatable/equatable.dart';
import 'package:peblo_story_buddy/domain/entities/quiz_question.dart';

/// Domain entity representing a story.
///
/// Lives in the domain layer — no JSON, no framework, no serialisation.
/// The data layer maps [StoryModel] → [Story]; the domain never knows models.
///
/// [Equatable] enables value-equality without needing Freezed code-gen,
/// making unit tests trivially assertable.
final class Story extends Equatable {
  const Story({
    required this.id,
    required this.title,
    required this.content,
    required this.quiz,
  });

  final String id;
  final String title;

  /// Full narration text — passed verbatim to [StoryNarratorService.speak].
  final String content;

  final QuizQuestion quiz;

  @override
  List<Object?> get props => [id, title, content, quiz];

  @override
  String toString() => 'Story(id: $id, title: "$title")';
}