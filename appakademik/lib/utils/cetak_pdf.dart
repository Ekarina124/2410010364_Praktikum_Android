import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/mahasiswa.dart';

Future<void> cetakPDF(List<Mahasiswa> mahasiswaList) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text(
                'LAPORAN DATA AKADEMIK',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Text('Praktikum Pemrograman Mobile'),
            pw.Text('Universitas Islam Kalimantan'),
            pw.SizedBox(height: 20),

            pw.TableHelper.fromTextArray(
              headers: ['No', 'Nama', 'NPM', 'Email'],
              data: List.generate(
                mahasiswaList.length,
                (index) => [
                  '${index + 1}',
                  mahasiswaList[index].nama,
                  mahasiswaList[index].npm,
                  mahasiswaList[index].email,
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  await Printing.layoutPdf(onLayout: (format) async => pdf.save());
}
