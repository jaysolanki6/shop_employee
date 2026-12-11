import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class PdfHelper {
  static Future<void> generateAndShowBill({
    required BuildContext context,
    required String shopName,
    required String employeeName,
    required String productName,
    required String price,
    required String quantity,
    required String total,
    String? customerName,
    String? customerMobile,
  }) async {
    final pdf = pw.Document();
    final date = DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now());
    final invoiceNo = "INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(30),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(shopName,
                            style: pw.TextStyle(
                                fontSize: 24,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.blue900)),
                        pw.Text("Official Invoice",
                            style: const pw.TextStyle(
                                fontSize: 12, color: PdfColors.grey700)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("Invoice #: $invoiceNo",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("Date: $date"),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 30),
                pw.Divider(thickness: 1, color: PdfColors.grey400),
                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("Bill To:",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("Name: ${customerName ?? 'Guest'}"),
                        pw.Text("Mobile: ${customerMobile ?? 'N/A'}"),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("Issued By:",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text(employeeName),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 40),
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                  headers: ['Description', 'Qty', 'Unit Price (Rs.)', 'Total (Rs.)'],
                  data: [
                    [productName, quantity, price, total],
                  ],
                  cellAlignment: pw.Alignment.center,
                  headerAlignment: pw.Alignment.center,
                ),
                pw.SizedBox(height: 30),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("Grand Total: Rs. $total",
                            style: pw.TextStyle(
                                fontSize: 20,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.blue900)),
                        pw.SizedBox(height: 5),
                        pw.Container(height: 1, width: 200, color: PdfColors.grey),
                      ],
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text("Thank you for your business!",
                          style: pw.TextStyle(
                              fontStyle: pw.FontStyle.italic,
                              color: PdfColors.grey700)),
                      pw.SizedBox(height: 10),
                      pw.Text("This is a computer-generated invoice.",
                          style: const pw.TextStyle(
                              fontSize: 8, color: PdfColors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfPreviewScreen(pdf: pdf, invoiceNo: invoiceNo),
      ),
    );
  }
}

class PdfPreviewScreen extends StatelessWidget {
  final pw.Document pdf;
  final String invoiceNo;

  const PdfPreviewScreen({super.key, required this.pdf, required this.invoiceNo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Invoice Preview"),
        backgroundColor: const Color(0xFF0F172A),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () async {
              final bytes = await pdf.save();
              final dir = await getTemporaryDirectory();
              final file = File('${dir.path}/$invoiceNo.pdf');
              await file.writeAsBytes(bytes);
              await Share.shareXFiles([XFile(file.path)], text: 'Invoice $invoiceNo');
            },
          ),
        ],
      ),
      body: PdfPreview(
        build: (format) => pdf.save(),
        allowPrinting: true,
        allowSharing: true,
        canChangePageFormat: false,
        initialPageFormat: PdfPageFormat.a4,
        pdfFileName: "$invoiceNo.pdf",
      ),
    );
  }
}
