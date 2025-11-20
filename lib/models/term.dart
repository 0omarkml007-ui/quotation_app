// lib/models/term.dart

class Term {
  String text;
  bool isSelected;

  Term({
    required this.text,
    this.isSelected = false,
  });

  // Data ko Map (JSON jaisa) mein convert karne ke liye
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isSelected': isSelected,
    };
  }

  // Map (JSON jaisa) se wapas Term object bananay ke liye
  factory Term.fromJson(Map<String, dynamic> json) {
    return Term(
      text: json['text'] ?? '',
      isSelected: json['isSelected'] ?? false,
    );
  }
}
