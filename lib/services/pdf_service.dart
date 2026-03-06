import 'package:flutter/services.dart'; // 🪄 استدعاء خدمات النظام لقراءة الملفات
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/sale_model.dart';

class PdfInvoiceService {
  static pw.Font? _arabicFont;

  static Future<void> generateAndPrintInvoice(SaleModel sale) async {
    final pdf = pw.Document();

    // ⚡ السحر الأوفلاين: قراءة الخط من داخل ملفات التطبيق مباشرة!
    if (_arabicFont == null) {
      final fontData = await rootBundle.load('assets/fonts/cairo.ttf');
      _arabicFont = pw.Font.ttf(fontData);
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: _arabicFont!),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text('Online Phone', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text('للهواتف المحمولة والإلكترونيات', style: const pw.TextStyle(fontSize: 12)),
              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('رقم الفاتورة: #${sale.id}'),
                  pw.Text(sale.date.substring(0, 10)),
                ],
              ),
              if (sale.customerName != null)
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text('العميل: ${sale.customerName}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),

              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text('المشتريات:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 5),
              pw.Text(sale.productsSummary, style: const pw.TextStyle(fontSize: 14)),
              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('الإجمالي:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('${sale.totalAmount} ريال', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('المدفوع:'),
                  pw.Text('${sale.amountPaid} ريال'),
                ],
              ),
              if (sale.remainingAmount > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('المتبقي (دين):', style: pw.TextStyle(color: PdfColors.red)),
                    pw.Text('${sale.remainingAmount} ريال', style: pw.TextStyle(color: PdfColors.red, fontWeight: pw.FontWeight.bold)),
                  ],
                ),

              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 10),
              pw.Text('شكراً لزيارتكم! 🙏', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Invoice_${sale.id}.pdf',
    );
  }
}