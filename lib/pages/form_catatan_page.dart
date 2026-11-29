import 'package:flutter/material.dart';
import '../models/catatan.dart';
import '../services/api_service.dart';

class FormCatatanPage extends StatefulWidget {
  // null = mode Tambah, berisi data = mode Edit (dipakai di Soal 7)
  final Catatan? catatan;
  const FormCatatanPage({super.key, this.catatan});

  @override
  State<FormCatatanPage> createState() => _FormCatatanPageState();
}

class _FormCatatanPageState extends State<FormCatatanPage> {
  final ApiService _api = ApiService();
  final TextEditingController _judulCtrl = TextEditingController();
  final TextEditingController _isiCtrl = TextEditingController();

  DateTime? _tanggal;
  String? _kategori;
  bool _loading = false;
  bool _sudahSubmit = false;

  bool get _isEdit => widget.catatan != null;

  @override
  void initState() {
    super.initState();
    // Mode edit: isi form dengan data sebelumnya
    if (_isEdit) {
      final c = widget.catatan!;
      _judulCtrl.text = c.judul;
      _isiCtrl.text = c.isi;
      _tanggal = c.tanggal;
      _kategori = c.kategori;
    }
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _isiCtrl.dispose();
    super.dispose();
  }

  // DatePicker
  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih Tanggal Catatan',
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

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

  Future<void> _simpan() async {
    setState(() => _sudahSubmit = true);

    final judul = _judulCtrl.text.trim();
    final isi = _isiCtrl.text.trim();

    // Validasi: seluruh input wajib diisi
    if (judul.isEmpty || isi.isEmpty || _tanggal == null || _kategori == null) {
      _tampilSnackBar('Semua input wajib diisi', Colors.red);
      return;
    }

    setState(() => _loading = true);

    final data = Catatan(
      judul: judul,
      isi: isi,
      tanggal: _tanggal!,
      kategori: _kategori!,
    );

    try {
      if (_isEdit) {
        await _api.updateCatatan(widget.catatan!.id!, data); // HTTP PUT
      } else {
        await _api.tambahCatatan(data); // HTTP POST
      }

      if (!mounted) return;
      _tampilSnackBar(
        _isEdit ? 'Catatan berhasil diperbarui' : 'Catatan berhasil disimpan',
        Colors.green,
      );
      Navigator.pop(context, true); // kirim "true" agar daftar di-refresh
    } catch (e) {
      if (!mounted) return;
      _tampilSnackBar('Gagal: $e', Colors.red);
      setState(() => _loading = false);
    }
  }

  String? _errorJika(bool kosong, String pesan) =>
      _sudahSubmit && kosong ? pesan : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Catatan' : 'Tambah Catatan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // TextField - Judul
          TextField(
            controller: _judulCtrl,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Judul',
              prefixIcon: const Icon(Icons.title),
              errorText: _errorJika(
                  _judulCtrl.text.trim().isEmpty, 'Judul wajib diisi'),
            ),
          ),
          const SizedBox(height: 16),

          // TextField Multiline - Isi
          TextField(
            controller: _isiCtrl,
            keyboardType: TextInputType.multiline,
            minLines: 4,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Isi Catatan',
              alignLabelWithHint: true,
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 64),
                child: Icon(Icons.notes),
              ),
              errorText: _errorJika(
                  _isiCtrl.text.trim().isEmpty, 'Isi catatan wajib diisi'),
            ),
          ),
          const SizedBox(height: 16),

          // DatePicker - Tanggal
          InkWell(
            onTap: _pilihTanggal,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              isEmpty: _tanggal == null,
              decoration: InputDecoration(
                labelText: 'Tanggal',
                prefixIcon: const Icon(Icons.calendar_today),
                suffixIcon: const Icon(Icons.arrow_drop_down),
                errorText: _errorJika(_tanggal == null, 'Tanggal wajib dipilih'),
              ),
              child: Text(_tanggal == null ? '' : formatTanggal(_tanggal!)),
            ),
          ),
          const SizedBox(height: 16),

          // DropdownButton - Kategori
          InputDecorator(
            isEmpty: _kategori == null,
            decoration: InputDecoration(
              labelText: 'Kategori',
              prefixIcon: const Icon(Icons.category),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              errorText:
                  _errorJika(_kategori == null, 'Kategori wajib dipilih'),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _kategori,
                isExpanded: true,
                items: daftarKategori
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (value) => setState(() => _kategori = value),
              ),
            ),
          ),
          const SizedBox(height: 28),

          // ElevatedButton - Simpan
          ElevatedButton.icon(
            onPressed: _loading ? null : _simpan,
            icon: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(_loading ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}