import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/case_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class CaseFormScreen extends StatefulWidget {
  final CaseModel? existingCase;
  const CaseFormScreen({super.key, this.existingCase});

  @override
  State<CaseFormScreen> createState() => _CaseFormScreenState();
}

class _CaseFormScreenState extends State<CaseFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _caseNumberCtrl;
  late TextEditingController _caseYearCtrl;
  late TextEditingController _plaintiffCtrl;
  late TextEditingController _defendantCtrl;
  late TextEditingController _decisionCtrl;
  late TextEditingController _courtNameCtrl;
  late TextEditingController _totalFeesCtrl;
  late TextEditingController _feesArrangementCtrl;
  late TextEditingController _paidAmountCtrl;
  late TextEditingController _executionNotesCtrl;

  late DateTime _hearingDate;
  DateTime? _nextHearingDate;
  String _decisionParty = 'نحن';
  bool _decisionExecuted = false;

  @override
  void initState() {
    super.initState();
    final c = widget.existingCase;
    _caseNumberCtrl = TextEditingController(text: c?.caseNumber ?? '');
    _caseYearCtrl = TextEditingController(text: c?.caseYear ?? '2026');
    _plaintiffCtrl = TextEditingController(text: c?.plaintiff ?? '');
    _defendantCtrl = TextEditingController(text: c?.defendant ?? '');
    _decisionCtrl = TextEditingController(text: c?.decision ?? '');
    _courtNameCtrl = TextEditingController(text: c?.courtName ?? '');
    _totalFeesCtrl = TextEditingController(text: c != null ? c.totalFees.toString() : '0');
    _feesArrangementCtrl = TextEditingController(text: c?.feesArrangement ?? '');
    _paidAmountCtrl = TextEditingController(text: c != null ? c.paidAmount.toString() : '0');
    _executionNotesCtrl = TextEditingController(text: c?.executionNotes ?? '');

    _hearingDate = c?.hearingDate ?? DateTime.now();
    _nextHearingDate = c?.nextHearingDate;
    _decisionParty = c?.decisionParty ?? 'نحن';
    _decisionExecuted = c?.decisionExecuted ?? false;
  }

  double get _remaining {
    final total = double.tryParse(_totalFeesCtrl.text) ?? 0;
    final paid = double.tryParse(_paidAmountCtrl.text) ?? 0;
    return (total - paid).clamp(0, double.infinity);
  }

  Future<void> _pickDate({required bool isNext}) async {
    final initial = isNext ? (_nextHearingDate ?? DateTime.now()) : _hearingDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    );
    if (picked != null) {
      setState(() {
        if (isNext) {
          _nextHearingDate = picked;
        } else {
          _hearingDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final model = CaseModel(
      id: widget.existingCase?.id,
      caseNumber: _caseNumberCtrl.text.trim(),
      caseYear: _caseYearCtrl.text.trim(),
      plaintiff: _plaintiffCtrl.text.trim(),
      defendant: _defendantCtrl.text.trim(),
      hearingDate: _hearingDate,
      decision: _decisionCtrl.text.trim(),
      decisionParty: _decisionParty,
      nextHearingDate: _nextHearingDate,
      courtName: _courtNameCtrl.text.trim(),
      totalFees: double.tryParse(_totalFeesCtrl.text.trim()) ?? 0,
      feesArrangement: _feesArrangementCtrl.text.trim(),
      paidAmount: double.tryParse(_paidAmountCtrl.text.trim()) ?? 0,
      decisionExecuted: _decisionExecuted,
      executionNotes: _executionNotesCtrl.text.trim(),
    );

    int savedId = model.id ?? 0;
    if (widget.existingCase == null) {
      savedId = await DatabaseService.instance.insertCase(model);
    } else {
      await DatabaseService.instance.updateCase(model);
    }

    await NotificationService.instance.scheduleDayBeforeHearingAt4PM(model.copyWith(id: savedId));

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingCase == null ? 'إضافة قضية جديدة' : 'تعديل بيانات القضية'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _caseNumberCtrl,
                    decoration: const InputDecoration(labelText: 'رقم القضية', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _caseYearCtrl,
                    decoration: const InputDecoration(labelText: 'لسنة', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _plaintiffCtrl,
              decoration: const InputDecoration(labelText: 'المدعي', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _defendantCtrl,
              decoration: const InputDecoration(labelText: 'المدعى عليه', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _courtNameCtrl,
              decoration: const InputDecoration(labelText: 'اسم المحكمة', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text('موعد الجلسة: ${DateFormat('yyyy/MM/dd').format(_hearingDate)}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _pickDate(isNext: false),
            ),
            ListTile(
              title: Text(
                _nextHearingDate == null
                    ? 'موعد الجلسة القادمة: غير محدد'
                    : 'موعد الجلسة القادمة: ${DateFormat('yyyy/MM/dd').format(_nextHearingDate!)}',
              ),
              trailing: const Icon(Icons.event),
              onTap: () => _pickDate(isNext: true),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _decisionCtrl,
              decoration: const InputDecoration(labelText: 'القرار', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _decisionParty,
              decoration: const InputDecoration(labelText: 'المعني بالقرار', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'نحن', child: Text('نحن')),
                DropdownMenuItem(value: 'الطرف الآخر', child: Text('الطرف الآخر')),
                DropdownMenuItem(value: 'المحكمة', child: Text('المحكمة')),
              ],
              onChanged: (v) => setState(() => _decisionParty = v ?? 'نحن'),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('هل تم تنفيذ القرار؟'),
              value: _decisionExecuted,
              onChanged: (v) => setState(() => _decisionExecuted = v),
            ),
            TextFormField(
              controller: _executionNotesCtrl,
              decoration: const InputDecoration(labelText: 'تفاصيل / متابعة تنفيذ القرار', border: OutlineInputBorder()),
            ),
            const Divider(height: 28),
            const Text('الأتعاب والحسابات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextFormField(
              controller: _totalFeesCtrl,
              decoration: const InputDecoration(labelText: 'إجمالي الأتعاب', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _feesArrangementCtrl,
              decoration: const InputDecoration(labelText: 'تنظيم الأتعاب (الدفعات / الاتفاق)', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _paidAmountCtrl,
              decoration: const InputDecoration(labelText: 'الواصلات (المدفوع)', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blueGrey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'المتبقي: ${_remaining.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('حفظ وجدولة التنبيه'),
            ),
          ],
        ),
      ),
    );
  }
}
