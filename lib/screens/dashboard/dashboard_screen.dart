import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firestore_service.dart';

class DashboardScreen extends StatefulWidget {
  final String uid;
  final String nama;
  final String email;
  final VoidCallback? onBuatLaporan;
  final VoidCallback? onRiwayat;
  final VoidCallback? onProfil;
  final VoidCallback? onLogout;

  const DashboardScreen({
    super.key,
    required this.uid,
    required this.nama,
    required this.email,
    this.onBuatLaporan,
    this.onRiwayat,
    this.onProfil,
    this.onLogout,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  late Stream<QuerySnapshot<Map<String, dynamic>>> _laporanStream;

  static const _primary = Color(0xFF2B124C);
  static const _purple = Color(0xFF7518C9);
  static const _pink = Color(0xFFC38EB4);
  static const _background = Color(0xFFF8F6FA);
  static const _muted = Color(0xFF6E6476);
  static const _border = Color(0xFFECE3F2);

  @override
  void initState() {
    super.initState();
    _laporanStream = _firestoreService.getLaporanPengguna(widget.uid);
  }

  Future<void> _refreshLaporan() async {
    setState(() {
      _laporanStream = _firestoreService.getLaporanPengguna(widget.uid);
    });
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 27),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 10),
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTanggal(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
    return 'Tanggal tidak tersedia';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
        return const Color(0xFFE6A52E);
      case 'diproses':
        return _purple;
      case 'selesai':
        return Colors.green;
      case 'ditolak':
        return Colors.redAccent;
      default:
        return _muted;
    }
  }

  String _keteranganStatus(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
        return 'Laporan telah diterima dan menunggu tindak lanjut.';
      case 'diproses':
        return 'Laporan sedang ditangani oleh pihak terkait.';
      case 'selesai':
        return 'Tindak lanjut laporan telah diselesaikan.';
      case 'ditolak':
        return 'Laporan tidak dapat ditindaklanjuti.';
      default:
        return 'Status laporan sedang diperbarui.';
    }
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _bukaDetailLaporan(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final status = data['status']?.toString() ?? 'Menunggu';
    final judul = data['judul']?.toString() ?? 'Laporan fasilitas';
    final lokasi = data['lokasi']?.toString() ?? 'Lokasi tidak tersedia';
    final kategori = data['kategori']?.toString() ?? '-';
    final deskripsi = data['deskripsi']?.toString() ??
        data['keterangan']?.toString() ??
        data['detail']?.toString() ??
        'Tidak ada deskripsi laporan.';
    final catatanAdmin =
        data['catatanAdmin']?.toString().trim() ?? '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: _background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6C8E0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Detail Laporan',
                          style: TextStyle(
                            color: _primary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close_rounded),
                        color: _muted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_primary, _purple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _statusBadge(status),
                        const SizedBox(height: 14),
                        Text(
                          judul,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _keteranganStatus(status),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _detailInfo(
                    icon: Icons.category_outlined,
                    label: 'Kategori',
                    value: kategori,
                  ),
                  _detailInfo(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi',
                    value: lokasi,
                  ),
                  _detailInfo(
                    icon: Icons.calendar_today_outlined,
                    label: 'Tanggal laporan',
                    value: _formatTanggal(data['createdAt']),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Deskripsi laporan',
                    style: TextStyle(
                      color: _primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _border),
                    ),
                    child: Text(
                      deskripsi,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Tanggapan Admin
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.message_outlined,
                              color: _purple,
                              size: 21,
                            ),
                            SizedBox(width: 9),
                            Text(
                              'Tanggapan Admin',
                              style: TextStyle(
                                color: _primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          catatanAdmin.isNotEmpty
                              ? catatanAdmin
                              : 'Belum ada tanggapan dari admin.',
                          style: TextStyle(
                            color: catatanAdmin.isNotEmpty
                                ? _muted
                                : Colors.grey,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _purple,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: _purple),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Tutup'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF0E8F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _purple, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _laporanItem(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final status = data['status']?.toString() ?? 'Menunggu';
    final color = _statusColor(status);

    return InkWell(
      onTap: () => _bukaDetailLaporan(context, data),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    data['judul']?.toString() ?? 'Laporan fasilitas',
                    style: const TextStyle(
                      color: _primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _statusBadge(status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _keteranganStatus(status),
              style: TextStyle(
                color: color,
                fontSize: 11,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 15, color: _muted),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    data['lokasi']?.toString() ?? 'Lokasi tidak tersedia',
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 13, color: _muted),
                const SizedBox(width: 5),
                Text(
                  _formatTanggal(data['createdAt']),
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
                if (data['kategori'] != null) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.category_outlined, size: 14, color: _muted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      data['kategori'].toString(),
                      style: const TextStyle(color: _muted, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: _muted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: const Color(0xFFF0E5FC),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.assignment_outlined,
              size: 38,
              color: _purple,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada laporan',
            style: TextStyle(
              color: _primary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Fasilitas kampus yang bermasalah? Yuk, buat laporan agar segera mendapat perhatian.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _muted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: widget.onBuatLaporan,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Buat Laporan'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _purple,
              side: const BorderSide(color: _purple),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _laporanTerbaru(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) {
      return _emptyState();
    }

    final terbaru = docs.take(3).toList();

    return Column(
      children: terbaru
          .map((doc) => _laporanItem(context, doc.data()))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final namaTampil = widget.nama.trim().isEmpty
        ? 'Mahasiswa'
        : widget.nama.trim();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        title: const Row(
          children: [
            Icon(Icons.apartment_rounded, color: _primary),
            SizedBox(width: 8),
            Text(
              'SILAPOR',
              style: TextStyle(
                color: _primary,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.onProfil,
            tooltip: 'Profil',
            icon: const Icon(Icons.account_circle_outlined, color: _primary),
          ),
          IconButton(
            onPressed: widget.onLogout,
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded, color: _primary),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _laporanStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              debugPrint('ERROR DASHBOARD FIRESTORE: ${snapshot.error}');
              debugPrint('STACK TRACE: ${snapshot.stackTrace}');

              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_outlined,
                        size: 45,
                        color: _pink,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Gagal memuat data laporan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _refreshLaporan,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _purple),
              );
            }

            final docs = snapshot.data?.docs ?? [];

            docs.sort((a, b) {
              final dateA = a.data()['createdAt'];
              final dateB = b.data()['createdAt'];

              final timeA = dateA is Timestamp
                  ? dateA.toDate()
                  : DateTime(2000);

              final timeB = dateB is Timestamp
                  ? dateB.toDate()
                  : DateTime(2000);

              return timeB.compareTo(timeA);
            });

            final menunggu = docs.where((doc) =>
                (doc.data()['status'] ?? 'Menunggu') == 'Menunggu').length;

            final diproses = docs.where((doc) =>
                doc.data()['status'] == 'Diproses').length;

            final selesai = docs.where((doc) =>
                doc.data()['status'] == 'Selesai').length;

            return RefreshIndicator(
              color: _purple,
              onRefresh: _refreshLaporan,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_primary, _purple],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Halo,',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            namaTampil,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Yuk, ikut menjaga fasilitas kampus agar tetap nyaman!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: widget.onBuatLaporan,
                              icon: const Icon(Icons.add_circle_outline_rounded),
                              label: const Text('Buat Laporan'),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _primary,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Ringkasan Laporan',
                      style: TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _statCard(
                          title: 'Menunggu',
                          value: menunggu,
                          icon: Icons.hourglass_empty_rounded,
                          color: _pink,
                        ),
                        const SizedBox(width: 10),
                        _statCard(
                          title: 'Diproses',
                          value: diproses,
                          icon: Icons.sync_rounded,
                          color: _purple,
                        ),
                        const SizedBox(width: 10),
                        _statCard(
                          title: 'Selesai',
                          value: selesai,
                          icon: Icons.check_circle_outline_rounded,
                          color: Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Laporan Terbaru',
                          style: TextStyle(
                            color: _primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onRiwayat,
                          child: const Text('Lihat semua'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _laporanTerbaru(context, docs),
                    const SizedBox(height: 28),
                    const Text(
                      'Menu Utama',
                      style: TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _menuCard(
                      icon: Icons.edit_note_rounded,
                      title: 'Buat Laporan',
                      subtitle: 'Laporkan fasilitas kampus yang bermasalah',
                      color: _purple,
                      onTap: widget.onBuatLaporan,
                    ),
                    const SizedBox(height: 12),
                    _menuCard(
                      icon: Icons.history_rounded,
                      title: 'Riwayat Laporan',
                      subtitle: 'Lihat laporan yang pernah kamu kirim',
                      color: _pink,
                      onTap: widget.onRiwayat,
                    ),
                    const SizedBox(height: 12),
                    _menuCard(
                      icon: Icons.person_outline_rounded,
                      title: 'Profil Saya',
                      subtitle: widget.email,
                      color: const Color(0xFF86A8CF),
                      onTap: widget.onProfil,
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1CBD7).withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.lightbulb_outline_rounded, color: _primary),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Laporanmu membantu kampus menjadi lingkungan yang lebih aman, nyaman, dan terawat.',
                              style: TextStyle(
                                color: _primary,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}