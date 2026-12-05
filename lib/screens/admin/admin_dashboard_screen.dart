import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../history/detail_report_screen.dart';

typedef ReportDoc = QueryDocumentSnapshot<Map<String, dynamic>>;

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  // ============================================================
  // WARNA DAN TEMA
  // ============================================================

  static const unguTua = Color(0xFF2B124C);
  static const ungu = Color(0xFF7518C9);
  static const unguMuda = Color(0xFFEDE2FA);
  static const latar = Color(0xFFF7F4FA);
  static const teks = Color(0xFF33283D);
  static const teksSekunder = Color(0xFF81758D);
  static const garis = Color(0xFFECE5F2);

  static const kuning = Color(0xFFB77908);
  static const biru = Color(0xFF2563EB);
  static const hijau = Color(0xFF16A34A);
  static const merah = Color(0xFFDC2626);

  // ============================================================
  // SERVICE DAN STATE
  // ============================================================

  final FirestoreService _service = FirestoreService();

  late final Stream<QuerySnapshot<Map<String, dynamic>>>
      _laporanStream = _service.getLaporan();

  final TextEditingController _searchController =
      TextEditingController();

  final Set<String> _laporanLoading = <String>{};

  String _kataKunci = '';
  String _filterStatus = '';
  String _filterKategori = '';

  DateTimeRange? _filterTanggal;

  bool _sedangLogout = false;

  static const List<String> _statusList =
      FirestoreService.daftarStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    );

    return _statusList.contains(status)
        ? status
        : 'Tidak diketahui';
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Menunggu':
        return kuning;
      case 'Diproses':
        return biru;
      case 'Selesai':
        return hijau;
      case 'Ditolak':
        return merah;
      default:
        return teksSekunder;
    }
  }

  IconData _ikonStatus(String status) {
    switch (status) {
      case 'Menunggu':
        return Icons.schedule_rounded;
      case 'Diproses':
        return Icons.sync_rounded;
      case 'Selesai':
        return Icons.check_circle_rounded;
      case 'Ditolak':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  String _formatTanggal(DateTime date) {
    final hari = date.day.toString().padLeft(2, '0');
    final bulan = date.month.toString().padLeft(2, '0');

    return '$hari/$bulan/${date.year}';
  }

  String _tanggal(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'Tanggal tidak tersedia';
    }

    return _formatTanggal(
      timestamp.toDate().toLocal(),
    );
  }

  String _tanggalDanWaktu(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'Tanggal tidak tersedia';
    }

    final date = timestamp.toDate().toLocal();

    final jam = date.hour.toString().padLeft(2, '0');
    final menit = date.minute.toString().padLeft(2, '0');

    return '${_formatTanggal(date)} • $jam:$menit';
  }

  void _pesan(
    String pesan, {
    Color warna = ungu,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: warna,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  BoxDecoration _dekorasiCard({
    Color warna = Colors.white,
    double radius = 20,
  }) {
    return BoxDecoration(
      color: warna,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: garis),
      boxShadow: [
        BoxShadow(
          color: unguTua.withValues(alpha: 0.045),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // ============================================================
  // RESET FILTER
  // ============================================================

  void _resetFilter() {
    _searchController.clear();

    setState(() {
      _kataKunci = '';
      _filterStatus = '';
      _filterKategori = '';
      _filterTanggal = null;
    });
  }

  // ============================================================
  // FILTER RENTANG TANGGAL
  // ============================================================

  Future<void> _pilihRentangTanggal() async {
    final sekarang = DateTime.now();

    final hariIni = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    );

    final hasil = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: hariIni,
      initialDateRange: _filterTanggal,
      helpText: 'Pilih Rentang Tanggal',
      cancelText: 'Batal',
      confirmText: 'Terapkan',
      saveText: 'Terapkan',
      errorFormatText: 'Format tanggal tidak valid.',
      errorInvalidText: 'Tanggal tidak valid.',
      errorInvalidRangeText:
          'Rentang tanggal tidak valid.',
      fieldStartLabelText: 'Tanggal awal',
      fieldEndLabelText: 'Tanggal akhir',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ungu,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: teks,
            ),
          ),
          child: child!,
        );
      },
    );

    if (hasil == null || !mounted) return;

    setState(() {
      _filterTanggal = hasil;
    });
  }

  bool _cocokRentangTanggal(dynamic timestamp) {
    if (_filterTanggal == null) {
      return true;
    }

    if (timestamp is! Timestamp) {
      return false;
    }

    final tanggalLaporan = DateUtils.dateOnly(
      timestamp.toDate().toLocal(),
    );

    final tanggalAwal = DateUtils.dateOnly(
      _filterTanggal!.start,
    );

    final tanggalAkhir = DateUtils.dateOnly(
      _filterTanggal!.end,
    );

    return !tanggalLaporan.isBefore(tanggalAwal) &&
        !tanggalLaporan.isAfter(tanggalAkhir);
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _logout() async {
    if (_sedangLogout) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: const Icon(
            Icons.logout_rounded,
            color: ungu,
            size: 36,
          ),
          title: const Text('Keluar dari akun?'),
          content: const Text(
            'Apakah kamu yakin ingin keluar '
            'dari Dashboard Admin?',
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
              style: FilledButton.styleFrom(
                backgroundColor: unguTua,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted || _sedangLogout) return;

    setState(() {
      _sedangLogout = true;
    });

    try {
      // Lepaskan StreamBuilder sebelum mengakhiri sesi Firebase.
      await WidgetsBinding.instance.endOfFrame;

      await AuthService().logout();

      if (!mounted) return;

      Navigator.of(context).popUntil(
        (route) => route.isFirst,
      );
    } catch (e) {
      debugPrint('ERROR LOGOUT: $e');

      if (mounted) {
        setState(() {
          _sedangLogout = false;
        });

        _pesan(
          'Gagal keluar. Silakan coba kembali.',
          warna: merah,
        );
      }
    }
  }

  // ============================================================
  // DIALOG KONFIRMASI STATUS
  // ============================================================

  Future<bool> _konfirmasiStatus(
    String statusLama,
    String statusBaru,
  ) async {
    final warna = _warnaStatus(statusBaru);

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Icon(
            _ikonStatus(statusBaru),
            color: warna,
            size: 38,
          ),
          title: const Text('Ubah status laporan?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Status laporan akan diubah menjadi:',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment:
                    WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  _labelStatus(statusLama),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: teksSekunder,
                    size: 18,
                  ),
                  _labelStatus(statusBaru),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: warna,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Ubah Status'),
            ),
          ],
        );
      },
    );

    return hasil == true;
  }

  // ============================================================
  // DIALOG CATATAN
  // Digunakan untuk:
  // 1. Tambah/edit catatan admin
  // 2. Alasan penolakan
  // 3. Hasil tindak lanjut
  // ============================================================

  Future<String?> _dialogCatatan({
    required String judul,
    required String deskripsi,
    required String hint,
    required String pesanValidasi,
    required String tombol,
    required IconData ikon,
    required Color warna,
    String catatanAwal = '',
    bool statusFinal = false,
  }) async {
    final formKey = GlobalKey<FormState>();

    String catatan = catatanAwal;

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              ikon,
              color: warna,
              size: 34,
            ),
          ),
          title: Text(
            judul,
            style: const TextStyle(
              color: teks,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      deskripsi,
                      style: const TextStyle(
                        color: teksSekunder,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 18),

                    TextFormField(
                      initialValue: catatanAwal,
                      maxLines: 5,
                      maxLength: 500,
                      onChanged: (value) {
                        catatan = value;
                      },
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return pesanValidasi;
                        }

                        if (value.trim().length > 500) {
                          return 'Maksimal 500 karakter.';
                        }

                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: const TextStyle(
                          color: teksSekunder,
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: latar,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: garis),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: garis),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: warna,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    // Peringatan jika status menjadi final
                    if (statusFinal)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: warna.withValues(
                            alpha: 0.075,
                          ),
                          borderRadius:
                              BorderRadius.circular(12),
                          border: Border.all(
                            color: warna.withValues(
                              alpha: 0.18,
                            ),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              color: warna,
                              size: 18,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'Status laporan akan '
                                'dikunci setelah disimpan '
                                'dan tidak dapat diubah '
                                'kembali.',
                                style: TextStyle(
                                  color: warna,
                                  fontSize: 12,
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
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: warna,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (formKey.currentState?.validate() !=
                    true) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  catatan.trim(),
                );
              },
              icon: const Icon(
                Icons.check_rounded,
                size: 18,
              ),
              label: Text(tombol),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // UBAH STATUS LAPORAN
  // ============================================================

  Future<void> _ubahStatus(
    String id,
    String statusLama,
    String statusBaru,
  ) async {
    if (_laporanLoading.contains(id)) return;

    if (statusLama == statusBaru) return;

    // Validasi status final
    if (_service.isStatusFinal(statusLama)) {
      _pesan(
        'Status laporan sudah dikunci.',
        warna: merah,
      );

      return;
    }

    // Validasi alur perubahan status
    if (!_service.isPerubahanStatusValid(
      statusLama,
      statusBaru,
    )) {
      _pesan(
        'Perubahan status tidak diperbolehkan.',
        warna: merah,
      );

      return;
    }

    String? catatan;

    // ========================================================
    // STATUS DITOLAK
    // ========================================================

    if (statusBaru == 'Ditolak') {
      catatan = await _dialogCatatan(
        judul: 'Tolak Laporan',
        deskripsi:
            'Tuliskan alasan penolakan agar pelapor '
            'mengetahui mengapa laporannya tidak '
            'dapat ditindaklanjuti.',
        hint: 'Contoh: Laporan tidak sesuai kategori...',
        pesanValidasi:
            'Alasan penolakan wajib diisi.',
        tombol: 'Tolak Laporan',
        ikon: Icons.cancel_outlined,
        warna: merah,
        statusFinal: true,
      );

      if (catatan == null) return;
    }

    // ========================================================
    // STATUS SELESAI
    // ========================================================

    else if (statusBaru == 'Selesai') {
      catatan = await _dialogCatatan(
        judul: 'Selesaikan Laporan',
        deskripsi:
            'Tuliskan hasil tindak lanjut atau '
            'perbaikan fasilitas yang telah dilakukan.',
        hint:
            'Contoh: Fasilitas telah diperbaiki '
            'dan dapat digunakan kembali.',
        pesanValidasi:
            'Hasil tindak lanjut wajib diisi.',
        tombol: 'Selesaikan',
        ikon: Icons.check_circle_outline_rounded,
        warna: hijau,
        statusFinal: true,
      );

      if (catatan == null) return;
    }

    // ========================================================
    // STATUS DIPROSES
    // ========================================================

    else {
      final konfirmasi = await _konfirmasiStatus(
        statusLama,
        statusBaru,
      );

      if (!konfirmasi) return;
    }

    if (!mounted || _laporanLoading.contains(id)) {
      return;
    }

    setState(() {
      _laporanLoading.add(id);
    });

    try {
      await _service.updateStatus(
        id,
        statusBaru,
        catatan: catatan,
      );

      _pesan(
        'Status berhasil diubah menjadi $statusBaru.',
        warna: _warnaStatus(statusBaru),
      );
    } catch (e) {
      debugPrint('ERROR UPDATE STATUS: $e');

      _pesan(
        'Gagal mengubah status. '
        'Periksa kondisi laporan dan coba kembali.',
        warna: merah,
      );
    } finally {
      if (mounted) {
        setState(() {
          _laporanLoading.remove(id);
        });
      }
    }
  }

  // ============================================================
  // TAMBAH DAN EDIT CATATAN ADMIN
  // ============================================================

  Future<void> _editCatatanAdmin(
    String id,
    String catatanSaatIni,
  ) async {
    if (_laporanLoading.contains(id)) return;

    final hasil = await _dialogCatatan(
      judul: catatanSaatIni.isEmpty
          ? 'Tambah Catatan Admin'
          : 'Edit Catatan Admin',
      deskripsi:
          'Berikan informasi mengenai perkembangan '
          'atau tindak lanjut laporan kepada pelapor.',
      hint: 'Tuliskan catatan admin...',
      pesanValidasi: 'Catatan tidak boleh kosong.',
      tombol: 'Simpan Catatan',
      ikon: Icons.edit_note_rounded,
      warna: ungu,
      catatanAwal: catatanSaatIni,
    );

    if (hasil == null ||
        !mounted ||
        _laporanLoading.contains(id)) {
      return;
    }

    setState(() {
      _laporanLoading.add(id);
    });

    try {
      await _service.updateCatatanAdmin(
        id,
        hasil,
      );

      _pesan(
        'Catatan admin berhasil disimpan.',
        warna: hijau,
      );
    } catch (e) {
      debugPrint('ERROR SIMPAN CATATAN: $e');

      _pesan(
        'Gagal menyimpan catatan admin.',
        warna: merah,
      );
    } finally {
      if (mounted) {
        setState(() {
          _laporanLoading.remove(id);
        });
      }
    }
  }

  // ============================================================
  // NAVIGASI DETAIL LAPORAN
  // ============================================================

  void _bukaDetail(Map<String, dynamic> data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailReportScreen(
          data: data,
        ),
      ),
    );
  }

  // ============================================================
  // TOP NAVIGATION
  // ============================================================

  Widget _topNavigation() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 13,
      ),
      decoration: _dekorasiCard(radius: 18),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [unguTua, ungu],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.dashboard_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'SILAPOR',
                  style: TextStyle(
                    color: unguTua,
                    fontSize: 17,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Administrator',
                  style: TextStyle(
                    fontSize: 11,
                    color: teksSekunder,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed:
                _sedangLogout ? null : _logout,
            style: TextButton.styleFrom(
              foregroundColor: unguTua,
              backgroundColor: unguMuda,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
            ),
            label: Text(
              _sedangLogout ? 'Keluar...' : 'Keluar',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER DASHBOARD
  // ============================================================

  Widget _headerDashboard(
    int total,
    int menunggu,
  ) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2B124C),
            Color(0xFF4C1587),
            Color(0xFF7518C9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: ungu.withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -55,
            top: -70,
            child: Container(
              width: 235,
              height: 235,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(
                  alpha: 0.045,
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: -100,
            child: Container(
              width: 220,
              height: 220,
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
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang, Admin!',
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: 0.8,
                    ),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Dashboard Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Kelola, pantau, dan tindak lanjuti '
                  'laporan fasilitas kampus.',
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: 0.8,
                    ),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _headerBadge(
                      Icons.folder_open_rounded,
                      '$total laporan terdaftar',
                    ),
                    _headerBadge(
                      Icons.schedule_rounded,
                      '$menunggu menunggu tindak lanjut',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerBadge(
    IconData ikon,
    String label,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ikon,
            color: Colors.white,
            size: 16,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // JUDUL SECTION
  // ============================================================

  Widget _judulSection(
    String judul,
    String deskripsi,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: teks,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          deskripsi,
          style: const TextStyle(
            fontSize: 12,
            color: teksSekunder,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // STATISTIK LAPORAN
  // ============================================================

  Widget _statistik({
    required String judul,
    required int jumlah,
    required IconData ikon,
    required Color warna,
    required String filter,
    bool horizontal = false,
  }) {
    final aktif = _filterStatus == filter;

    final ikonWidget = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(
        ikon,
        color: warna,
        size: 21,
      ),
    );

    final informasi = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          jumlah.toString(),
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            color: teks,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          judul,
          style: const TextStyle(
            color: teksSekunder,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: aktif
              ? warna.withValues(alpha: 0.055)
              : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: aktif
                ? warna.withValues(alpha: 0.50)
                : garis,
            width: aktif ? 1.4 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: unguTua.withValues(alpha: 0.035),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            setState(() {
              _filterStatus = filter;
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: horizontal
                ? Row(
                    children: [
                      ikonWidget,
                      const SizedBox(width: 14),
                      Expanded(child: informasi),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: warna,
                        size: 20,
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ikonWidget,
                          const Spacer(),
                          if (aktif)
                            Icon(
                              Icons.check_circle_outline,
                              color: warna,
                              size: 17,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      informasi,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _ringkasanLaporan(
    int total,
    Map<String, int> jumlahStatus,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final lebar = constraints.maxWidth;
        final desktop = lebar >= 850;

        const jarak = 12.0;

        final jumlahKolom = desktop
            ? 5
            : lebar >= 600
                ? 4
                : 2;

        final lebarCard =
            (lebar - (jumlahKolom - 1) * jarak) /
                jumlahKolom;

        return Wrap(
          spacing: jarak,
          runSpacing: jarak,
          children: [
            SizedBox(
              width: desktop ? lebarCard : lebar,
              child: _statistik(
                judul: 'Total Laporan',
                jumlah: total,
                ikon: Icons.folder_open_rounded,
                warna: ungu,
                filter: '',
                horizontal: !desktop,
              ),
            ),
            ..._statusList.map(
              (status) {
                return SizedBox(
                  width: lebarCard,
                  child: _statistik(
                    judul: status,
                    jumlah: jumlahStatus[status] ?? 0,
                    ikon: _ikonStatus(status),
                    warna: _warnaStatus(status),
                    filter: status,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // LABEL STATUS
  // ============================================================

  Widget _labelStatus(String status) {
    final warna = _warnaStatus(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _ikonStatus(status),
            size: 14,
            color: warna,
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: warna,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    String? hint,
    String? label,
    IconData? ikon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      hintStyle: const TextStyle(
        color: teksSekunder,
        fontSize: 12,
      ),
      labelStyle: const TextStyle(
        color: teksSekunder,
        fontSize: 12,
      ),
      prefixIcon: ikon == null
          ? null
          : Icon(
              ikon,
              size: 20,
              color: ungu,
            ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: latar,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: garis),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: ungu,
          width: 1.3,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: garis),
      ),
    );
  }

  // ============================================================
  // SEARCH BAR
  // ============================================================

  Widget _searchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _kataKunci = value;
        });
      },
      style: const TextStyle(
        color: teks,
        fontSize: 13,
      ),
      decoration: _inputDecoration(
        hint: 'Cari laporan, pelapor, lokasi...',
        ikon: Icons.search_rounded,
        suffixIcon: _kataKunci.isNotEmpty
            ? IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                ),
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _kataKunci = '';
                  });
                },
              )
            : null,
      ),
    );
  }

  // ============================================================
  // DROPDOWN FILTER
  // ============================================================

  Widget _dropdownFilter({
    required String value,
    required String label,
    required List<String> pilihan,
    required ValueChanged<String?> onChanged,
  }) {
    return InputDecorator(
      decoration: _inputDecoration(
        label: label,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          isExpanded: true,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(14),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: teksSekunder,
          ),
          style: const TextStyle(
            color: teks,
            fontSize: 13,
          ),
          items: [
            const DropdownMenuItem<String>(
              value: '',
              child: Text('Semua'),
            ),
            ...pilihan.map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ============================================================
  // KOMPONEN FILTER TANGGAL
  // ============================================================

  Widget _dateFilter() {
    final aktif = _filterTanggal != null;

    final label = aktif
        ? '${_formatTanggal(_filterTanggal!.start)}'
            ' - '
            '${_formatTanggal(_filterTanggal!.end)}'
        : 'Semua Tanggal';

    return Container(
      decoration: BoxDecoration(
        color: aktif
            ? ungu.withValues(alpha: 0.05)
            : latar,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: aktif
              ? ungu.withValues(alpha: 0.4)
              : garis,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: _pilihRentangTanggal,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 15,
                ),
                foregroundColor: ungu,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(13),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.date_range_outlined,
                    color: ungu,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: aktif
                            ? ungu
                            : teksSekunder,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (aktif)
            IconButton(
              tooltip: 'Hapus filter tanggal',
              onPressed: () {
                setState(() {
                  _filterTanggal = null;
                });
              },
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: ungu,
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // SELURUH FILTER LAPORAN
  // ============================================================

  Widget _filterLaporan(List<String> kategori) {
    final kategoriAktif =
        kategori.contains(_filterKategori)
            ? _filterKategori
            : '';

    final adaFilter =
        _kataKunci.isNotEmpty ||
        _filterStatus.isNotEmpty ||
        kategoriAktif.isNotEmpty ||
        _filterTanggal != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dekorasiCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final lebar = constraints.maxWidth;

              final statusWidget = _dropdownFilter(
                value: _filterStatus,
                label: 'Status Laporan',
                pilihan: _statusList,
                onChanged: (value) {
                  setState(() {
                    _filterStatus = value ?? '';
                  });
                },
              );

              final kategoriWidget = _dropdownFilter(
                value: kategoriAktif,
                label: 'Kategori',
                pilihan: kategori,
                onChanged: (value) {
                  setState(() {
                    _filterKategori = value ?? '';
                  });
                },
              );

              // DESKTOP
              if (lebar >= 1000) {
                return Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _searchBar(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: statusWidget,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: kategoriWidget,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: _dateFilter(),
                    ),
                  ],
                );
              }

              // TABLET DAN MOBILE
              return Column(
                children: [
                  _searchBar(),
                  const SizedBox(height: 14),

                  if (lebar >= 280)
                    Row(
                      children: [
                        Expanded(
                          child: statusWidget,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: kategoriWidget,
                        ),
                      ],
                    )
                  else ...[
                    statusWidget,
                    const SizedBox(height: 10),
                    kategoriWidget,
                  ],

                  const SizedBox(height: 12),

                  _dateFilter(),
                ],
              );
            },
          ),

          // Informasi rentang tanggal yang dipilih
          if (_filterTanggal != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              crossAxisAlignment:
                  WrapCrossAlignment.center,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: ungu,
                  size: 15,
                ),
                Text(
                  'Periode: '
                  '${_formatTanggal(_filterTanggal!.start)}'
                  ' s.d. '
                  '${_formatTanggal(_filterTanggal!.end)}',
                  style: const TextStyle(
                    color: ungu,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],

          if (adaFilter) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _resetFilter,
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 17,
                ),
                label: const Text('Reset Filter'),
                style: TextButton.styleFrom(
                  foregroundColor: ungu,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // STATUS FINAL / TERKUNCI
  // ============================================================

  Widget _statusTerkunci(String status) {
    return Tooltip(
      message:
          'Laporan $status. Status tidak dapat diubah.',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF0EDF3),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: garis),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              color: teksSekunder,
              size: 16,
            ),
            SizedBox(width: 7),
            Text(
              'Status Terkunci',
              style: TextStyle(
                color: teksSekunder,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // MENU UBAH STATUS
  // ============================================================

  Widget _menuStatus(
    String id,
    String statusSaatIni,
  ) {
    final loading = _laporanLoading.contains(id);

    // Status final tidak dapat diubah kembali
    if (_service.isStatusFinal(statusSaatIni)) {
      return _statusTerkunci(statusSaatIni);
    }

    // Mengambil status yang diperbolehkan dari service
    final pilihanStatus = _service.getStatusBerikutnya(
      statusSaatIni,
    );

    if (pilihanStatus.isEmpty) {
      return const Text(
        'Status tidak valid',
        style: TextStyle(
          color: merah,
          fontSize: 11,
        ),
      );
    }

    return PopupMenuButton<String>(
      enabled: !loading,
      tooltip: 'Ubah status laporan',
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      onSelected: (statusBaru) {
        _ubahStatus(
          id,
          statusSaatIni,
          statusBaru,
        );
      },
      itemBuilder: (context) {
        return pilihanStatus.map(
          (status) {
            return PopupMenuItem<String>(
              value: status,
              child: Row(
                children: [
                  Icon(
                    _ikonStatus(status),
                    color: _warnaStatus(status),
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      status,
                      style: TextStyle(
                        color: _warnaStatus(status),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: unguMuda,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ungu,
                ),
              )
            else
              const Icon(
                Icons.sync_rounded,
                color: ungu,
                size: 17,
              ),
            const SizedBox(width: 7),
            const Flexible(
              child: Text(
                'Ubah Status',
                style: TextStyle(
                  color: ungu,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: ungu,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INFO KECIL LAPORAN
  // ============================================================

  Widget _infoKecil(
    IconData ikon,
    String informasi,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ikon,
          color: teksSekunder,
          size: 16,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            informasi,
            style: const TextStyle(
              color: teksSekunder,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // KOTAK CATATAN ADMIN
  // ============================================================

  Widget _kotakCatatan(
    String catatan,
    String status,
  ) {
    final warna = status == 'Ditolak'
        ? merah
        : status == 'Selesai'
            ? hijau
            : ungu;

    final judul = status == 'Ditolak'
        ? 'Alasan Penolakan'
        : status == 'Selesai'
            ? 'Hasil Tindak Lanjut'
            : 'Catatan Admin';

    final ikon = status == 'Ditolak'
        ? Icons.info_outline_rounded
        : status == 'Selesai'
            ? Icons.task_alt_rounded
            : Icons.sticky_note_2_outlined;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: warna.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ikon,
                color: warna,
                size: 17,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  judul,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: warna,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            catatan,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: teksSekunder,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // KARTU LAPORAN MOBILE
  // ============================================================

  Widget _kartuLaporan(
    String id,
    Map<String, dynamic> data,
  ) {
    final status = _statusLaporan(data);

    final catatan = _ambilTeks(
      data['catatanAdmin'],
      '',
    );

    final loading = _laporanLoading.contains(id);

    final statusFinal = _service.isStatusFinal(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: _dekorasiCard(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul laporan
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: unguMuda,
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: ungu,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _ambilTeks(
                    data['judul'],
                    'Tanpa judul',
                  ),
                  style: const TextStyle(
                    color: teks,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _labelStatus(status),

          const SizedBox(height: 16),

          _infoKecil(
            Icons.category_outlined,
            _ambilTeks(data['kategori']),
          ),

          const SizedBox(height: 8),

          _infoKecil(
            Icons.location_on_outlined,
            _ambilTeks(data['lokasi']),
          ),

          const SizedBox(height: 8),

          _infoKecil(
            Icons.person_outline_rounded,
            _ambilTeks(
              data['namaPelapor'],
              'Pelapor',
            ),
          ),

          const SizedBox(height: 8),

          _infoKecil(
            Icons.calendar_today_outlined,
            _tanggal(data['createdAt']),
          ),

          // Waktu pembaruan status
          if (data['statusUpdatedAt'] is Timestamp) ...[
            const SizedBox(height: 8),
            _infoKecil(
              Icons.update_rounded,
              'Status diperbarui: '
              '${_tanggalDanWaktu(data['statusUpdatedAt'])}',
            ),
          ],

          // Catatan admin, alasan penolakan,
          // atau hasil tindak lanjut
          if (catatan.isNotEmpty) ...[
            const SizedBox(height: 16),
            _kotakCatatan(
              catatan,
              status,
            ),
          ],

          const SizedBox(height: 16),

          const Divider(
            color: garis,
            height: 1,
          ),

          const SizedBox(height: 13),

          // Tombol aksi
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment:
                WrapCrossAlignment.center,
            children: [
              _menuStatus(
                id,
                status,
              ),

              // Status final tetap dapat diberi
              // atau diperbarui catatannya.
              TextButton.icon(
                onPressed: loading
                    ? null
                    : () {
                        _editCatatanAdmin(
                          id,
                          catatan,
                        );
                      },
                icon: const Icon(
                  Icons.edit_note_rounded,
                  size: 18,
                ),
                label: Text(
                  catatan.isEmpty
                      ? 'Tambah Catatan'
                      : 'Edit Catatan',
                  style: const TextStyle(
                    fontSize: 12,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: ungu,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 11,
                  ),
                ),
              ),
            ],
          ),

          if (statusFinal) ...[
            const SizedBox(height: 8),
            const Text(
              'Penanganan laporan telah berakhir.',
              style: TextStyle(
                color: teksSekunder,
                fontSize: 11,
              ),
            ),
          ],

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                _bukaDetail(data);
              },
              style: FilledButton.styleFrom(
                backgroundColor: unguTua,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(
                Icons.visibility_outlined,
                size: 17,
              ),
              label: const Text(
                'Lihat Detail Laporan',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // KOMPONEN TABEL
  // ============================================================

  Widget _cellHeader(String judul) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 17,
      ),
      child: Text(
        judul,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: unguTua,
        ),
      ),
    );
  }

  Widget _cell(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 18,
      ),
      child: child,
    );
  }

  Widget _tombolIkon({
    required IconData ikon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: unguMuda,
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        color: ungu,
        iconSize: 20,
        constraints: const BoxConstraints(
          minWidth: 38,
          minHeight: 38,
        ),
        padding: const EdgeInsets.all(9),
        icon: Icon(ikon),
      ),
    );
  }

  // ============================================================
  // TABEL LAPORAN DESKTOP
  // ============================================================

  Widget _tabelLaporan(List<ReportDoc> dokumen) {
    return Container(
      decoration: _dekorasiCard(),
      clipBehavior: Clip.antiAlias,
      child: Table(
        defaultVerticalAlignment:
            TableCellVerticalAlignment.middle,
        columnWidths: const {
          0: FlexColumnWidth(0.45),
          1: FlexColumnWidth(2.5),
          2: FlexColumnWidth(1.5),
          3: FlexColumnWidth(1.25),
          4: FlexColumnWidth(1.45),
          5: FlexColumnWidth(2.2),
        },
        border: const TableBorder(
          horizontalInside: BorderSide(
            color: garis,
          ),
        ),
        children: [
          // HEADER TABEL
          TableRow(
            decoration: const BoxDecoration(
              color: Color(0xFFF0EAF7),
            ),
            children: [
              _cellHeader('No.'),
              _cellHeader('Laporan'),
              _cellHeader('Pelapor'),
              _cellHeader('Tanggal'),
              _cellHeader('Status'),
              _cellHeader('Aksi'),
            ],
          ),

          // ISI TABEL
          ...dokumen.asMap().entries.map(
            (entry) {
              final index = entry.key;
              final doc = entry.value;
              final data = doc.data();

              final status = _statusLaporan(data);

              final catatan = _ambilTeks(
                data['catatanAdmin'],
                '',
              );

              final loading =
                  _laporanLoading.contains(doc.id);

              final warnaCatatan =
                  status == 'Ditolak'
                      ? merah
                      : status == 'Selesai'
                          ? hijau
                          : ungu;

              final labelCatatan =
                  status == 'Ditolak'
                      ? 'Alasan penolakan'
                      : status == 'Selesai'
                          ? 'Hasil tindak lanjut'
                          : 'Catatan';

              return TableRow(
                decoration: BoxDecoration(
                  color: index.isEven
                      ? Colors.white
                      : const Color(0xFFFCFAFE),
                ),
                children: [
                  // NOMOR
                  _cell(
                    Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: teksSekunder,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  // INFORMASI LAPORAN
                  _cell(
                    Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          _ambilTeks(
                            data['judul'],
                            'Tanpa judul',
                          ),
                          style: const TextStyle(
                            color: teks,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),

                        _infoKecil(
                          Icons.category_outlined,
                          _ambilTeks(data['kategori']),
                        ),

                        const SizedBox(height: 5),

                        _infoKecil(
                          Icons.location_on_outlined,
                          _ambilTeks(data['lokasi']),
                        ),

                        if (catatan.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            '$labelCatatan: $catatan',
                            maxLines: 3,
                            overflow:
                                TextOverflow.ellipsis,
                            style: TextStyle(
                              color: warnaCatatan,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // NAMA PELAPOR
                  _cell(
                    Text(
                      _ambilTeks(
                        data['namaPelapor'],
                        'Pelapor',
                      ),
                      style: const TextStyle(
                        color: teks,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  // TANGGAL LAPORAN
                  _cell(
                    Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          _tanggal(data['createdAt']),
                          style: const TextStyle(
                            color: teksSekunder,
                            fontSize: 12,
                          ),
                        ),
                        if (data['statusUpdatedAt']
                            is Timestamp) ...[
                          const SizedBox(height: 7),
                          const Text(
                            'Status diperbarui:',
                            style: TextStyle(
                              color: teksSekunder,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _tanggalDanWaktu(
                              data['statusUpdatedAt'],
                            ),
                            style: const TextStyle(
                              color: teksSekunder,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // STATUS
                  _cell(
                    Align(
                      alignment:
                          Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _labelStatus(status),
                      ),
                    ),
                  ),

                  // AKSI LAPORAN
                  _cell(
                    Wrap(
                      spacing: 7,
                      runSpacing: 8,
                      crossAxisAlignment:
                          WrapCrossAlignment.center,
                      children: [
                        _menuStatus(
                          doc.id,
                          status,
                        ),
                        _tombolIkon(
                          ikon: Icons.edit_note_rounded,
                          tooltip: catatan.isEmpty
                              ? 'Tambah Catatan'
                              : 'Edit Catatan',
                          onPressed: loading
                              ? null
                              : () {
                                  _editCatatanAdmin(
                                    doc.id,
                                    catatan,
                                  );
                                },
                        ),
                        _tombolIkon(
                          ikon:
                              Icons.visibility_outlined,
                          tooltip: 'Lihat Detail',
                          onPressed: () {
                            _bukaDetail(data);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _emptyState({
    required bool hasilFilter,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 38,
      ),
      decoration: _dekorasiCard(),
      child: Column(
        children: [
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              color: unguMuda,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              hasilFilter
                  ? Icons.search_off_rounded
                  : Icons.inbox_outlined,
              color: ungu,
              size: 36,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            hasilFilter
                ? 'Laporan tidak ditemukan'
                : 'Belum ada laporan',
            style: const TextStyle(
              color: teks,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasilFilter
                ? 'Tidak ada laporan yang sesuai '
                    'dengan pencarian atau filter.'
                : 'Laporan fasilitas kampus yang '
                    'masuk akan ditampilkan di sini.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: teksSekunder,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          if (hasilFilter) ...[
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: _resetFilter,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
              ),
              label: const Text('Reset Filter'),
              style: OutlinedButton.styleFrom(
                foregroundColor: ungu,
                side: const BorderSide(color: ungu),
              ),
            ),
          ],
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
            maxWidth: 420,
          ),
          padding: const EdgeInsets.all(30),
          decoration: _dekorasiCard(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: merah,
                size: 46,
              ),
              const SizedBox(height: 16),
              const Text(
                'Gagal Memuat Laporan',
                style: TextStyle(
                  color: teks,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Terjadi kesalahan saat mengambil '
                'data laporan. Periksa koneksi '
                'dan akses Firebase.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: teksSekunder,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed:
                    _sedangLogout ? null : _logout,
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 18,
                ),
                label: const Text('Keluar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD DASHBOARD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (_sedangLogout) {
      return const Scaffold(
        backgroundColor: latar,
        body: Center(
          child: CircularProgressIndicator(
            color: ungu,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: latar,
      body: SafeArea(
        child: StreamBuilder<
            QuerySnapshot<Map<String, dynamic>>>(
          stream: _laporanStream,
          builder: (context, snapshot) {
            // ERROR
            if (snapshot.hasError) {
              debugPrint(
                'ERROR MEMUAT LAPORAN: '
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
                  color: ungu,
                ),
              );
            }

            final dokumen =
                snapshot.data?.docs ?? <ReportDoc>[];

            final total = dokumen.length;

            // ==================================================
            // MENGHITUNG STATISTIK
            // ==================================================

            final jumlahStatus = <String, int>{
              for (final status in _statusList)
                status: 0,
            };

            int statusTidakDiketahui = 0;

            for (final doc in dokumen) {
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

            // ==================================================
            // MENGAMBIL KATEGORI DARI FIRESTORE
            // ==================================================

            final kategori = dokumen
                .map(
                  (doc) => _ambilTeks(
                    doc.data()['kategori'],
                    '',
                  ),
                )
                .where(
                  (item) => item.isNotEmpty,
                )
                .toSet()
                .toList()
              ..sort();

            final kategoriAktif =
                kategori.contains(_filterKategori)
                    ? _filterKategori
                    : '';

            final keyword =
                _kataKunci.trim().toLowerCase();

            // ==================================================
            // PROSES FILTER LAPORAN
            // ==================================================

            final laporanTerfilter = dokumen.where(
              (doc) {
                final data = doc.data();

                // Filter status
                final cocokStatus =
                    _filterStatus.isEmpty ||
                    _statusLaporan(data) ==
                        _filterStatus;

                // Filter kategori
                final cocokKategori =
                    kategoriAktif.isEmpty ||
                    _ambilTeks(
                          data['kategori'],
                          '',
                        ) ==
                        kategoriAktif;

                // Filter tanggal pembuatan
                final cocokTanggal =
                    _cocokRentangTanggal(
                  data['createdAt'],
                );

                // Pencarian
                final teksPencarian = [
                  _ambilTeks(data['judul'], ''),
                  _ambilTeks(data['namaPelapor'], ''),
                  _ambilTeks(data['kategori'], ''),
                  _ambilTeks(data['lokasi'], ''),
                  _ambilTeks(data['catatanAdmin'], ''),
                  _statusLaporan(data),
                  _tanggal(data['createdAt']),
                ].join(' ').toLowerCase();

                final cocokPencarian =
                    keyword.isEmpty ||
                    teksPencarian.contains(keyword);

                return cocokStatus &&
                    cocokKategori &&
                    cocokTanggal &&
                    cocokPencarian;
              },
            ).toList();

            // ==================================================
            // RESPONSIVE LAYOUT
            // ==================================================

            return LayoutBuilder(
              builder: (context, constraints) {
                final desktop =
                    constraints.maxWidth >= 1050;

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    desktop ? 32 : 16,
                    18,
                    desktop ? 32 : 16,
                    28,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(
                        maxWidth: 1280,
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.stretch,
                        children: [
                          // NAVIGASI
                          _topNavigation(),

                          const SizedBox(height: 20),

                          // HEADER DASHBOARD
                          _headerDashboard(
                            total,
                            jumlahStatus['Menunggu'] ?? 0,
                          ),

                          const SizedBox(height: 28),

                          // STATISTIK
                          _judulSection(
                            'Ringkasan Laporan',
                            'Pantau perkembangan seluruh '
                            'laporan fasilitas kampus.',
                          ),

                          const SizedBox(height: 15),

                          _ringkasanLaporan(
                            total,
                            jumlahStatus,
                          ),

                          if (statusTidakDiketahui > 0) ...[
                            const SizedBox(height: 10),
                            Text(
                              '$statusTidakDiketahui laporan '
                              'memiliki status tidak diketahui.',
                              style: const TextStyle(
                                color: merah,
                                fontSize: 12,
                              ),
                            ),
                          ],

                          const SizedBox(height: 30),

                          // JUDUL DAFTAR LAPORAN
                          Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _judulSection(
                                  'Daftar Laporan',
                                  'Kelola dan tindak lanjuti '
                                  'laporan yang masuk.',
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: unguMuda,
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${laporanTerfilter.length}'
                                  ' dari $total',
                                  style: const TextStyle(
                                    color: ungu,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          // FILTER
                          _filterLaporan(kategori),

                          const SizedBox(height: 18),

                          // DAFTAR LAPORAN
                          if (laporanTerfilter.isEmpty)
                            _emptyState(
                              hasilFilter:
                                  dokumen.isNotEmpty,
                            )
                          else if (desktop)
                            _tabelLaporan(
                              laporanTerfilter,
                            )
                          else
                            ...laporanTerfilter.map(
                              (doc) => _kartuLaporan(
                                doc.id,
                                doc.data(),
                              ),
                            ),

                          const SizedBox(height: 22),

                          // FOOTER
                          const Center(
                            child: Column(
                              children: [
                                Text(
                                  'SILAPOR',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: unguTua,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Sistem Pelaporan '
                                  'Fasilitas Kampus',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: teksSekunder,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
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
      ),
    );
  }
}
