import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../history/detail_report_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
    @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  final FirestoreService _service = FirestoreService();

late final Stream<QuerySnapshot<Map<String, dynamic>>> _laporanStream =
    _service.getLaporan();

final TextEditingController _searchController =
    TextEditingController();

String _kataKunci = '';
  Future<void> _logout() async {
  final konfirmasi = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari Dashboard Admin?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: FilledButton.styleFrom(
              backgroundColor: unguTua,
            ),
            child: const Text('Keluar'),
          ),
        ],
      );
    },
  );

  if (konfirmasi != true) return;

  try {
    await AuthService().logout();

    if (!mounted) return;

    Navigator.of(context).popUntil((route) => route.isFirst);
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Gagal keluar. Silakan coba kembali.'),
      ),
    );
  }
}

  static const unguTua = Color(0xFF2B124C);
  static const ungu = Color(0xFF7518C9);
  static const unguMuda = Color(0xFFC38EB4);
  static const latar = Color(0xFFF8F6FA);
  static const teks = Color(0xFF33283D);

  final List<String> _statusList = [
    'Menunggu',
    'Diproses',
    'Selesai',
    'Ditolak',
  ];

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Diproses':
        return const Color(0xFF3B82F6);
      case 'Selesai':
        return const Color(0xFF16A34A);
      case 'Ditolak':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  IconData _ikonStatus(String status) {
    switch (status) {
      case 'Diproses':
        return Icons.sync_rounded;
      case 'Selesai':
        return Icons.check_circle_rounded;
      case 'Ditolak':
        return Icons.cancel_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  String _tanggal(dynamic timestamp) {
    
    if (timestamp is! Timestamp) return 'Tanggal tidak tersedia';

    final date = timestamp.toDate();
    final hari = date.day.toString().padLeft(2, '0');
    final bulan = date.month.toString().padLeft(2, '0');

    return '$hari/$bulan/${date.year}';
  }

  Future<void> _ubahStatus(
    String id,
    String status,
  ) async {
    try {
      await _service.updateStatus(id, status);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status berhasil diubah menjadi $status'),
          backgroundColor: _warnaStatus(status),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengubah status laporan'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _statistik(
    String judul,
    int jumlah,
    IconData ikon,
    Color warna,
  ) {
    return Container(
      width: 145,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: warna.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(ikon, color: warna, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            jumlah.toString(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: teks,
            ),
          ),
          Text(
            judul,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _labelStatus(String status) {
    final warna = _warnaStatus(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_ikonStatus(status), size: 13, color: warna),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: warna,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }


Future<void> _editCatatanAdmin(
  String id,
  String catatanSaatIni,
) async {
  final controller = TextEditingController(
    text: catatanSaatIni,
  );

  final hasil = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Catatan Admin'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: 'Tuliskan tindak lanjut laporan...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                controller.text.trim(),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: ungu,
            ),
            child: const Text('Simpan Catatan'),
          ),
        ],
      );
    },
  );

  controller.dispose();

  if (hasil == null) return;

  if (hasil.isEmpty) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Catatan tidak boleh kosong.'),
      ),
    );
    return;
  }

  try {
    await _service.updateCatatanAdmin(id, hasil);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Catatan admin berhasil disimpan.'),
        backgroundColor: Colors.green,
      ),
    );
  } catch (e) {
    debugPrint('ERROR SIMPAN CATATAN ADMIN: $e');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal menyimpan: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
  Widget _kartuLaporan(
    String id,
    Map<String, dynamic> data,
  ) {
    final status = data['status'] ?? 'Menunggu';
    final statusValid = _statusList.contains(status)
        ? status
        : 'Menunggu';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDE7F3)),
        boxShadow: [
          BoxShadow(
            color: unguTua.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  data['judul'] ?? 'Tanpa judul',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: teks,
                  ),
                ),
              ),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                _editCatatanAdmin(
                  id,
                  data['catatanAdmin'] ?? '',
                );
              },
              icon: const Icon(
                Icons.edit_note_rounded,
                size: 18,
              ),
              label: Text(
                (data['catatanAdmin'] ?? '').toString().isEmpty
                    ? 'Tambah Catatan'
                    : 'Edit Catatan',
              ),
              style: TextButton.styleFrom(
                foregroundColor: ungu,
              ),
            ),
          ),

              const SizedBox(width: 8),
              _labelStatus(statusValid),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 7,
            children: [
              _infoKecil(
                Icons.category_outlined,
                data['kategori'] ?? '-',
              ),
              _infoKecil(
                Icons.location_on_outlined,
                data['lokasi'] ?? '-',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: Colors.grey.shade100, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['namaPelapor'] ?? 'Pelapor',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: teks,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _tanggal(data['createdAt']),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailReportScreen(data: data),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: ungu,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
                child: const Text(
                  'Detail',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: statusValid,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Ubah status laporan',
              labelStyle: const TextStyle(fontSize: 12),
              filled: true,
              fillColor: latar,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: _statusList.map((status) {
              return DropdownMenuItem(
                value: status,
                child: Text(
                  status,
                  style: TextStyle(
                    color: _warnaStatus(status),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
            onChanged: (statusBaru) {
              if (statusBaru != null && statusBaru != statusValid) {
                _ubahStatus(id, statusBaru);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _infoKecil(IconData ikon, String teksInfo) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 14, color: unguMuda),
        const SizedBox(width: 5),
        Text(
          teksInfo,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: latar,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _laporanStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('Terjadi kesalahan saat memuat laporan'),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: ungu),
              );
            }

            final dokumen = snapshot.data?.docs ?? [];
            final laporan = dokumen.map((doc) => doc.data()).toList();

            final total = laporan.length;
            final menunggu = laporan
                .where((d) => d['status'] == 'Menunggu')
                .length;
            final diproses = laporan
                .where((d) => d['status'] == 'Diproses')
                .length;
            final selesai = laporan
                .where((d) => d['status'] == 'Selesai')
                .length;
            final laporanTerfilter = dokumen.where((doc) {
            final data = doc.data();
            return [
              data['judul'],
              data['namaPelapor'],
              data['kategori'],
              data['lokasi'],
              _tanggal(data['createdAt']),
            ].join(' ').toLowerCase().contains(_kataKunci.toLowerCase());
          }).toList();
          
            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [unguTua, ungu],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                      children: [
                        const Icon(
                          Icons.dashboard_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'SILAPOR',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _logout,
                          icon: const Icon(
                            Icons.logout_rounded,
                            size: 17,
                          ),
                          label: const Text('Keluar'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.white.withValues(alpha: 0.15),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                      const SizedBox(height: 18),
                      const Text(
                        'Dashboard Admin',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Kelola dan pantau laporan fasilitas kampus.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$total laporan terdaftar',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Ringkasan Laporan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: teks,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _statistik(
                      'Total laporan',
                      total,
                      Icons.folder_open_rounded,
                      ungu,
                    ),
                    _statistik(
                      'Menunggu',
                      menunggu,
                      Icons.schedule_rounded,
                      const Color(0xFFF59E0B),
                    ),
                    _statistik(
                      'Diproses',
                      diproses,
                      Icons.sync_rounded,
                      const Color(0xFF3B82F6),
                    ),
                    _statistik(
                      'Selesai',
                      selesai,
                      Icons.check_circle_rounded,
                      const Color(0xFF16A34A),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFEDE7F3),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _kataKunci = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari judul, pelapor, kategori, lokasi, tanggal...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: ungu,
                      ),
                      suffixIcon: _kataKunci.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _kataKunci = '';
                                });
                              },
                            )
                          : null,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Daftar Laporan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: teks,
                        ),
                      ),
                    ),
                    Text(
                      '$total data',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (dokumen.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.inbox_rounded,
                          size: 42,
                          color: unguMuda,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada laporan',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: teks,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Laporan yang masuk akan tampil di sini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...laporanTerfilter.map(
                    (doc) => _kartuLaporan(doc.id, doc.data()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
