import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../helpers/firebase_helper.dart';
import '../models/student.dart';
import '../utils/theme_controller.dart';
import 'about_screen.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchController = TextEditingController();

  late final Stream<List<Student>> _studentsStream;

  String _keyword = '';
  String _selectedHobby = 'Semua';
  bool _sortByName = false;

  @override
  void initState() {
    super.initState();
    _studentsStream = FirebaseHelper.getStudentsStream();
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseHelper.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  void _applySearch() {
    FocusScope.of(context).unfocus();

    setState(() {
      _keyword = _searchController.text.trim();
    });
  }

  void _clearSearch() {
    FocusScope.of(context).unfocus();

    _searchController.clear();

    setState(() {
      _keyword = '';
    });
  }

  List<Student> _filterAndSortStudents({
    required List<Student> source,
    required String selectedHobby,
  }) {
    var students = [...source];

    if (_keyword.isNotEmpty) {
      final key = _keyword.toLowerCase();

      students = students.where((student) {
        final name = student.name.toLowerCase();
        final nim = student.nim.toLowerCase();

        return name.contains(key) || nim.contains(key);
      }).toList();
    }

    if (selectedHobby != 'Semua') {
      students = students.where((student) {
        return student.hobby == selectedHobby;
      }).toList();
    }

    if (_sortByName) {
      students.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    } else {
      students.sort((a, b) {
        final dateA = a.createdAt ?? DateTime(1900);
        final dateB = b.createdAt ?? DateTime(1900);
        return dateB.compareTo(dateA);
      });
    }

    return students;
  }

  String _shownLabel({
    required int totalData,
    required int shownData,
    required String selectedHobby,
  }) {
    final isFiltered =
        _keyword.isNotEmpty || selectedHobby != 'Semua' || _sortByName;

    if (!isFiltered) {
      return '$totalData data';
    }

    return '$shownData dari $totalData data';
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseHelper.currentUser?.email ?? 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard Mahasiswa',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Tentang Aplikasi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
            icon: const Icon(Icons.info_outline_rounded),
          ),

          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.themeMode,
            builder: (context, themeMode, child) {
              final isDark = themeMode == ThemeMode.dark;

              return IconButton(
                tooltip: isDark ? 'Matikan Dark Mode' : 'Aktifkan Dark Mode',
                onPressed: () {
                  ThemeController.changeTheme(!isDark);
                },
                icon: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                ),
              );
            },
          ),

          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded),
          ),

          const SizedBox(width: 6),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Data'),
      ),

      body: StreamBuilder<List<Student>>(
        stream: _studentsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Terjadi error: ${snapshot.error}'),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final rawStudents = snapshot.data ?? [];

          final hobbyList = rawStudents
              .map((student) => student.hobby)
              .where((hobby) => hobby.isNotEmpty)
              .toSet()
              .toList()
            ..sort();

          final hobbies = ['Semua', ...hobbyList];

          final selectedHobbyValue =
          hobbies.contains(_selectedHobby) ? _selectedHobby : 'Semua';

          final students = _filterAndSortStudents(
            source: rawStudents,
            selectedHobby: selectedHobbyValue,
          );

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: _HeaderCard(
                    email: email,
                    totalData: rawStudents.length,
                    shownLabel: _shownLabel(
                      totalData: rawStudents.length,
                      shownData: students.length,
                      selectedHobby: selectedHobbyValue,
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: _HomeControlCard(
                    searchController: _searchController,
                    hobbies: hobbies,
                    selectedHobby: selectedHobbyValue,
                    sortByName: _sortByName,
                    activeKeyword: _keyword,
                    onSearchSubmitted: _applySearch,
                    onSearchCleared: _clearSearch,
                    onHobbyChanged: (value) {
                      setState(() {
                        _selectedHobby = value ?? 'Semua';
                      });
                    },
                    onSortChanged: (value) {
                      setState(() {
                        _sortByName = value;
                      });
                    },
                  ),
                ),
              ),

              if (students.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    isFiltered: rawStudents.isNotEmpty,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final student = students[index];

                        final isNewest = !_sortByName &&
                            _keyword.isEmpty &&
                            selectedHobbyValue == 'Semua' &&
                            index == 0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _StudentCard(
                            student: student,
                            isNewest: isNewest,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(
                                    selectedStudent: student,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      childCount: students.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String email;
  final int totalData;
  final String shownLabel;

  const _HeaderCard({
    required this.email,
    required this.totalData,
    required this.shownLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2563EB),
            Color(0xFF7C3AED),
            Color(0xFF9333EA),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.24),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'CRUD Data Mahasiswa',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            'Login sebagai',
            style: TextStyle(
              color: Colors.white.withOpacity(0.76),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              _MiniStat(
                icon: Icons.people_alt_rounded,
                label: 'Total Mahasiswa',
                value: '$totalData',
              ),
              const SizedBox(width: 12),
              _MiniStat(
                icon: Icons.manage_search_rounded,
                label: 'Ditampilkan',
                value: shownLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeControlCard extends StatelessWidget {
  final TextEditingController searchController;
  final List<String> hobbies;
  final String selectedHobby;
  final bool sortByName;
  final String activeKeyword;
  final VoidCallback onSearchSubmitted;
  final VoidCallback onSearchCleared;
  final ValueChanged<String?> onHobbyChanged;
  final ValueChanged<bool> onSortChanged;

  const _HomeControlCard({
    required this.searchController,
    required this.hobbies,
    required this.selectedHobby,
    required this.sortByName,
    required this.activeKeyword,
    required this.onSearchSubmitted,
    required this.onSearchCleared,
    required this.onHobbyChanged,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withOpacity(0.18),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 720;

            final searchField = TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => onSearchSubmitted(),
              decoration: InputDecoration(
                labelText: 'Cari berdasarkan nama atau NIM',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: SizedBox(
                  width: 96,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Cari',
                        onPressed: onSearchSubmitted,
                        icon: const Icon(Icons.search_rounded),
                      ),
                      IconButton(
                        tooltip: 'Bersihkan',
                        onPressed: onSearchCleared,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            );

            final hobbyFilter = DropdownButtonFormField<String>(
              value: selectedHobby,
              decoration: const InputDecoration(
                labelText: 'Filter Hobi',
                prefixIcon: Icon(Icons.filter_alt_outlined),
              ),
              borderRadius: BorderRadius.circular(18),
              items: hobbies.map((hobby) {
                return DropdownMenuItem(
                  value: hobby,
                  child: Text(hobby),
                );
              }).toList(),
              onChanged: onHobbyChanged,
            );

            final sortSwitch = Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withOpacity(0.18),
                ),
                color: colorScheme.surface,
              ),
              child: SwitchListTile.adaptive(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                title: const Text(
                  'Urut Nama',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  sortByName ? 'Nama A-Z aktif' : 'Data terbaru aktif',
                ),
                secondary: Icon(
                  sortByName
                      ? Icons.sort_by_alpha_rounded
                      : Icons.access_time_rounded,
                ),
                value: sortByName,
                onChanged: onSortChanged,
              ),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.manage_search_rounded,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Pencarian & Filter Data',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Ketik nama atau NIM, lalu tekan Enter atau tombol cari.',
                  style: TextStyle(
                    color: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.color
                        ?.withOpacity(0.68),
                  ),
                ),

                if (activeKeyword.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Kata kunci aktif: $activeKeyword',
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                if (isWide)
                  Row(
                    children: [
                      Expanded(flex: 2, child: searchField),
                      const SizedBox(width: 12),
                      Expanded(child: hobbyFilter),
                      const SizedBox(width: 12),
                      SizedBox(width: 250, child: sortSwitch),
                    ],
                  )
                else
                  Column(
                    children: [
                      searchField,
                      const SizedBox(height: 12),
                      hobbyFilter,
                      const SizedBox(height: 12),
                      sortSwitch,
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 82),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.24)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 25),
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
                  const SizedBox(height: 4),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  final Student student;
  final bool isNewest;
  final VoidCallback onTap;

  const _StudentCard({
    required this.student,
    required this.isNewest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateText = student.createdAt == null
        ? 'Baru ditambahkan'
        : DateFormat('dd MMM yyyy, HH:mm').format(student.createdAt!);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withOpacity(0.16),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              StudentAvatar(photoBase64: student.photoBase64, radius: 35),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            student.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),

                        if (isNewest)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              'Terbaru',
                              style: TextStyle(
                                color: Color(0xFF166534),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _InfoChip(
                          icon: Icons.badge_rounded,
                          text: student.nim,
                        ),
                        _InfoChip(
                          icon: Icons.favorite_rounded,
                          text: student.hobby,
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 15,
                          color: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.color
                              ?.withOpacity(0.58),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            dateText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withOpacity(0.62),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.10),
                ),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: colorScheme.primary.withOpacity(0.08),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            text.isEmpty ? '-' : text,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isFiltered;

  const _EmptyState({
    required this.isFiltered,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isFiltered
                  ? Icons.search_off_rounded
                  : Icons.folder_open_rounded,
              size: 90,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.35),
            ),
            const SizedBox(height: 14),
            Text(
              isFiltered
                  ? 'Data tidak ditemukan'
                  : 'Belum ada data mahasiswa',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFiltered
                  ? 'Coba ubah kata kunci pencarian atau filter hobi.'
                  : 'Tekan tombol Tambah Data untuk membuat entri pertama.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StudentAvatar extends StatelessWidget {
  final String photoBase64;
  final double radius;

  const StudentAvatar({
    super.key,
    required this.photoBase64,
    this.radius = 34,
  });

  @override
  Widget build(BuildContext context) {
    if (photoBase64.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.13),
        child: Icon(
          Icons.person_rounded,
          size: radius,
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }

    try {
      return CircleAvatar(
        radius: radius,
        backgroundImage: MemoryImage(base64Decode(photoBase64)),
      );
    } catch (_) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.error.withOpacity(0.12),
        child: Icon(
          Icons.broken_image_rounded,
          size: radius,
          color: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}