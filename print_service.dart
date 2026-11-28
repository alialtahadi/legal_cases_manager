import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/case_model.dart';

class PrintService {
  static Future<void> printCasesList(List<CaseModel> cases, {String title = 'قائمة القضايا والجلسات'}) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.cairoRegular();
    final boldFont = await PdfGoogleFonts.cairoBold();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: font, bold: boldFont),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text('تاريخ التصدير: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}'),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: [
              'رقم القضية / السنة',
              'المدعي',
              'المدعى عليه',
              'المحكمة',
              'موعد الجلسة',
              'القرار',
              'المعني بالقرار',
              'الجلسة القادمة',
              'الأتعاب / المتبقي',
            ],
            data: cases.map((c) {
              final hDate = DateFormat('yyyy/MM/dd').format(c.hearingDate);
              final nDate = c.nextHearingDate != null
                  ? DateFormat('yyyy/MM/dd').format(c.nextHearingDate!)
                  : '-';
              return [
                '${c.caseNumber} / ${c.caseYear}',
                c.plaintiff,
                c.defendant,
                c.courtName,
                hDate,
                c.decision,
                c.decisionParty,
                nDate,
                '${c.totalFees.toStringAsFixed(0)} / ${c.remainingAmount.toStringAsFixed(0)}',
              ];
            }).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }
}
