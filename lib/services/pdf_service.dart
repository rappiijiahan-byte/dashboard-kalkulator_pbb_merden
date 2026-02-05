import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/pbb_model.dart';

class PdfService {
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');

  Future<Uint8List> generateReceipt({
    required List<PbbCalculation> items,
    required double totalBayar,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              pw.SizedBox(height: 24),
              pw.Text(
                'TANDA TERIMA PEMBAYARAN PBB',
                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Tanggal Cetak: ${dateFormat.format(DateTime.now())}'),
              pw.SizedBox(height: 24),
              _buildTable(items),
              pw.SizedBox(height: 24),
              _buildTotal(totalBayar),
              pw.SizedBox(height: 48),
              _buildFooter(),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('PEMERINTAH KABUPATEN BANJARNEGARA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.Text('KECAMATAN PURWANEGARA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text('DESA MERDEN', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildTable(List<PbbCalculation> items) {
    return pw.TableHelper.fromTextArray(
      headers: ['NO', 'NOP', 'NAMA WP', 'TAHUN', 'POKOK', 'DENDA', 'TOTAL'],
      data: List<List<String>>.generate(
        items.length,
        (index) {
          final item = items[index];
          return [
            (index + 1).toString(),
            item.nop,
            item.namaWP,
            item.tahunPajak.toString(),
            currencyFormat.format(item.pokokPajak),
            currencyFormat.format(item.denda),
            currencyFormat.format(item.total),
          ];
        },
      ),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
      cellAlignment: pw.Alignment.centerLeft,
      cellAlignments: {
        0: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.centerRight,
        5: pw.Alignment.centerRight,
        6: pw.Alignment.centerRight,
      },
    );
  }

  pw.Widget _buildTotal(double total) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text('TOTAL BAYAR: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
          pw.Text(
            currencyFormat.format(total),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: PdfColors.blue800),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text('Petugas Pemungut,', style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 60),
            pw.Text('( ........................... )', style: const pw.TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );
  }
}
