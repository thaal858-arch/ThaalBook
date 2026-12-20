import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/pos_kot.dart';
import '../models/pos_order.dart';
import '../models/pos_table.dart';

enum PosThermalWidth { mm58, mm80 }

class PosKotPrintService {
  Future<void> printKot({
    required PosKot kot,
    required PosOrder order,
    required PosThermalWidth width,
    PosTable? table,
  }) async {
    final pageWidth = width == PosThermalWidth.mm58 ? 58.0 : 80.0;
    final page = PdfPageFormat(
      pageWidth * PdfPageFormat.mm,
      250 * PdfPageFormat.mm,
      marginAll: 3 * PdfPageFormat.mm,
    );
    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: page,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text(
                'KITCHEN ORDER TICKET',
                style: pw.TextStyle(
                  fontSize: width == PosThermalWidth.mm58 ? 10 : 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Divider(),
            pw.Text('KOT: ${kot.kotNumber}'),
            pw.Text('Type: ${_orderType(order.orderType)}'),
            if (table != null) pw.Text('Table: ${table.name}'),
            pw.Text('Time: ${_timestamp(kot.createdAt)}'),
            if (kot.isDelta) pw.Text('DELTA KOT'),
            pw.Divider(),
            for (final item in kot.items) ...[
              pw.Text(
                '${item.quantity} x ${item.itemName}'
                '${item.variantName == null ? '' : ' (${item.variantName})'}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              if (item.specialNote.trim().isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 8, bottom: 3),
                  child: pw.Text('Note: ${item.specialNote}'),
                ),
            ],
            pw.Divider(),
            pw.Text('Order: ${order.orderNumber}'),
            pw.Text('Amounts in Rs.'),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(
      name: 'KOT-${kot.kotNumber}.pdf',
      onLayout: (_) async => document.save(),
    );
  }

  String _orderType(PosOrderType type) {
    switch (type) {
      case PosOrderType.dineIn:
        return 'DINE-IN';
      case PosOrderType.takeaway:
        return 'TAKEAWAY';
      case PosOrderType.delivery:
        return 'DELIVERY';
    }
  }

  String _timestamp(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}
