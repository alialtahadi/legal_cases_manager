class LawDocumentModel {
  final int? id;
  final String title;
  final String filePath;
  final String extractedText;
  final DateTime addedAt;

  LawDocumentModel({
    this.id,
    required this.title,
    required this.filePath,
    required this.extractedText,
    required this.addedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'filePath': filePath,
      'extractedText': extractedText,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory LawDocumentModel.fromMap(Map<String, dynamic> map) {
    return LawDocumentModel(
      id: map['id'] as int?,
      title: map['title'] ?? '',
      filePath: map['filePath'] ?? '',
      extractedText: map['extractedText'] ?? '',
      addedAt: DateTime.tryParse(map['addedAt'] ?? '') ?? DateTime.now(),
    );
  }
}
