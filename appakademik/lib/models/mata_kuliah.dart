class MataKuliah {
  final int id;
  final String kode;
  final String matakuliah;
  final int sks;
  final int semester;

  MataKuliah({
    required this.id,
    required this.kode,
    required this.matakuliah,
    required this.sks,
    required this.semester,
  });

  factory MataKuliah.fromJson(Map<String, dynamic> json) {
    return MataKuliah(
      id: int.tryParse(json['id'].toString()) ?? 0,
      kode: json['kode'].toString(),
      matakuliah: json['matakuliah'].toString(),
      sks: int.tryParse(json['sks'].toString()) ?? 0,
      semester: int.tryParse(json['semester'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode': kode,
      'matakuliah': matakuliah,
      'sks': sks,
      'semester': semester,
    };
  }
}