import '../../domain/entities/story.dart';
import 'quiz_model.dart';

/// Data-layer representation of a story.
///
/// Sits exclusively in the data layer — the domain sees only [Story].
/// This separation means backend schema changes only affect this file and
/// the datasource; controllers, widgets, and tests remain untouched.
final class StoryModel {
  const StoryModel({
    required this.id,
    required this.title,
    required this.content,
    required this.quiz,
  });

  final String id;
  final String title;
  final String content;
  final QuizModel quiz;

  factory StoryModel.fromJson(Map<String, dynamic> json) => StoryModel(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    quiz: QuizModel.fromJson(json['quiz'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'quiz': quiz.toJson(),
  };

  /// Converts this data model to the domain [Story] entity.
  Story toDomain() => Story(
    id: id,
    title: title,
    content: content,
    quiz: quiz.toDomain(),
  );
}