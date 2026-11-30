import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'detail_report_screen.dart';
class HistoryScreen extends StatelessWidget {
  final String uid;

  const HistoryScreen({super.key, required this.uid});

  // Ikon menyesuaikan judul dan kategori laporan
  IconData _ikon(String teks) {
    teks = teks.toLowerCase();

    if (teks.contains('parkir')) return Icons.local_parking_rounded;
    if (teks.contains('jalan') || teks.contains('aspal')) {
      return Icons.add_road_rounded;
    }
    if (teks.contains('lampu')) return Icons.lightbulb_rounded;
    if (teks.contains('tv') || teks.contains('televisi')) {
      return Icons.tv_rounded;
    }
    if (teks.contains('wifi') || teks.contains('internet')) {
      return Icons.wifi_rounded;
    }
    if (teks.contains('ac')) return Icons.ac_unit_rounded;
    if (teks.contains('kursi') || teks.contains('meja')) {
      return Icons.chair_rounded;
    }
    if (teks.contains('toilet') || teks.contains('air')) {
      return Icons.water_drop_rounded;
    }
    if (teks.contains('gedung') || teks.contains('ruangan')) {
      return Icons.apartment_rounded;
    }

    return Icons.construction_rounded;
  }

  Color _warna(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return Colors.green;
      case 'diproses':
        return Colors.orange;
      case 'ditolak':
        return Colors.red;
      default:
        return const Color(0xFF7518C9);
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

  void _detail(BuildContext context, Map<String, dynamic> d) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(d['judul'] ?? 'Detail Laporan'),
        content: SingleChildScrollView(
          child: Text(
            'Kategori: ${d['kategori'] ?? '-'}\n\n'
            'Lokasi: ${d['lokasi'] ?? '-'}\n\n'
            'Status: ${d['status'] ?? 'Menunggu'}\n\n'
            'Tanggal: ${_tanggal(d['createdAt'])}\n\n'
            'Deskripsi:\n${d['deskripsi'] ?? '-'}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B124C),
        foregroundColor: Colors.white,
        title: const Text('Riwayat Laporan'),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('reports')
            .where('uid', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat laporan'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final x = a.data()['createdAt'];
              final y = b.data()['createdAt'];
              return (y is Timestamp ? y.millisecondsSinceEpoch : 0)
                  .compareTo(x is Timestamp ? x.millisecondsSinceEpoch : 0);
            });

          if (data.isEmpty) {
            return const Center(child: Text('Belum ada laporan'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final d = data[i].data();
              final judul = d['judul'] ?? 'Laporan';
              final status = d['status'] ?? 'Menunggu';
              final warna = _warna(status.toString());

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0E5FC),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      _ikon('${d['kategori'] ?? ''} $judul'),
                      color: const Color(0xFF7518C9),
                    ),
                  ),
                  title: Text(
                    judul,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kategori: ${d['kategori'] ?? '-'}'),
                        const SizedBox(height: 6),
                        Text('📍 ${d['lokasi'] ?? '-'}'),
                        const SizedBox(height: 10),
                        Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: warna.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: warna,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _tanggal(d['createdAt']),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF93869F),
                            ),
                          ),
                        ],
                      ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailReportScreen(data: d),
                          ),
                        );
                      },
                            child: const Text('Lihat detail →'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
