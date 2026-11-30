import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';
import '../../widgets/app_components.dart';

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
  State<ReportingScreen> createState() => _ReportingScreenState();
}

class _ReportingScreenState extends State<ReportingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();

  String? _kategori;
  bool _loading = false;

  final List<String> _kategoriFasilitas = [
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

  Future<void> _kirimLaporan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_kategori == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih kategori fasilitas.'),
        ),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;

debugPrint('UID dari widget: ${widget.uid}');
debugPrint('UID pengguna login: ${currentUser?.uid}');
debugPrint('Status login: ${currentUser != null}');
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil dikirim.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop();
    } catch (e, stackTrace) {
  debugPrint('GAGAL MENGIRIM LAPORAN: $e');
  debugPrint('STACK TRACE: $stackTrace');

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Gagal mengirim laporan: $e'),
      backgroundColor: Colors.red,
      duration: const Duration(seconds: 10),
    ),
  );
}
    finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Laporan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: AppPanel(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BrandMark(),
                const SizedBox(height: 24),

                const Text(
                  'Laporkan Kerusakan Fasilitas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                const Text(
                  'Isi informasi fasilitas yang mengalami '
                  'kerusakan atau membutuhkan perbaikan.',
                ),
                const SizedBox(height: 24),

                const Text('Nama atau Judul Fasilitas'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _judulController,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Lampu ruang kelas',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul fasilitas wajib diisi.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                const Text('Kategori Fasilitas'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _kategori,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text('Pilih kategori'),
                  items: _kategoriFasilitas.map((kategori) {
                    return DropdownMenuItem(
                      value: kategori,
                      child: Text(kategori),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _kategori = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Kategori wajib dipilih.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                const Text('Lokasi Fasilitas'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _lokasiController,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Gedung A, Lantai 2',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Lokasi fasilitas wajib diisi.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                const Text('Deskripsi Kerusakan'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _deskripsiController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Jelaskan kondisi fasilitas...',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Deskripsi kerusakan wajib diisi.';
                    }
                    if (value.trim().length < 10) {
                      return 'Deskripsi minimal 10 karakter.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                AppButton(
                  label: 'Kirim Laporan',
                  loading: _loading,
                  onPressed: _kirimLaporan,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
