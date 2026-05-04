import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../helpers/firebase_helper.dart';
import '../models/student.dart';
import 'add_edit_screen.dart';
import 'dashboard_screen.dart';

class DetailScreen extends StatefulWidget {
  final Student selectedStudent;

  const DetailScreen({super.key, required this.selectedStudent});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _searchController = TextEditingController();
  String _keyword = '';
  String _selectedHobby = 'Semua';
  bool _sortByName = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Student> _filterStudents(List<Student> students) {
    var result = [...students];

    if (_keyword.isNotEmpty) {
      result = result.where((student) {
        final name = student.name.toLowerCase();
        final nim = student.nim.toLowerCase();
        final key = _keyword.toLowerCase();
        return name.contains(key) || nim.contains(key);
      }).toList();
    }

    if (_selectedHobby != 'Semua') {
      result = result.where((student) => student.hobby == _selectedHobby).toList();
    }

    if (_sortByName) {
      result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.selectedStudent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Mahasiswa'),
        actions: [
          IconButton(
            tooltip: 'Edit Data',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddEditScreen(student: student)),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: StreamBuilder<List<Student>>(
        stream: FirebaseHelper.getStudentsStream(),
        builder: (context, snapshot) {
          final students = snapshot.data ?? [];
          final hobbyList = students
              .map((e) => e.hobby)
              .where((e) => e.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
          final hobbies = ['Semua', ...hobbyList];
          final filteredStudents = _filterStudents(students);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _DetailCard(student: student),
              const SizedBox(height: 18),
              Text(
                'Pencarian & Filter Data',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _keyword = value.trim()),
                decoration: const InputDecoration(
                  labelText: 'Cari berdasarkan nama atau NIM',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: hobbies.contains(_selectedHobby) ? _selectedHobby : 'Semua',
                      decoration: const InputDecoration(
                        labelText: 'Filter Hobi',
                        prefixIcon: Icon(Icons.filter_alt_outlined),
                      ),
                      items: hobbies.map((hobby) {
                        return DropdownMenuItem(
                          value: hobby,
                          child: Text(hobby),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedHobby = value ?? 'Semua');
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      title: const Text('Urut Nama'),
                      value: _sortByName,
                      onChanged: (value) => setState(() => _sortByName = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (filteredStudents.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Data tidak ditemukan.'),
                  ),
                )
              else
                ...filteredStudents.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: StudentAvatar(photoBase64: item.photoBase64, radius: 26),
                        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('NIM: ${item.nim} • Hobi: ${item.hobby}'),
                        trailing: const Icon(Icons.open_in_new_rounded),
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => DetailScreen(selectedStudent: item)),
                          );
                        },
                      ),
                    ),
                  );
                }),
            ],
          );
        },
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
          _DetailRow(icon: Icons.cake_outlined, label: 'Tanggal Lahir', value: student.birthDate),
          _DetailRow(icon: Icons.favorite_border_rounded, label: 'Hobi', value: student.hobby),
          _DetailRow(icon: Icons.phone_outlined, label: 'Nomor HP', value: student.phone),
          _DetailRow(icon: Icons.location_on_outlined, label: 'Alamat', value: student.address),
          _DetailRow(icon: Icons.access_time_rounded, label: 'Dibuat', value: createdAt),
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
                Text(label, style: TextStyle(color: Colors.white.withOpacity(0.72), fontSize: 12)),
                const SizedBox(height: 3),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
