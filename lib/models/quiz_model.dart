import 'dart:convert';

class QuizModel {
  final String question;
  final List<String> options;
  final String answer;

  QuizModel({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      question: json['question'] as String? ?? '',
      options: List<String>.from(json['options'] ?? []),
      answer: json['answer'] as String? ?? '',
    );
  }

  factory QuizModel.fromJsonString(String jsonString) {
    final Map<String, dynamic> data = json.decode(jsonString) as Map<String, dynamic>;
    return QuizModel.fromJson(data);
  }
}
