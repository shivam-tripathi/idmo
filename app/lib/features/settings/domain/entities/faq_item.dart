import 'package:equatable/equatable.dart';

/// FAQ item entity for help and support
class FaqItem extends Equatable {
  final String id;
  final String category;
  final String question;
  final String answer;
  final int displayOrder;

  const FaqItem({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
    required this.displayOrder,
  });

  @override
  List<Object?> get props => [
        id,
        category,
        question,
        answer,
        displayOrder,
      ];

  FaqItem copyWith({
    String? id,
    String? category,
    String? question,
    String? answer,
    int? displayOrder,
  }) {
    return FaqItem(
      id: id ?? this.id,
      category: category ?? this.category,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }
}
