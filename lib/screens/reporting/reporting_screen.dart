import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';

class ReportingScreen extends StatefulWidget {
  final String uid;
  final String nama;
  final String email;

  const ReportingScreen({
    super.key,
    required this.uid,
    required this.nama,
    required this.email,
  });

  @override
  State<ReportingScreen> createState() =>
      _ReportingScreenState();
}

class _ReportingScreenState extends State<ReportingScreen> {
  // ============================================================
  // WARNA DAN TEMA
  // ============================================================

  static const _primary = Color(0xFF2B124C);
  static const _purple = Color(0xFF7518C9);
  static const _background = Color(0xFFF8F6FA);
  static const _muted = Color(0xFF6E6476);
  static const _border = Color(0xFFECE3F2);
  static const _green = Color(0xFF16803C);
  static const _red = Color(0xFFB3261E);

  // ============================================================
  // CONTROLLER DAN STATE
  // ============================================================

  final _formKey = GlobalKey<FormState>();

  final _judulController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _deskripsiController = TextEditingController();

  final FirestoreService _firestoreService =
      FirestoreService();

  String? _kategori;
  bool _loading = false;

  static const List<String> _kategoriFasilitas = [
    'Fasilitas Elektronik',
    'Fasilitas Ruangan',
    'Fasilitas Kebersihan',
    'Fasilitas Umum',
    'Lainnya',
  ];

  @override
  void dispose() {
    _judulController.dispose();
    _lokasiController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  // ============================================================
  // PESAN NOTIFIKASI
  // ============================================================

  void _pesan(
    String pesan, {
    bool error = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: error ? _red : _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // ============================================================
  // KIRIM LAPORAN KE FIRESTORE
  // ============================================================

  Future<void> _kirimLaporan() async {
    // Mencegah pengiriman laporan secara berulang
    if (_loading) return;

    FocusScope.of(context).unfocus();

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    if (_kategori == null) {
      _pesan(
        'Silakan pilih kategori fasilitas.',
        error: true,
      );
      return;
    }

    // Memeriksa sesi pengguna
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null ||
        currentUser.uid != widget.uid) {
      _pesan(
        'Sesi login tidak valid. Silakan masuk kembali.',
        error: true,
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      // Struktur data tetap sama dengan kode sebelumnya
      await _firestoreService.tambahLaporan({
        'uid': widget.uid,
        'namaPelapor': widget.nama,
        'emailPelapor': widget.email,
        'judul': _judulController.text.trim(),
        'kategori': _kategori,
        'lokasi': _lokasiController.text.trim(),
        'deskripsi': _deskripsiController.text.trim(),
      });

      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      final messenger = ScaffoldMessenger.of(context);

      Navigator.of(context).pop();

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.white,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Laporan berhasil dikirim.',
                  ),
                ),
              ],
            ),
            backgroundColor: _green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
    } catch (e, stackTrace) {
      debugPrint('GAGAL MENGIRIM LAPORAN: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      _pesan(
        'Gagal mengirim laporan. Silakan coba kembali.',
        error: true,
      );
    } finally {
      if (mounted && _loading) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // ============================================================
  // DEKORASI CARD
  // ============================================================

  BoxDecoration _cardDecoration({
    double radius = 22,
  }) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: _border,
      ),
      boxShadow: [
        BoxShadow(
          color: _primary.withValues(alpha: 0.045),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // ============================================================
  // HEADER GRADIENT
  // ============================================================

  Widget _header() {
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
            blurRadius: 24,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -65,
            top: -95,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(
                  alpha: 0.055,
                ),
              ),
            ),
          ),

          Positioned(
            right: 25,
            bottom: -110,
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
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: 0.15,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'PELAPORAN FASILITAS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Laporkan Kerusakan Fasilitas',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Bantu wujudkan lingkungan kampus yang '
                  'aman, nyaman, dan terawat melalui laporanmu.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.7,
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
  // JUDUL SECTION
  // ============================================================

  Widget _sectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF0E5FC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: _purple,
            size: 25,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.25,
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
      ],
    );
  }

  // ============================================================
  // LABEL FORM
  // ============================================================

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text.rich(
        TextSpan(
          text: text,
          style: const TextStyle(
            color: _primary,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          children: const [
            TextSpan(
              text: ' *',
              style: TextStyle(
                color: _red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DEKORASI INPUT
  // ============================================================

  OutlineInputBorder _inputBorder(
    Color color, {
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    bool multiline = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF8D8197),
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),

      prefixIcon: Padding(
        padding: EdgeInsets.only(
          bottom: multiline ? 80 : 0,
        ),
        child: Icon(
          icon,
          color: _purple,
          size: 21,
        ),
      ),

      prefixIconConstraints: const BoxConstraints(
        minWidth: 48,
        minHeight: 48,
      ),

      filled: true,
      fillColor: _background,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),

      border: _inputBorder(
        const Color(0xFFDAD0E2),
      ),

      enabledBorder: _inputBorder(
        const Color(0xFFDAD0E2),
      ),

      focusedBorder: _inputBorder(
        _purple,
        width: 1.5,
      ),

      disabledBorder: _inputBorder(_border),

      errorBorder: _inputBorder(_red),

      focusedErrorBorder: _inputBorder(
        _red,
        width: 1.5,
      ),

      alignLabelWithHint: multiline,
      errorMaxLines: 2,

      errorStyle: const TextStyle(
        fontSize: 12,
        height: 1.4,
      ),
    );
  }

  // ============================================================
  // INPUT JUDUL LAPORAN
  // ============================================================

  Widget _inputJudul() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Nama atau Judul Fasilitas'),

        TextFormField(
          controller: _judulController,
          enabled: !_loading,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,

          style: const TextStyle(
            color: _primary,
            fontSize: 14,
          ),

          decoration: _inputDecoration(
            hint: 'Contoh: Lampu ruang kelas',
            icon: Icons.description_outlined,
          ),

          validator: (value) {
            if (value == null ||
                value.trim().isEmpty) {
              return 'Judul fasilitas wajib diisi.';
            }

            return null;
          },
        ),
      ],
    );
  }

  // ============================================================
  // ICON KATEGORI
  // ============================================================

  IconData _iconKategori(String kategori) {
    switch (kategori) {
      case 'Fasilitas Elektronik':
        return Icons.devices_other_outlined;

      case 'Fasilitas Ruangan':
        return Icons.meeting_room_outlined;

      case 'Fasilitas Kebersihan':
        return Icons.cleaning_services_outlined;

      case 'Fasilitas Umum':
        return Icons.apartment_rounded;

      default:
        return Icons.more_horiz_rounded;
    }
  }

  // ============================================================
  // DROPDOWN KATEGORI
  // ============================================================

  Widget _inputKategori() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Kategori Fasilitas'),

        DropdownButtonFormField<String>(
          // Menggunakan initialValue agar tidak deprecated
          initialValue: _kategori,

          isExpanded: true,

          dropdownColor: Colors.white,

          borderRadius: BorderRadius.circular(14),

          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: _purple,
          ),

          decoration: _inputDecoration(
            hint: 'Pilih kategori fasilitas',
            icon: Icons.category_outlined,
          ),

          hint: const Text(
            'Pilih kategori fasilitas',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Color(0xFF8D8197),
              fontSize: 13,
            ),
          ),

          style: const TextStyle(
            color: _primary,
            fontSize: 14,
          ),

          // Tampilan ketika dropdown ditutup
          selectedItemBuilder: (context) {
            return _kategoriFasilitas.map((kategori) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  kategori,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 14,
                  ),
                ),
              );
            }).toList();
          },

          // Tampilan pilihan kategori
          items: _kategoriFasilitas.map((kategori) {
            return DropdownMenuItem<String>(
              value: kategori,
              child: Row(
                children: [
                  Icon(
                    _iconKategori(kategori),
                    color: _purple,
                    size: 19,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      kategori,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _primary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),

          onChanged: _loading
              ? null
              : (value) {
                  setState(() {
                    _kategori = value;
                  });
                },

          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Kategori wajib dipilih.';
            }

            return null;
          },
        ),
      ],
    );
  }

  // ============================================================
  // INPUT LOKASI
  // ============================================================

  Widget _inputLokasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Lokasi Fasilitas'),

        TextFormField(
          controller: _lokasiController,
          enabled: !_loading,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,

          style: const TextStyle(
            color: _primary,
            fontSize: 14,
          ),

          decoration: _inputDecoration(
            hint: 'Contoh: Gedung B, Lantai 1',
            icon: Icons.location_on_outlined,
          ),

          validator: (value) {
            if (value == null ||
                value.trim().isEmpty) {
              return 'Lokasi fasilitas wajib diisi.';
            }

            return null;
          },
        ),

        const SizedBox(height: 7),

        const Text(
          'Sebutkan gedung, lantai, atau nomor ruangan.',
          style: TextStyle(
            color: _muted,
            fontSize: 11,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // INPUT DESKRIPSI
  // ============================================================

  Widget _inputDeskripsi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Deskripsi Kerusakan'),

        TextFormField(
          controller: _deskripsiController,
          enabled: !_loading,
          minLines: 5,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,

          style: const TextStyle(
            color: _primary,
            fontSize: 14,
            height: 1.5,
          ),

          decoration: _inputDecoration(
            hint: 'Jelaskan kondisi fasilitas secara detail...',
            icon: Icons.notes_rounded,
            multiline: true,
          ),

          validator: (value) {
            if (value == null ||
                value.trim().isEmpty) {
              return 'Deskripsi kerusakan wajib diisi.';
            }

            if (value.trim().length < 10) {
              return 'Deskripsi minimal 10 karakter.';
            }

            return null;
          },
        ),

        const SizedBox(height: 8),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Text(
                'Jelaskan kondisi kerusakan secara jelas.',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),

            const SizedBox(width: 10),

            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _deskripsiController,
              builder: (context, value, child) {
                final jumlah = value.text.trim().length;

                return Text(
                  '$jumlah karakter',
                  style: TextStyle(
                    color: jumlah >= 10
                        ? _green
                        : _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // TOMBOL KIRIM LAPORAN
  // ============================================================

  Widget _tombolKirim() {
    return SizedBox(
      width: double.infinity,

      child: FilledButton(
        onPressed: _loading
            ? null
            : _kirimLaporan,

        style: FilledButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,

          disabledBackgroundColor:
              const Color(0xFFB8A0CA),

          disabledForegroundColor: Colors.white,

          padding: const EdgeInsets.symmetric(
            vertical: 17,
            horizontal: 20,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),

          elevation: 0,
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_loading)
              const SizedBox(
                width: 21,
                height: 21,
                child: CircularProgressIndicator(
                  strokeWidth: 2.3,
                  color: Colors.white,
                ),
              )
            else
              const Icon(
                Icons.send_rounded,
                size: 20,
              ),

            const SizedBox(width: 11),

            Flexible(
              child: Text(
                _loading
                    ? 'Mengirim Laporan...'
                    : 'Kirim Laporan',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // FORMULIR LAPORAN
  // ============================================================

  Widget _formLaporan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _cardDecoration(),

      child: Form(
        key: _formKey,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(
              icon: Icons.assignment_outlined,
              title: 'Informasi Laporan',
              subtitle:
                  'Lengkapi data fasilitas yang bermasalah.',
            ),

            const SizedBox(height: 20),

            const Divider(
              color: _border,
              height: 1,
            ),

            const SizedBox(height: 20),

            const Text(
              '* Seluruh kolom wajib diisi.',
              style: TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 22),

            _inputJudul(),

            const SizedBox(height: 22),

            _inputKategori(),

            const SizedBox(height: 22),

            _inputLokasi(),

            const SizedBox(height: 22),

            _inputDeskripsi(),

            const SizedBox(height: 24),

            const Divider(
              color: _border,
              height: 1,
            ),

            const SizedBox(height: 22),

            _tombolKirim(),

            const SizedBox(height: 8),

            Center(
              child: TextButton(
                onPressed: _loading
                    ? null
                    : () {
                        Navigator.of(context).maybePop();
                      },

                style: TextButton.styleFrom(
                  foregroundColor: _muted,
                ),

                child: const Text(
                  'Batal',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INISIAL PELAPOR
  // ============================================================

  String get _inisial {
    final words = widget.nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);

    if (words.isEmpty) return '?';

    return words
        .take(2)
        .map((word) => word.characters.first)
        .join()
        .toUpperCase();
  }

  // ============================================================
  // INFORMASI PELAPOR
  // ============================================================

  Widget _informasiPelapor() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Pelapor',
            style: TextStyle(
              color: _primary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 17),

          const Divider(
            color: _border,
            height: 1,
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Container(
                width: 54,
                height: 54,

                alignment: Alignment.center,

                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      _primary,
                      _purple,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(17),
                ),

                child: Text(
                  _inisial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.nama,
                      style: const TextStyle(
                        color: _primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Mahasiswa',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),

            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(12),
            ),

            child: Row(
              children: [
                const Icon(
                  Icons.mail_outline_rounded,
                  color: _purple,
                  size: 19,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    widget.email,
                    style: const TextStyle(
                      color: _primary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 13),

          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: _green,
                size: 17,
              ),

              SizedBox(width: 8),

              Expanded(
                child: Text(
                  'Informasi pelapor diambil secara otomatis '
                  'dari akun yang sedang aktif.',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ITEM PANDUAN
  // ============================================================

  Widget _panduanItem({
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              color: const Color(0xFFF0E5FC),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: _purple,
              size: 18,
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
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

  // ============================================================
  // PANDUAN PELAPORAN
  // ============================================================

  Widget _panduanPelaporan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Panduan Pelaporan',
            subtitle:
                'Pastikan laporan mudah dipahami oleh admin.',
          ),

          const SizedBox(height: 20),

          _panduanItem(
            title: 'Gunakan judul yang jelas',
            description:
                'Tuliskan nama fasilitas atau masalah '
                'yang ingin dilaporkan.',
          ),

          _panduanItem(
            title: 'Pilih kategori yang sesuai',
            description:
                'Sesuaikan kategori dengan jenis fasilitas '
                'yang mengalami kerusakan.',
          ),

          _panduanItem(
            title: 'Sebutkan lokasi secara spesifik',
            description:
                'Cantumkan gedung, lantai, atau nomor '
                'ruangan agar mudah ditemukan.',
          ),

          _panduanItem(
            title: 'Jelaskan kondisi kerusakan',
            description:
                'Berikan informasi yang sesuai dengan '
                'kondisi fasilitas sebenarnya.',
          ),

          const Divider(
            color: _border,
            height: 1,
          ),

          const SizedBox(height: 17),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),

            decoration: BoxDecoration(
              color: const Color(0xFFFFF7E5),
              borderRadius: BorderRadius.circular(12),
            ),

            child: const Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Icon(
                  Icons.schedule_rounded,
                  color: Color(0xFFB77908),
                  size: 21,
                ),

                SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Laporan yang dikirim akan berstatus '
                    'Menunggu hingga diperiksa oleh admin. '
                    'Pantau perkembangannya melalui '
                    'menu Riwayat Laporan.',
                    style: TextStyle(
                      color: Color(0xFF916B17),
                      fontSize: 12,
                      height: 1.6,
                    ),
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
  // PANEL INFORMASI
  // ============================================================

  Widget _panelInformasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _informasiPelapor(),

        const SizedBox(height: 20),

        _panduanPelaporan(),
      ],
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _footer() {
    return const Padding(
      padding: EdgeInsets.symmetric(
        vertical: 15,
      ),

      child: Column(
        children: [
          Text(
            'SILAPOR',
            style: TextStyle(
              color: _primary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),

          SizedBox(height: 6),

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
    );
  }

  // ============================================================
  // BUILD HALAMAN
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,

      child: Scaffold(
        backgroundColor: _background,

        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: _primary,
          surfaceTintColor: Colors.transparent,
          elevation: 0,

          automaticallyImplyLeading: false,

          leading: IconButton(
            tooltip: 'Kembali',

            onPressed: _loading
                ? null
                : () {
                    Navigator.of(context).maybePop();
                  },

            icon: const Icon(
              Icons.arrow_back_rounded,
            ),
          ),

          title: const Text(
            'Buat Laporan',
            style: TextStyle(
              color: _primary,
              fontWeight: FontWeight.w800,
            ),
          ),

          actions: const [
            Padding(
              padding: EdgeInsets.only(
                right: 20,
              ),

              child: Icon(
                Icons.apartment_rounded,
                color: _primary,
                size: 25,
              ),
            ),
          ],
        ),

        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final desktop =
                  constraints.maxWidth >= 1000;

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior
                        .onDrag,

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
                        // Header utama
                        _header(),

                        const SizedBox(height: 26),

                        // Layout responsif
                        LayoutBuilder(
                          builder: (
                            context,
                            contentConstraints,
                          ) {
                            final twoColumns =
                                contentConstraints.maxWidth
                                    >= 850;

                            if (twoColumns) {
                              return Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: _formLaporan(),
                                  ),

                                  const SizedBox(width: 24),

                                  Expanded(
                                    flex: 2,
                                    child: _panelInformasi(),
                                  ),
                                ],
                              );
                            }

                            // Layout mobile
                            return Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,

                              children: [
                                _formLaporan(),

                                const SizedBox(height: 20),

                                _panelInformasi(),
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
              );
            },
          ),
        ),
      ),
    );
  }
}
