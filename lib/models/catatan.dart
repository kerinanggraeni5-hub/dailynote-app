import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Catatan {
  final int? id;
  final String judul;
  final String isi;
  final DateTime tanggal;
  final String kategori;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Catatan({
    this.id,
    required this.judul,
    required this.isi,
    required this.tanggal,
    required this.kategori,
    this.createdAt,
    this.updatedAt,
  });

  // JSON dari API -> object Catatan
  factory Catatan.fromJson(Map<String, dynamic> json) {
    return Catatan(
      id: json['id'],
      judul: json['judul'],
      isi: json['isi'],
      tanggal: DateTime.parse(json['tanggal']),
      kategori: json['kategori'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at']).toLocal()
          : null,
    );
  }

  // Object Catatan -> JSON untuk dikirim ke API (POST/PUT)
  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'isi': isi,
      'tanggal': DateFormat('yyyy-MM-dd').format(tanggal),
      'kategori': kategori,
    };
  }
}

// Daftar kategori dan warnanya
const List<String> daftarKategori = ['Kuliah', 'Tugas', 'Pribadi', 'Lainnya'];

Color warnaKategori(String kategori) {
  switch (kategori) {
    case 'Kuliah':
      return Colors.blue;
    case 'Tugas':
      return Colors.orange;
    case 'Pribadi':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

String formatTanggal(DateTime tanggal) =>
    DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(tanggal);