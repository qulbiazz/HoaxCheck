class PolicyModel {
  final String id;
  final String type;
  final String title;
  final String content;
  final DateTime? updatedAt;

  const PolicyModel({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    this.updatedAt,
  });

  static const PolicyModel defaultPrivacyPolicy = PolicyModel(
    id: 'default-privacy',
    type: 'privacy',
    title: 'Data yang Kami Kumpulkan & Simpan',
    content:
        'HoaxCheck hanya mengumpulkan dan menyimpan data yang diperlukan untuk menjalankan layanan deteksi berita hoaks dan personalisasi akun Anda, antara lain:\n'
        '• Informasi Akun: Nama, alamat email, dan foto profil yang Anda daftarkan.\n'
        '• Riwayat Deteksi: Teks, tautan, atau gambar berita yang Anda periksa beserta hasil analisisnya.\n'
        '• Laporan Masalah: Masukan atau laporan kendala teknis yang Anda kirimkan melalui aplikasi.',
  );

  static PolicyModel? defaultByType(String type) {
    if (type == 'privacy') {
      return defaultPrivacyPolicy;
    }
    return null;
  }

  /// Fungsi untuk mengubah data dari Supabase (bentuknya Map/JSON) 
  /// menjadi objek PolicyModel yang bisa dibaca Flutter.
  factory PolicyModel.fromMap(Map<String, dynamic> map) {
    return PolicyModel(
      id: map['id']?.toString() ?? '',
      type: map['type']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      content: map['content']?.toString() ?? '',
      updatedAt: map['updated_at'] != null 
          ? DateTime.tryParse(map['updated_at'].toString()) 
          : null,
    );
  }

  /// Fungsi untuk mengubah objek PolicyModel kembali menjadi Map (JSON).
  /// Ini berguna kalau nanti kita mau menyimpan/mengupdate data ke Supabase.
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'title': title,
      'content': content,
    };
  }
}