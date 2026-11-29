import 'package:flutter/material.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).appBarTheme.backgroundColor;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Center(
          child: CircleAvatar(
            radius: 50,
            backgroundColor: primary,
            child: const Text(
              'KA',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: const [
              ListTile(
                leading: Icon(Icons.person),
                title: Text('Nama'),
                subtitle: Text('Kerin Anggraeni'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.badge),
                title: Text('NIM'),
                subtitle: Text('707012400066'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.class_),
                title: Text('Kelas'),
                subtitle: Text('D4 SIKC 48-05'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.school),
                title: Text('Program Studi'),
                subtitle: Text('D4 Sistem Informasi Kota Cerdas'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}