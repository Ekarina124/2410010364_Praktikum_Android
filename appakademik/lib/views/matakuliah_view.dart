import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:appakademik/controllers/matakuliah_controller.dart';
import 'package:appakademik/models/mata_kuliah.dart';

class MatakuliahView extends StatefulWidget {
  const MatakuliahView({super.key});

  @override
  State<MatakuliahView> createState() => _MatakuliahViewState();
}

class _MatakuliahViewState extends State<MatakuliahView> {
  final ApiService _apiService = ApiService();
  late Future<List<MataKuliah>> futureMataKuliah;

  @override
  void initState() {
    super.initState();
    futureMataKuliah = _apiService.fetchMataKuliah();
  }

  void _refreshData() {
    setState(() {
      futureMataKuliah = _apiService.fetchMataKuliah();
    });
  }

  Future<void> generatePdf(List<MataKuliah> mataKuliahs) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Laporan Mata Kuliah',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Table.fromTextArray(
                headers: ['Kode', 'Mata Kuliah', 'SKS', 'Semester'],
                data: mataKuliahs
                    .map((mk) => [
                          mk.kode,
                          mk.matakuliah,
                          mk.sks.toString(),
                          mk.semester.toString(),
                        ])
                    .toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _showForm(BuildContext context, {MataKuliah? mataKuliah}) {
    final kodeController = TextEditingController(text: mataKuliah?.kode ?? '');
    final matakuliahController =
        TextEditingController(text: mataKuliah?.matakuliah ?? '');
    final sksController = TextEditingController(
      text: mataKuliah != null ? mataKuliah.sks.toString() : '',
    );
    final semesterController = TextEditingController(
      text: mataKuliah != null ? mataKuliah.semester.toString() : '',
    );

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            mataKuliah == null ? 'Tambah Mata Kuliah' : 'Ubah Mata Kuliah',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: kodeController,
                  decoration: const InputDecoration(labelText: 'Kode'),
                ),
                TextField(
                  controller: matakuliahController,
                  decoration: const InputDecoration(labelText: 'Nama Mata Kuliah'),
                ),
                TextField(
                  controller: sksController,
                  decoration: const InputDecoration(labelText: 'SKS'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: semesterController,
                  decoration: const InputDecoration(labelText: 'Semester'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final sks = int.tryParse(sksController.text.trim());
                final semester = int.tryParse(semesterController.text.trim());
                if (kodeController.text.trim().isEmpty ||
                    matakuliahController.text.trim().isEmpty ||
                    sks == null ||
                    semester == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lengkapi semua field valid')),
                  );
                  return;
                }

                try {
                  if (mataKuliah == null) {
                    await _apiService.createMataKuliah(
                      MataKuliah(
                        id: 0,
                        kode: kodeController.text.trim(),
                        matakuliah: matakuliahController.text.trim(),
                        sks: sks,
                        semester: semester,
                      ),
                    );
                  } else {
                    await _apiService.updateMataKuliah(
                      mataKuliah.id,
                      MataKuliah(
                        id: mataKuliah.id,
                        kode: kodeController.text.trim(),
                        matakuliah: matakuliahController.text.trim(),
                        sks: sks,
                        semester: semester,
                      ),
                    );
                  }
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                  _refreshData();
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: Text(mataKuliah == null ? 'Tambah' : 'Ubah'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteMataKuliah(int id) async {
    try {
      await _apiService.deleteMataKuliah(id);
      _refreshData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal hapus: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mata Kuliah'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showForm(context),
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () async {
              final data = await futureMataKuliah;
              await generatePdf(data);
            },
          ),
        ],
      ),
      body: FutureBuilder<List<MataKuliah>>(
        future: futureMataKuliah,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final mataKuliahs = snapshot.data ?? [];
          if (mataKuliahs.isEmpty) {
            return const Center(child: Text('Data Mata Kuliah Kosong'));
          }

          return RefreshIndicator(
            onRefresh: () async => _refreshData(),
            child: ListView.builder(
              itemCount: mataKuliahs.length,
              itemBuilder: (context, index) {
                final mk = mataKuliahs[index];
                return ListTile(
                  title: Text(mk.matakuliah),
                  subtitle: Text(
                    'Kode: ${mk.kode}, SKS: ${mk.sks}, Sem: ${mk.semester}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showForm(context, mataKuliah: mk),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteMataKuliah(mk.id),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}