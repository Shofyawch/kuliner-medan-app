double? _toDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

class Kategori {
  final String nama;
  final int jumlah;
  Kategori({required this.nama, required this.jumlah});

  factory Kategori.fromJson(Map<String, dynamic> j) =>
      Kategori(nama: j['nama'] ?? '', jumlah: _toInt(j['jumlah']) ?? 0);
}

class Menu {
  final int id;
  final String nama;
  final int harga;
  final String? kategori;
  final String? deskripsi;
  Menu({
    required this.id,
    required this.nama,
    required this.harga,
    this.kategori,
    this.deskripsi,
  });

  factory Menu.fromJson(Map<String, dynamic> j) => Menu(
    id: _toInt(j['id']) ?? 0,
    nama: j['nama'] ?? '',
    harga: _toInt(j['harga']) ?? 0,
    kategori: j['kategori'],
    deskripsi: j['deskripsi'],
  );
}

class Restoran {
  final int id;
  final String nama;
  final String slug;
  final String alamat;
  final String kecamatan;
  final double lat;
  final double lng;
  final String kategori;
  final String jenisMasakan;
  final int? hargaMin;
  final int? hargaMax;
  final double rating;
  final int jumlahUlasan;
  final double? ratingWeb;
  final int jumlahUlasanWeb;
  final int versi;
  final String? infoHalal;
  final String? foto;
  final double? jarakKm;
  // Hanya ada di detail
  final String? deskripsi;
  final String? noTelepon;
  final String? linkMaps;
  final List<Menu> menu;

  Restoran({
    required this.id,
    required this.nama,
    required this.slug,
    required this.alamat,
    required this.kecamatan,
    required this.lat,
    required this.lng,
    required this.kategori,
    required this.jenisMasakan,
    this.hargaMin,
    this.hargaMax,
    required this.rating,
    required this.jumlahUlasan,
    this.ratingWeb,
    required this.jumlahUlasanWeb,
    this.versi = 1,
    this.infoHalal,
    this.foto,
    this.jarakKm,
    this.deskripsi,
    this.noTelepon,
    this.linkMaps,
    this.menu = const [],
  });

  factory Restoran.fromJson(Map<String, dynamic> j) {
    final lokasi = (j['lokasi'] as Map?) ?? {};
    final harga = (j['harga'] as Map?) ?? {};
    return Restoran(
      id: _toInt(j['id']) ?? 0,
      nama: j['nama'] ?? '',
      slug: j['slug'] ?? '',
      alamat: j['alamat'] ?? '',
      kecamatan: j['kecamatan'] ?? '',
      lat: _toDouble(lokasi['lat']) ?? 0,
      lng: _toDouble(lokasi['lng']) ?? 0,
      kategori: j['kategori'] ?? '',
      jenisMasakan: j['jenis_masakan'] ?? '',
      hargaMin: _toInt(harga['min']),
      hargaMax: _toInt(harga['max']),
      rating: _toDouble(j['rating']) ?? 0,
      jumlahUlasan: _toInt(j['jumlah_ulasan']) ?? 0,
      ratingWeb: _toDouble(j['rating_web']),
      jumlahUlasanWeb: _toInt(j['jumlah_ulasan_web']) ?? 0,
      versi: _toInt(j['versi']) ?? 1,
      infoHalal: j['info_halal'],
      foto: j['foto'],
      jarakKm: _toDouble(j['jarak_km']),
      deskripsi: j['deskripsi'],
      noTelepon: j['no_telepon'],
      linkMaps: j['link_maps'],
      menu: ((j['menu'] as List?) ?? [])
          .map((m) => Menu.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }

  String get hargaLabel {
    if (hargaMin == null && hargaMax == null) return 'Harga belum ada';
    if (hargaMin != null && hargaMax != null) {
      return '${rupiah(hargaMin!)} - ${rupiah(hargaMax!)} (estimasi)';
    }
    return '${rupiah((hargaMin ?? hargaMax)!)} (estimasi)';
  }
}

class Ulasan {
  final int id;
  final String pengguna;
  final int rating;
  final String? komentar;
  final int versi;
  final String? dibuat;
  Ulasan({
    required this.id,
    required this.pengguna,
    required this.rating,
    this.komentar,
    this.versi = 1,
    this.dibuat,
  });

  factory Ulasan.fromJson(Map<String, dynamic> j) => Ulasan(
    id: _toInt(j['id']) ?? 0,
    pengguna: (j['pengguna'] ?? '-').toString(),
    rating: _toInt(j['rating']) ?? 0,
    komentar: j['komentar'],
    versi: _toInt(j['versi']) ?? 1,
    dibuat: j['dibuat']?.toString(),
  );
}

String rupiah(int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp$buf';
}
