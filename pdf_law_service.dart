import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfLawService {
  static Future<String> extractTextFromPdf(String filePath) async {
    try {
      final bytes = await File(filePath).readAsBytes();
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      final String text = PdfTextExtractor(document).extractText();
      document.dispose();
      return text;
    } catch (e) {
      return '';
    }
  }

  static List<String> searchSnippets(String fullText, String query) {
    if (query.trim().isEmpty || fullText.isEmpty) return [];
    final normalizedQuery = query.trim();
    final lines = fullText.split(RegExp(r'[\r\n]+'));
    final results = <String>[];

    for (var i = 0; i < lines.length; i++) {
      if (lines[i].contains(normalizedQuery)) {
        final start = (i - 1).clamp(0, lines.length - 1);
        final end = (i + 2).clamp(0, lines.length);
        results.add(lines.sublist(start, end).join(' ').trim());
      }
      if (results.length >= 25) break;
    }
    return results;
  }
}
