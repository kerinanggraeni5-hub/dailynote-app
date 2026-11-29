import 'package:flutter/material.dart';
import '../models/catatan.dart';
import '../services/api_service.dart';
import 'detail_page.dart';
import 'form_catatan_page.dart';

class CatatanPage extends StatefulWidget {
  const CatatanPage({super.key});

  @override
  State<CatatanPage> createState() => _CatatanPageState();
}

class _CatatanPageState extends State<CatatanPage> {
  final ApiService _api = ApiService();
  late Future<List<Catatan>> _futureCatatan;

  @override
  void initState() {
    super.initState();
    _futureCatatan = _api.getCatatan();
  }

  // Memuat ulang data dari API
  Future<void> _refresh() async {
    setState(() {
      _futureCatatan = _api.getCatatan();
    });
    await _futureCatatan.catchError((_) => <Catatan>[]);
  }

  Future<void> _bukaDetail(Catatan catatan) async {
    final berubah = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailPage(id: catatan.id!)),
    );
    // Jika data diedit/dihapus di halaman detail, muat ulang daftar
    if (berubah == true) _refresh();
  }

  Future<void> _bukaFormTambah() async {
    final tersimpan = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FormCatatanPage()),
    );
    // Perbarui daftar setelah penyimpanan berhasil
    if (tersimpan == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaFormTambah,
        tooltip: 'Tambah Catatan',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Catatan>>(
        future: _futureCatatan,
        builder: (context, snapshot) {
          // 1. Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Error (misalnya internet mati)
          if (snapshot.hasError) {
            return _pesanTengah(
              icon: Icons.wifi_off_rounded,
              pesan: snapshot.error.toString(),
              tombol: true,
            );
          }

          // 3. Data kosong
          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return _pesanTengah(
              icon: Icons.note_add_outlined,
              pesan: 'Belum ada catatan.\nTekan tombol + untuk menambahkan.',
              tombol: true,
            );
          }

          // 4. Tampilkan daftar
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final c = data[index];
                return _kartuCatatan(c);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _kartuCatatan(Catatan c) {
    final warna = warnaKategori(c.kategori);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _bukaDetail(c),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      c.judul,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      c.kategori,
                      style: TextStyle(
                        color: warna,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Ringkasan isi (maksimal 2 baris)
              Text(
                c.isi,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    formatTanggal(c.tanggal),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pesanTengah({
    required IconData icon,
    required String pesan,
    bool tombol = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            Text(pesan, textAlign: TextAlign.center),
            if (tombol) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}