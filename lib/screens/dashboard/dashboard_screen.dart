import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/firestore_service.dart';

typedef ReportDoc = QueryDocumentSnapshot<Map<String, dynamic>>;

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
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ============================================================
  // SERVICE DAN STATE
  // ============================================================

  final FirestoreService _firestoreService = FirestoreService();

  late Stream<QuerySnapshot<Map<String, dynamic>>> _laporanStream;

  // ============================================================
  // WARNA DAN TEMA
  // ============================================================

  static const _primary = Color(0xFF2B124C);
  static const _purple = Color(0xFF7518C9);
  static const _pink = Color(0xFFC38EB4);
  static const _background = Color(0xFFF8F6FA);
  static const _muted = Color(0xFF6E6476);
  static const _border = Color(0xFFECE3F2);

  static const _yellow = Color(0xFFB77908);
  static const _blue = Color(0xFF2563EB);
  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);

  static const List<String> _statusList = [
    'Menunggu',
    'Diproses',
    'Selesai',
    'Ditolak',
  ];

  @override
  void initState() {
    super.initState();

    _laporanStream = _firestoreService.getLaporanPengguna(
      widget.uid,
    );
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.uid != widget.uid) {
      _laporanStream = _firestoreService.getLaporanPengguna(
        widget.uid,
      );
    }
  }

  Future<void> _refreshLaporan() async {
    if (!mounted) return;

    setState(() {
      _laporanStream = _firestoreService.getLaporanPengguna(
        widget.uid,
      );
    });
  }

  // ============================================================
  // HELPER DATA
  // ============================================================

  String _ambilTeks(
    dynamic value, [
    String fallback = '-',
  ]) {
    final hasil = value?.toString().trim() ?? '';

    return hasil.isEmpty ? fallback : hasil;
  }

  String _statusLaporan(Map<String, dynamic> data) {
    final status = _ambilTeks(
      data['status'],
      'Menunggu',
    ).toLowerCase();

    switch (status) {
      case 'menunggu':
        return 'Menunggu';
      case 'diproses':
        return 'Diproses';
      case 'selesai':
        return 'Selesai';
      case 'ditolak':
        return 'Ditolak';
      default:
        return 'Tidak diketahui';
    }
  }

  String _formatTanggal(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'Tanggal tidak tersedia';
    }

    final date = timestamp.toDate().toLocal();

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTanggalWaktu(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'Tanggal tidak tersedia';
    }

    final date = timestamp.toDate().toLocal();

    final jam = date.hour.toString().padLeft(2, '0');
    final menit = date.minute.toString().padLeft(2, '0');

    return '${_formatTanggal(timestamp)} • $jam:$menit';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
        return _yellow;
      case 'diproses':
        return _blue;
      case 'selesai':
        return _green;
      case 'ditolak':
        return _red;
      default:
        return _muted;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
        return Icons.schedule_rounded;
      case 'diproses':
        return Icons.sync_rounded;
      case 'selesai':
        return Icons.check_circle_rounded;
      case 'ditolak':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline_rounded;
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
        return 'Status laporan belum diketahui.';
    }
  }

  String _judulTanggapan(String status) {
    switch (status) {
      case 'Ditolak':
        return 'Alasan Penolakan';
      case 'Selesai':
        return 'Hasil Tindak Lanjut';
      default:
        return 'Tanggapan Admin';
    }
  }

  BoxDecoration _cardDecoration({
    double radius = 20,
  }) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _border),
      boxShadow: [
        BoxShadow(
          color: _primary.withValues(alpha: 0.035),
          blurRadius: 16,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  // ============================================================
  // KONFIRMASI LOGOUT
  // ============================================================

  Future<void> _konfirmasiLogout() async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: const Icon(
            Icons.logout_rounded,
            color: _purple,
            size: 36,
          ),
          title: const Text('Keluar dari akun?'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari SILAPOR?',
            textAlign: TextAlign.center,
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
                backgroundColor: _primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (!mounted || hasil != true) return;

    widget.onLogout?.call();
  }

  // ============================================================
  // HERO DASHBOARD
  // ============================================================

  Widget _headerDashboard(String nama) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            _primary,
            Color(0xFF4C1587),
            _purple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.15),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -55,
            top: -80,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(
                  alpha: 0.045,
                ),
              ),
            ),
          ),
          Positioned(
            right: 15,
            bottom: -95,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(
                  alpha: 0.035,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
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
                  nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Yuk, ikut menjaga fasilitas kampus '
                  'agar tetap nyaman!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 22),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final desktop = constraints.maxWidth >= 600;

                    return SizedBox(
                      width: desktop
                          ? 240
                          : double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.onBuatLaporan,
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 19,
                        ),
                        label: const Text(
                          'Buat Laporan',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _primary,
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // JUDUL SECTION
  // ============================================================

  Widget _judulSection(String judul) {
    return Text(
      judul,
      style: const TextStyle(
        color: _primary,
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.25,
      ),
    );
  }

  // ============================================================
  // KARTU STATISTIK
  // ============================================================

  Widget _statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 16,
      ),
      decoration: _cardDecoration(radius: 18),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 22,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$value',
                  style: TextStyle(
                    color: color,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  title,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ringkasanLaporan(
    int total,
    Map<String, int> jumlahStatus,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _judulSection('Ringkasan Laporan'),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF0E5FC),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '$total total laporan',
                style: const TextStyle(
                  color: _purple,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        LayoutBuilder(
          builder: (context, constraints) {
            final lebar = constraints.maxWidth;

            final kolom = lebar >= 760
                ? 4
                : lebar >= 280
                    ? 2
                    : 1;

            const jarak = 12.0;

            final lebarCard =
                (lebar - (kolom - 1) * jarak) / kolom;

            return Wrap(
              spacing: jarak,
              runSpacing: jarak,
              children: _statusList.map((status) {
                return SizedBox(
                  width: lebarCard,
                  child: _statCard(
                    title: status,
                    value: jumlahStatus[status] ?? 0,
                    icon: _statusIcon(status),
                    color: _statusColor(status),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // ============================================================
  // BADGE STATUS
  // ============================================================

  Widget _statusBadge(
    String status, {
    bool onDark = false,
  }) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.16)
            : color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _statusIcon(status),
            color: onDark ? Colors.white : color,
            size: 13,
          ),

          const SizedBox(width: 5),

          Text(
            status,
            style: TextStyle(
              color: onDark ? Colors.white : color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFORMASI DETAIL LAPORAN
  // ============================================================

  Widget _detailInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(radius: 15),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF0E8F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: _purple,
              size: 21,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                  ),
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

  // ============================================================
  // TANGGAPAN ADMIN
  // ============================================================

  Widget _tanggapanAdmin(
    String status,
    String catatan,
  ) {
    final warna = status == 'Ditolak'
        ? _red
        : status == 'Selesai'
            ? _green
            : _purple;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: warna.withValues(alpha: 0.17),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                status == 'Ditolak'
                    ? Icons.info_outline_rounded
                    : status == 'Selesai'
                        ? Icons.task_alt_rounded
                        : Icons.message_outlined,
                color: warna,
                size: 22,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  _judulTanggapan(status),
                  style: TextStyle(
                    color: warna,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            catatan.isNotEmpty
                ? catatan
                : 'Belum ada tanggapan dari admin.',
            style: const TextStyle(
              color: _muted,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BOTTOM SHEET DETAIL LAPORAN TERBARU
  // ============================================================

  void _bukaDetailLaporan(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final status = _statusLaporan(data);

    final judul = _ambilTeks(
      data['judul'],
      'Laporan fasilitas',
    );

    final lokasi = _ambilTeks(
      data['lokasi'],
      'Lokasi tidak tersedia',
    );

    final kategori = _ambilTeks(data['kategori']);

    final deskripsi = _ambilTeks(
      data['deskripsi'] ??
          data['keterangan'] ??
          data['detail'],
      'Tidak ada deskripsi laporan.',
    );

    final catatanAdmin = _ambilTeks(
      data['catatanAdmin'],
      '',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(
        maxWidth: 640,
      ),
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight:
                MediaQuery.of(sheetContext).size.height * 0.88,
          ),
          decoration: const BoxDecoration(
            color: _background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                22,
                15,
                22,
                28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bottom sheet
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

                  const SizedBox(height: 15),

                  // Judul
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Detail Laporan',
                          style: TextStyle(
                            color: _primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () {
                          Navigator.pop(sheetContext);
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Header laporan
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          _primary,
                          _purple,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        _statusBadge(
                          status,
                          onDark: true,
                        ),

                        const SizedBox(height: 14),

                        Text(
                          judul,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 21,
                          ),
                        ),

                        const SizedBox(height: 9),

                        Text(
                          _keteranganStatus(status),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.6,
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
                    label: 'Tanggal Laporan',
                    value: _formatTanggal(
                      data['createdAt'],
                    ),
                  ),

                  // Waktu pembaruan status
                  if (data['statusUpdatedAt'] is Timestamp)
                    _detailInfo(
                      icon: Icons.update_rounded,
                      label: 'Status Terakhir Diperbarui',
                      value: _formatTanggalWaktu(
                        data['statusUpdatedAt'],
                      ),
                    ),

                  const SizedBox(height: 10),

                  const Text(
                    'Deskripsi Laporan',
                    style: TextStyle(
                      color: _primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: _cardDecoration(radius: 16),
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

                  // Tanggapan sesuai status
                  _tanggapanAdmin(
                    status,
                    catatanAdmin,
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _purple,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        side: const BorderSide(
                          color: _purple,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tutup',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  // ============================================================
  // KOMPONEN INFORMASI KECIL
  // ============================================================

  Widget _infoKecil(
    IconData icon,
    String text,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 15,
          color: _muted,
        ),

        const SizedBox(width: 6),

        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: _muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // KARTU LAPORAN TERBARU
  // ============================================================

  Widget _laporanItem(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final status = _statusLaporan(data);
    final color = _statusColor(status);

    final catatan = _ambilTeks(
      data['catatanAdmin'],
      '',
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: _cardDecoration(radius: 18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              _bukaDetailLaporan(context, data);
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  // Judul dan status
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          _ambilTeks(
                            data['judul'],
                            'Laporan fasilitas',
                          ),
                          style: const TextStyle(
                            color: _primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      _statusBadge(status),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Text(
                    _keteranganStatus(status),
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 13),

                  _infoKecil(
                    Icons.location_on_outlined,
                    _ambilTeks(
                      data['lokasi'],
                      'Lokasi tidak tersedia',
                    ),
                  ),

                  const SizedBox(height: 8),

                  _infoKecil(
                    Icons.calendar_today_outlined,
                    _formatTanggal(data['createdAt']),
                  ),

                  const SizedBox(height: 8),

                  _infoKecil(
                    Icons.category_outlined,
                    _ambilTeks(data['kategori']),
                  ),

                  // Ringkasan catatan dari admin
                  if (catatan.isNotEmpty) ...[
                    const SizedBox(height: 13),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.055),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.message_outlined,
                                size: 15,
                                color: color,
                              ),

                              const SizedBox(width: 7),

                              Expanded(
                                child: Text(
                                  _judulTanggapan(status),
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          Text(
                            catatan,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 13),

                  const Divider(
                    color: _border,
                    height: 1,
                  ),

                  const SizedBox(height: 12),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Lihat detail',
                        style: TextStyle(
                          color: _purple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      SizedBox(width: 4),

                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: _purple,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: _cardDecoration(),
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
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'Fasilitas kampus yang bermasalah? '
            'Yuk, buat laporan agar segera mendapat perhatian.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _muted,
              fontSize: 13,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed: widget.onBuatLaporan,
            icon: const Icon(
              Icons.add_rounded,
              size: 19,
            ),
            label: const Text('Buat Laporan'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _purple,
              side: const BorderSide(
                color: _purple,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DAFTAR LAPORAN TERBARU
  // ============================================================

  Widget _laporanTerbaru(
    BuildContext context,
    List<ReportDoc> docs,
  ) {
    if (docs.isEmpty) {
      return _emptyState();
    }

    final terbaru = docs.take(3).toList();

    return Column(
      children: terbaru.map((doc) {
        return _laporanItem(
          context,
          doc.data(),
        );
      }).toList(),
    );
  }

  // ============================================================
  // MENU UTAMA
  // ============================================================

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: _cardDecoration(),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 26,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: _primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: _muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuUtama() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _judulSection('Menu Utama'),

        const SizedBox(height: 14),

        _menuCard(
          icon: Icons.edit_note_rounded,
          title: 'Buat Laporan',
          subtitle:
              'Laporkan fasilitas kampus yang bermasalah',
          color: _purple,
          onTap: widget.onBuatLaporan,
        ),

        const SizedBox(height: 12),

        _menuCard(
          icon: Icons.history_rounded,
          title: 'Riwayat Laporan',
          subtitle:
              'Lihat laporan yang pernah kamu kirim',
          color: _pink,
          onTap: widget.onRiwayat,
        ),

        const SizedBox(height: 12),

        _menuCard(
          icon: Icons.person_outline_rounded,
          title: 'Profil Saya',
          subtitle: widget.email,
          color: const Color(0xFF5483BC),
          onTap: widget.onProfil,
        ),

        const SizedBox(height: 22),

        _pesanKampus(),
      ],
    );
  }

  // ============================================================
  // PESAN MOTIVASI
  // ============================================================

  Widget _pesanKampus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E5F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE6D9F0),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: _primary,
            size: 25,
          ),

          SizedBox(width: 12),

          Expanded(
            child: Text(
              'Laporanmu membantu kampus menjadi lingkungan '
              'yang lebih aman, nyaman, dan terawat.',
              style: TextStyle(
                color: _primary,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 400,
          ),
          padding: const EdgeInsets.all(28),
          decoration: _cardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 45,
                color: _pink,
              ),

              const SizedBox(height: 15),

              const Text(
                'Gagal memuat data laporan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Periksa koneksi internet dan coba kembali.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 18),

              OutlinedButton.icon(
                onPressed: _refreshLaporan,
                icon: const Icon(
                  Icons.refresh_rounded,
                ),
                label: const Text('Coba Lagi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _purple,
                  side: const BorderSide(
                    color: _purple,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION LAPORAN TERBARU
  // ============================================================

  Widget _sectionLaporanTerbaru(
    List<ReportDoc> docs,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _judulSection('Laporan Terbaru'),
            ),

            TextButton(
              onPressed: widget.onRiwayat,
              style: TextButton.styleFrom(
                foregroundColor: _purple,
              ),
              child: const Text(
                'Lihat semua',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        _laporanTerbaru(
          context,
          docs,
        ),
      ],
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _footer() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              'SILAPOR',
              style: TextStyle(
                color: _primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                fontSize: 13,
              ),
            ),

            SizedBox(height: 5),

            Text(
              'Sistem Pelaporan Fasilitas Kampus',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD DASHBOARD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final namaTampil = widget.nama.trim().isEmpty
        ? 'Mahasiswa'
        : widget.nama.trim();

    return Scaffold(
      backgroundColor: _background,

      // APP BAR
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _primary,

        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.apartment_rounded,
              color: _primary,
            ),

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
            tooltip: 'Profil Saya',
            icon: const Icon(
              Icons.account_circle_outlined,
              color: _primary,
            ),
          ),

          IconButton(
            onPressed: widget.onLogout == null
                ? null
                : _konfirmasiLogout,
            tooltip: 'Keluar',
            icon: const Icon(
              Icons.logout_rounded,
              color: _primary,
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),

      // BODY
      body: SafeArea(
        child: StreamBuilder<
            QuerySnapshot<Map<String, dynamic>>>(
          stream: _laporanStream,
          builder: (context, snapshot) {
            // ERROR
            if (snapshot.hasError) {
              debugPrint(
                'ERROR DASHBOARD FIRESTORE: '
                '${snapshot.error}',
              );

              return _errorState();
            }

            // LOADING
            if (snapshot.connectionState ==
                    ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  color: _purple,
                ),
              );
            }

            // Mengambil salinan data agar dapat diurutkan
            final docs = List<ReportDoc>.of(
              snapshot.data?.docs ?? <ReportDoc>[],
            );

            // Mengurutkan laporan terbaru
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

            // Menghitung seluruh status laporan
            final jumlahStatus = <String, int>{
              for (final status in _statusList)
                status: 0,
            };

            int statusTidakDiketahui = 0;

            for (final doc in docs) {
              final status = _statusLaporan(
                doc.data(),
              );

              if (jumlahStatus.containsKey(status)) {
                jumlahStatus[status] =
                    (jumlahStatus[status] ?? 0) + 1;
              } else {
                statusTidakDiketahui++;
              }
            }

            // RESPONSIVE LAYOUT
            return LayoutBuilder(
              builder: (context, constraints) {
                final desktop =
                    constraints.maxWidth >= 1000;

                return RefreshIndicator(
                  color: _purple,
                  onRefresh: _refreshLaporan,
                  child: SingleChildScrollView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),

                    padding: EdgeInsets.fromLTRB(
                      desktop ? 32 : 20,
                      12,
                      desktop ? 32 : 20,
                      28,
                    ),

                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 1120,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [
                            // HEADER
                            _headerDashboard(namaTampil),

                            const SizedBox(height: 28),

                            // STATISTIK
                            _ringkasanLaporan(
                              docs.length,
                              jumlahStatus,
                            ),

                            if (statusTidakDiketahui > 0) ...[
                              const SizedBox(height: 10),

                              Text(
                                '$statusTidakDiketahui laporan '
                                'memiliki status tidak diketahui.',
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],

                            const SizedBox(height: 28),

                            // LAPORAN DAN MENU UTAMA
                            LayoutBuilder(
                              builder: (context, contentConstraints) {
                                final twoColumns =
                                    contentConstraints.maxWidth >= 850;

                                if (twoColumns) {
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: _sectionLaporanTerbaru(
                                          docs,
                                        ),
                                      ),

                                      const SizedBox(width: 24),

                                      Expanded(
                                        flex: 2,
                                        child: _menuUtama(),
                                      ),
                                    ],
                                  );
                                }

                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _sectionLaporanTerbaru(
                                      docs,
                                    ),

                                    const SizedBox(height: 24),

                                    _menuUtama(),
                                  ],
                                );
                              },
                            ),

                            const SizedBox(height: 24),

                            _footer(),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
