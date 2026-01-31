import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class ExportHelper {
  // 1. EXPORT KE PDF (Langsung Print/Save)
  static Future<void> exportToPdf(
    List<Map<String, dynamic>> transactions,
  ) async {
    final pdf = pw.Document();
    final formatCurrency = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              "Laporan Transaksi MyFinance",
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Tanggal', 'Judul', 'Kategori', 'Tipe', 'Jumlah'],
            data: transactions.map((item) {
              return [
                item['date'] ?? '-',
                item['title'] ?? '-',
                item['category'] ?? '-',
                item['type'] == 'in' ? 'Pemasukan' : 'Pengeluaran',
                formatCurrency.format(item['amount'] ?? 0),
              ];
            }).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // 2. EXPORT KE EXCEL (.xlsx)
  static Future<String> exportToExcel(
    List<Map<String, dynamic>> transactions,
  ) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Laporan Transaksi'];
    excel.delete('Sheet1'); // Hapus sheet default

    // Header - Menggunakan TextCellValue
    sheetObject.appendRow([
      TextCellValue('Tanggal'),
      TextCellValue('Judul'),
      TextCellValue('Kategori'),
      TextCellValue('Tipe'),
      TextCellValue('Jumlah'),
    ]);

    // Data
    for (var item in transactions) {
      sheetObject.appendRow([
        TextCellValue(item['date']?.toString() ?? '-'),
        TextCellValue(item['title']?.toString() ?? '-'),
        TextCellValue(item['category']?.toString() ?? '-'),
        TextCellValue(item['type'] == 'in' ? 'Pemasukan' : 'Pengeluaran'),
        IntCellValue(item['amount'] ?? 0), // Gunakan IntCellValue untuk angka
      ]);
    }

    // Simpan ke direktori dokumen perangkat
    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        "Laporan_Keuangan_${DateTime.now().millisecondsSinceEpoch}.xlsx";
    final file = File("${directory.path}/$fileName");

    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }

    return file.path;
  }
}
