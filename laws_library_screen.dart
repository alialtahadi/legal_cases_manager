import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../models/law_document_model.dart';
import '../services/database_service.dart';
import '../services/pdf_law_service.dart';

class LawsLibraryScreen extends StatefulWidget {
  const LawsLibraryScreen({super.key});

  @override
  State<LawsLibraryScreen> createState() => _LawsLibraryScreenState();
}

class _LawsLibraryScreenState extends State<LawsLibraryScreen> {
  List<LawDocumentModel> _laws = [];
  String _searchQuery = '';
  bool _importing = false;

  @override
  void initState() {
    super.initState();
    _loadLaws();
  }

  Future<void> _loadLaws() async {
    final list = await DatabaseService.instance.getLawDocuments();
    setState(() => _laws = list);
  }

  Future<void> _pickAndAddPdf() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (res == null || res.files.single.path == null) return;

    setState(() => _importing = true);
    final path = res.files.single.path!;
    final title = res.files.single.name.replaceAll('.pdf', '');
    final extracted = await PdfLawService.extractTextFromPdf(path);

    await DatabaseService.instance.insertLawDocument(
      LawDocumentModel(
        title: title,
        filePath: path,
        extractedText: extracted,
        addedAt: DateTime.now(),
      ),
    );

    setState(() => _importing = false);
    _loadLaws();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مكتبة القوانين (PDF) والبحث')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importing ? null : _pickAndAddPdf,
        icon: const Icon(Icons.picture_as_pdf),
        label: Text(_importing ? 'جاري الفهرسة...' : 'إضافة قانون PDF'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث عن رقم مادة أو كلمة أو موضوع في القوانين...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          Expanded(
            child: _laws.isEmpty
                ? const Center(child: Text('أضف ملفات القوانين بصيغة PDF للبحث فيها بسهولة'))
                : ListView.builder(
                    itemCount: _laws.length,
                    itemBuilder: (context, index) {
                      final doc = _laws[index];
                      final snippets = PdfLawService.searchSnippets(doc.extractedText, _searchQuery);
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: ExpansionTile(
                          title: Text(doc.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            _searchQuery.trim().isEmpty
                                ? 'جاهز للبحث'
                                : 'نتائج المطابقة: ${snippets.length}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () async {
                              if (doc.id != null) {
                                await DatabaseService.instance.deleteLawDocument(doc.id!);
                                _loadLaws();
                              }
                            },
                          ),
                          children: snippets.isEmpty
                              ? [
                                  const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Text('اكتب رقم المادة أو الكلمة المفتاحية في شريط البحث أعلاه.'),
                                  ),
                                ]
                              : snippets
                                  .map(
                                    (s) => ListTile(
                                      leading: const Icon(Icons.article_outlined),
                                      title: Text(s),
                                    ),
                                  )
                                  .toList(),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
