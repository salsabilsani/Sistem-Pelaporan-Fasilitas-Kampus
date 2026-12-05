import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============================================================
  // KONFIGURASI STATUS LAPORAN
  // ============================================================

  static const List<String> daftarStatus = [
    'Menunggu',
    'Diproses',
    'Selesai',
    'Ditolak',
  ];

  static const Map<String, List<String>> alurStatus = {
    'Menunggu': ['Diproses', 'Ditolak'],
    'Diproses': ['Selesai'],
    'Selesai': [],
    'Ditolak': [],
  };

  // ============================================================
  // MENYIMPAN PROFIL PENGGUNA
  // ============================================================

  Future<void> simpanProfil({
    required String uid,
    required String nama,
    required String email,
  }) async {
    await _db.collection('users').doc(uid).set({
      'uid': uid,
      'nama': nama,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ============================================================
  // MENGAMBIL PROFIL PENGGUNA BERDASARKAN UID
  // ============================================================

  Future<Map<String, dynamic>?> getProfil(
    String uid,
  ) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .get();

    if (!snapshot.exists) {
      return null;
    }

    return snapshot.data();
  }

  // ============================================================
  // MENYIMPAN LAPORAN FASILITAS
  // ============================================================

  Future<void> tambahLaporan(
    Map<String, dynamic> data,
  ) async {
    await _db.collection('reports').add({
      ...data,

      // Status awal laporan
      'status': 'Menunggu',

      // Catatan admin masih kosong
      'catatanAdmin': '',

      // Waktu pembuatan laporan
      'createdAt': FieldValue.serverTimestamp(),

      // Waktu terakhir laporan diperbarui
      'updatedAt': FieldValue.serverTimestamp(),

      // Waktu terakhir status ditetapkan
      'statusUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ============================================================
  // MENGAMBIL SELURUH LAPORAN UNTUK ADMIN
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> getLaporan() {
    return _db
        .collection('reports')
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots();
  }

  // ============================================================
  // MENGAMBIL LAPORAN MILIK PENGGUNA TERTENTU
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
      getLaporanPengguna(String uid) {
    return _db
        .collection('reports')
        .where(
          'uid',
          isEqualTo: uid,
        )
        .snapshots();
  }

  // ============================================================
  // MENGAMBIL STATUS BERIKUTNYA YANG DIPERBOLEHKAN
  // ============================================================

  List<String> getStatusBerikutnya(
    String statusSaatIni,
  ) {
    return List<String>.unmodifiable(
      alurStatus[statusSaatIni] ?? const <String>[],
    );
  }

  // ============================================================
  // MEMERIKSA APAKAH STATUS SUDAH FINAL
  // ============================================================

  bool isStatusFinal(String status) {
    return status == 'Selesai' ||
        status == 'Ditolak';
  }

  // ============================================================
  // MEMERIKSA VALIDITAS PERUBAHAN STATUS
  // ============================================================

  bool isPerubahanStatusValid(
    String statusLama,
    String statusBaru,
  ) {
    final pilihanStatus = getStatusBerikutnya(
      statusLama,
    );

    return pilihanStatus.contains(statusBaru);
  }

  // ============================================================
  // MEMPERBARUI STATUS LAPORAN
  // ============================================================

  Future<void> updateStatus(
    String reportId,
    String status, {
    String? catatan,
  }) async {
    final statusBaru = status.trim();
    final catatanBaru = catatan?.trim() ?? '';

    // Memastikan status tersedia dalam sistem
    if (!daftarStatus.contains(statusBaru)) {
      throw Exception(
        'Status laporan tidak valid.',
      );
    }

    // Status Ditolak wajib memiliki alasan
    if (statusBaru == 'Ditolak' &&
        catatanBaru.isEmpty) {
      throw Exception(
        'Alasan penolakan wajib diisi.',
      );
    }

    // Status Selesai wajib memiliki hasil tindak lanjut
    if (statusBaru == 'Selesai' &&
        catatanBaru.isEmpty) {
      throw Exception(
        'Hasil tindak lanjut wajib diisi.',
      );
    }

    // Membatasi panjang catatan
    if (catatanBaru.length > 500) {
      throw Exception(
        'Catatan maksimal 500 karakter.',
      );
    }

    final reportRef = _db
        .collection('reports')
        .doc(reportId);

    // Transaction digunakan agar pemeriksaan dan pembaruan
    // status dilakukan secara konsisten.
    await _db.runTransaction<void>(
      (transaction) async {
        final snapshot = await transaction.get(
          reportRef,
        );

        // Memastikan laporan masih tersedia
        if (!snapshot.exists) {
          throw Exception(
            'Laporan tidak ditemukan.',
          );
        }

        final data = snapshot.data();

        if (data == null) {
          throw Exception(
            'Data laporan tidak tersedia.',
          );
        }

        final statusLama =
            (data['status'] ?? 'Menunggu')
                .toString()
                .trim();

        // Mencegah pembaruan ke status yang sama
        if (statusLama == statusBaru) {
          throw Exception(
            'Status laporan sudah $statusBaru.',
          );
        }

        // Mencegah perubahan laporan yang sudah final
        if (isStatusFinal(statusLama)) {
          throw Exception(
            'Laporan dengan status $statusLama '
            'tidak dapat diubah kembali.',
          );
        }

        // Memastikan perubahan mengikuti alur
        if (!isPerubahanStatusValid(
          statusLama,
          statusBaru,
        )) {
          throw Exception(
            'Perubahan status dari $statusLama '
            'ke $statusBaru tidak diperbolehkan.',
          );
        }

        // Data yang akan diperbarui
        final Map<String, dynamic> updateData = {
          'status': statusBaru,
          'updatedAt': FieldValue.serverTimestamp(),
          'statusUpdatedAt':
              FieldValue.serverTimestamp(),
        };

        // Menyimpan catatan apabila diberikan
        if (catatanBaru.isNotEmpty) {
          updateData['catatanAdmin'] = catatanBaru;
        }

        // Status dan catatan disimpan dalam satu transaksi
        transaction.update(
          reportRef,
          updateData,
        );
      },
    );
  }

  // ============================================================
  // MENYIMPAN ATAU MEMPERBARUI CATATAN ADMIN
  // ============================================================

  Future<void> updateCatatanAdmin(
    String reportId,
    String catatan,
  ) async {
    final catatanBaru = catatan.trim();

    // Validasi catatan
    if (catatanBaru.isEmpty) {
      throw Exception(
        'Catatan tidak boleh kosong.',
      );
    }

    if (catatanBaru.length > 500) {
      throw Exception(
        'Catatan maksimal 500 karakter.',
      );
    }

    await _db
        .collection('reports')
        .doc(reportId)
        .update({
      'catatanAdmin': catatanBaru,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ============================================================
  // MENGHAPUS LAPORAN
  // ============================================================

  Future<void> hapusLaporan(
    String reportId,
  ) async {
    await _db
        .collection('reports')
        .doc(reportId)
        .delete();
  }
}
