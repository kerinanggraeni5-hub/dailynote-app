import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/catatan.dart';
import '../services/api_service.dart';
import 'form_catatan_page.dart';

class DetailPage extends StatefulWidget {
  final int id;
  const DetailPage({super.key, required this.id});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final ApiService _api = ApiService();
  late Future<Catatan> _futureDetail;

  bool _adaPerubahan = false; // true jika data diedit -> daftar perlu refresh
  bool _menghapus = false;

  @override
  void initState() {
    super.initState();
    // Ambil detail berdasarkan ID melalui RESTful API
    _futureDetail = _api.getCatatanById(widget.id);
  }

  void _muatUlang() {
    setState(() {
      _futureDetail = _api.getCatatanById(widget.id);
    });
  }

  void _kembali() => Navigator.pop(context, _adaPerubahan);

  void _tampilSnackBar(String pesan, Color warna) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: warna,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ===== FITUR EDIT =====
  Future<void> _edit(Catatan c) async {
    // Buka form yang sudah terisi data sebelumnya
    final berhasil = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormCatatanPage(catatan: c)),
    );
    if (berhasil == true) {
      _adaPerubahan = true;
      _muatUlang(); // tampilkan data terbaru dari Supabase
    }
  }

  // ===== FITUR HAPUS =====
  Future<void> _konfirmasiHapus(Catatan c) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded,
            color: Colors.red, size: 40),
        title: const Text('Hapus Catatan'),
        content: Text('Yakin ingin menghapus catatan "${c.judul}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;

    setState(() => _menghapus = true);
    try {
      await _api.hapusCatatan(c.id!); // HTTP DELETE
      if (!mounted) return;
      _tampilSnackBar('Catatan berhasil dihapus', Colors.green);
      Navigator.pop(context, true); // kembali & refresh daftar
    } catch (e) {
      if (!mounted) return;
      setState(() => _menghapus = false);
      _tampilSnackBar('Gagal menghapus: $e', Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      // Tombol back HP juga mengirim status perubahan ke halaman daftar
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _kembali();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail Catatan'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _kembali,
          ),
        ),
        body: FutureBuilder<Catatan>(
          future: _futureDetail,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(snapshot.error.toString(),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _muatUlang,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final c = snapshot.data!;
            final warna = warnaKategori(c.kategori);
            final fmtWaktu = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  c.judul,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(
                      label: Text(c.kategori),
                      labelStyle: TextStyle(
                        color: warna,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: warna.withValues(alpha: 0.12),
                      side: BorderSide.none,
                    ),
                    Chip(
                      avatar: const Icon(Icons.calendar_today, size: 16),
                      label: Text(formatTanggal(c.tanggal)),
                      side: BorderSide.none,
                    ),
                  ],
                ),
                const Divider(height: 32),
                Text(
                  c.isi,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                const Divider(height: 32),
                if (c.createdAt != null)
                  Text(
                    'Dibuat: ${fmtWaktu.format(c.createdAt!)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                if (c.updatedAt != null)
                  Text(
                    'Diperbarui: ${fmtWaktu.format(c.updatedAt!)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                const SizedBox(height: 32),

                // Tombol Edit & Hapus
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _menghapus ? null : () => _edit(c),
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            _menghapus ? null : () => _konfirmasiHapus(c),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        icon: _menghapus
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2),
                              )
                            : const Icon(Icons.delete),
                        label: Text(_menghapus ? 'Menghapus...' : 'Hapus'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _kembali,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Kembali'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}