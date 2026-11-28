import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/case_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/print_service.dart';
import 'case_form_screen.dart';

class CasesScreen extends StatefulWidget {
  final bool onlyConcernedUs;
  const CasesScreen({super.key, required this.onlyConcernedUs});

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  List<CaseModel> _cases = [];
  String _searchQuery = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCases();
  }

  Future<void> _loadCases() async {
    setState(() => _loading = true);
    final list = await DatabaseService.instance.getCases(onlyConcernedUs: widget.onlyConcernedUs);
    setState(() {
      _cases = list;
      _loading = false;
    });
  }

  Future<void> _askExecutionDialog(CaseModel item) async {
    bool executed = item.decisionExecuted;
    final notesCtrl = TextEditingController(text: item.executionNotes);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('السؤال عن تنفيذ القرار'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('القضية رقم ${item.caseNumber} لسنة ${item.caseYear}'),
              const SizedBox(height: 6),
              Text('القرار: ${item.decision}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('هل تم تنفيذ القرار؟'),
                value: executed,
                onChanged: (val) => setDialogState(() => executed = val),
              ),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات التنفيذ / الإجراءات',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الحالة')),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final updated = item.copyWith(
        decisionExecuted: executed,
        executionNotes: notesCtrl.text.trim(),
      );
      await DatabaseService.instance.updateCase(updated);
      _loadCases();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _cases.where((c) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim();
      return c.caseNumber.contains(q) ||
          c.caseYear.contains(q) ||
          c.plaintiff.contains(q) ||
          c.defendant.contains(q) ||
          c.courtName.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onlyConcernedUs ? 'القرارات التي المعني بها: نحن' : 'سجل القضايا والأتعاب'),
        actions: [
          IconButton(
            tooltip: 'تصدير القائمة للطباعة',
            icon: const Icon(Icons.print),
            onPressed: filtered.isEmpty
                ? null
                : () => PrintService.printCasesList(
                      filtered,
                      title: widget.onlyConcernedUs
                          ? 'القرارات التي المعني بها نحن'
                          : 'قائمة القضايا والجلسات والأتعاب',
                    ),
          ),
        ],
      ),
      floatingActionButton: widget.onlyConcernedUs
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                final saved = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const CaseFormScreen()),
                );
                if (saved == true) _loadCases();
              },
              icon: const Icon(Icons.add),
              label: const Text('إضافة قضية'),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث برقم القضية، السنة، المدعي، المدعى عليه، أو المحكمة...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('لا توجد قضايا مسجلة حالياً'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'قضية رقم ${item.caseNumber} لسنة ${item.caseYear}',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                      Chip(label: Text('المعني: ${item.decisionParty}')),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text('المدعي: ${item.plaintiff}  |  المدعى عليه: ${item.defendant}'),
                                  Text('المحكمة: ${item.courtName}'),
                                  Text('موعد الجلسة: ${DateFormat('yyyy/MM/dd').format(item.hearingDate)}'
                                      '${item.nextHearingDate != null ? '  |  القادمة: ${DateFormat('yyyy/MM/dd').format(item.nextHearingDate!)}' : ''}'),
                                  const Divider(),
                                  Text('القرار: ${item.decision}'),
                                  const SizedBox(height: 6),
                                  Text(
                                    'الأتعاب: ${item.totalFees.toStringAsFixed(0)} | '
                                    'الواصلات: ${item.paidAmount.toStringAsFixed(0)} | '
                                    'المتبقي: ${item.remainingAmount.toStringAsFixed(0)}',
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  if (item.feesArrangement.isNotEmpty)
                                    Text('تنظيم الأتعاب: ${item.feesArrangement}'),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => _askExecutionDialog(item),
                                        icon: Icon(
                                          item.decisionExecuted ? Icons.check_circle : Icons.help_outline,
                                          color: item.decisionExecuted ? Colors.green : Colors.orange,
                                        ),
                                        label: Text(item.decisionExecuted ? 'تم التنفيذ' : 'السؤال عن التنفيذ'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () async {
                                          await NotificationService.instance.scheduleDayBeforeHearingAt4PM(item);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('تم جدولة التنبيه قبل الجلسة بيوم الساعة 4:00 مساءً'),
                                              ),
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.alarm),
                                        label: const Text('تنبيه 4 عصراً'),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed: () async {
                                          final saved = await Navigator.push<bool>(
                                            context,
                                            MaterialPageRoute(builder: (_) => CaseFormScreen(existingCase: item)),
                                          );
                                          if (saved == true) _loadCases();
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () async {
                                          if (item.id != null) {
                                            await DatabaseService.instance.deleteCase(item.id!);
                                            _loadCases();
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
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
