import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DetailReportScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const DetailReportScreen({
    super.key,
    required this.data,
  });

  static const Color unguTua = Color(0xFF2B124C);
  static const Color ungu = Color(0xFF7518C9);
  static const Color unguMuda = Color(0xFFF0E5FC);
  static const Color latar = Color(0xFFF8F6FA);
  static const Color teks = Color(0xFF6E6476);

  Color _warna(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return Colors.green;
      case 'diproses':
        return Colors.orange;
      case 'ditolak':
        return Colors.red;
      default:
        return ungu;
    }
  }

  String _tanggal(dynamic waktu) {
    if (waktu is! Timestamp) return '-';

    final t = waktu.toDate();

    return '${t.day.toString().padLeft(2, '0')}/'
        '${t.month.toString().padLeft(2, '0')}/${t.year} • '
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }

  Widget _informasi({
    required String label,
    required String isi,
    required IconData ikon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: unguMuda,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              ikon,
              color: ungu,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF93869F),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  isi,
                  style: const TextStyle(
                    color: unguTua,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu({
    required String judul,
    required IconData ikon,
    required Widget isi,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFEDE5F3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: unguTua.withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: unguMuda,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  ikon,
                  color: ungu,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    color: unguTua,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          isi,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final judul = data['judul'] ?? 'Laporan';
    final status = data['status'] ?? 'Menunggu';
    final warnaStatus = _warna(status.toString());

    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: unguTua,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Laporan',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 30,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 760,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header laporan
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 22),
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF2B124C),
                        Color(0xFF7518C9),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: ungu.withValues(alpha: 0.18),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.assignment_rounded,
                              color: Colors.white,
                              size: 23,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'DETAIL PELAPORAN',
                            style: TextStyle(
                              color: Color(0xFFDCC6F5),
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        judul,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: warnaStatus,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              status,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Informasi laporan
                _kartu(
                  judul: 'Informasi Laporan',
                  ikon: Icons.assignment_outlined,
                  isi: Column(
                    children: [
                      _informasi(
                        label: 'Kategori',
                        isi: data['kategori'] ?? '-',
                        ikon: Icons.category_rounded,
                      ),
                      _informasi(
                        label: 'Lokasi',
                        isi: data['lokasi'] ?? '-',
                        ikon: Icons.location_on_rounded,
                      ),
                      _informasi(
                        label: 'Tanggal dan Waktu',
                        isi: _tanggal(data['createdAt']),
                        ikon: Icons.calendar_month_rounded,
                      ),
                    ],
                  ),
                ),

                // Informasi pelapor
                _kartu(
                  judul: 'Informasi Pelapor',
                  ikon: Icons.person_outline_rounded,
                  isi: Column(
                    children: [
                      _informasi(
                        label: 'Nama Pelapor',
                        isi: data['namaPelapor'] ?? '-',
                        ikon: Icons.person_rounded,
                      ),
                      _informasi(
                        label: 'Email',
                        isi: data['emailPelapor'] ?? '-',
                        ikon: Icons.email_rounded,
                      ),
                    ],
                  ),
                ),

                // Deskripsi laporan
                _kartu(
                  judul: 'Deskripsi Laporan',
                  ikon: Icons.notes_rounded,
                  isi: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: latar,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFEDE5F3),
                      ),
                    ),
                    
                    child: Text(
                      data['deskripsi'] ?? '-',
                      style: const TextStyle(
                        color: teks,
                        fontSize: 14,
                        height: 1.8,
                      ),
                    ),
                  ),
                ),

                // Tanggapan admin
                _kartu(
                  judul: 'Tanggapan Admin',
                  ikon: Icons.message_outlined,
                  isi: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: latar,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFEDE5F3),
                      ),
                    ),
                    child: Text(
                      (data['catatanAdmin'] ?? '')
                              .toString()
                              .trim()
                              .isEmpty
                          ? 'Belum ada tanggapan dari admin.'
                          : data['catatanAdmin'].toString(),
                      style: const TextStyle(
                        color: teks,
                        fontSize: 14,
                        height: 1.8,
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
