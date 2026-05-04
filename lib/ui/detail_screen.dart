import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/student.dart';
import 'add_edit_screen.dart';
import 'dashboard_screen.dart';

class DetailScreen extends StatelessWidget {
  final Student selectedStudent;

  const DetailScreen({super.key, required this.selectedStudent});

  @override
  Widget build(BuildContext context) {
    final student = selectedStudent;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Mahasiswa',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Data',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditScreen(student: student),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          _DetailCard(student: student),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final Student student;

  const _DetailCard({required this.student});

  @override
  Widget build(BuildContext context) {
    final createdAt = student.createdAt == null
        ? '-'
        : DateFormat('dd MMMM yyyy, HH:mm').format(student.createdAt!);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF9333EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withOpacity(0.22),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          StudentAvatar(photoBase64: student.photoBase64, radius: 58),
          const SizedBox(height: 14),
          Text(
            student.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'NIM ${student.nim}',
            style: TextStyle(color: Colors.white.withOpacity(0.82)),
          ),
          const SizedBox(height: 18),
          _DetailRow(
            icon: Icons.cake_outlined,
            label: 'Tanggal Lahir',
            value: student.birthDate,
          ),
          _DetailRow(
            icon: Icons.favorite_border_rounded,
            label: 'Hobi',
            value: student.hobby,
          ),
          _DetailRow(
            icon: Icons.phone_outlined,
            label: 'Nomor HP',
            value: student.phone,
          ),
          _DetailRow(
            icon: Icons.location_on_outlined,
            label: 'Alamat',
            value: student.address,
          ),
          _DetailRow(
            icon: Icons.access_time_rounded,
            label: 'Dibuat',
            value: createdAt,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.72),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}