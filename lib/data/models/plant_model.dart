// lib/data/models/plant_model.dart

class PlantModel {
  final String? id;
  final String nama;
  final String deskripsi;
  final String manfaat;
  final String efekSamping;
  final String pathGambar;

  const PlantModel({
    this.id,
    required this.nama,
    required this.deskripsi,
    required this.manfaat,
    required this.efekSamping,
    required this.pathGambar,
  });

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: json['id'] as String?,
      nama: json['nama'] as String? ?? '',
      deskripsi: json['deskripsi'] as String? ?? '',
      manfaat: json['manfaat'] as String? ?? '',
      efekSamping: json['efekSamping'] as String? ?? '',
      pathGambar: json['pathGambar'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'deskripsi': deskripsi,
    'manfaat': manfaat,
    'efekSamping': efekSamping,
    'pathGambar': pathGambar,
  };
}

class PlantPcModel {
  final String? id;
  final String nama;
  final String deskripsi;
  final String harga;
  final String pengaruh;
  final String pathGambar;

  const PlantPcModel({
    this.id,
    required this.nama,
    required this.deskripsi,
    required this.harga,
    required this.pengaruh,
    required this.pathGambar,
  });

  factory PlantPcModel.fromJson(Map<String, dynamic> json) {
    return PlantPcModel(
      id: json['id'] as String?,
      nama: json['nama'] as String? ?? '',
      deskripsi: json['deskripsi'] as String? ?? '',
      harga: json['harga'] as String? ?? '',
      pengaruh: json['pengaruh'] as String? ?? '',
      pathGambar: json['pathGambar'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'deskripsi': deskripsi,
    'harga': harga,
    'pengaruh': pengaruh,
    'pathGambar': pathGambar,
  };
}
