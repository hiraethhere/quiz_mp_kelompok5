import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../helpers/firebase_helper.dart';
import '../models/student.dart';
import 'dashboard_screen.dart';

class AddEditScreen extends StatefulWidget {
  final Student? student;

  const AddEditScreen({super.key, this.student});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _hobbyController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String _photoBase64 = '';
  bool _isSaving = false;

  bool get _isEditMode => widget.student != null;

  @override
  void initState() {
    super.initState();

    final student = widget.student;
    if (student != null) {
      _photoBase64 = student.photoBase64;
      _nameController.text = student.name;
      _nimController.text = student.nim;
      _birthDateController.text = student.birthDate;
      _hobbyController.text = student.hobby;
      _phoneController.text = student.phone;
      _addressController.text = student.address;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _birthDateController.dispose();
    _hobbyController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result == null || result.files.single.bytes == null) return;

    final bytes = result.files.single.bytes!;
    final sizeInKb = bytes.length / 1024;

    if (sizeInKb > 300) {
      _showMessage('Ukuran foto terlalu besar. Pilih foto di bawah 300 KB agar aman disimpan di Firestore.');
      return;
    }

    setState(() {
      _photoBase64 = base64Encode(bytes);
    });
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1980),
      lastDate: now,
      initialDate: DateTime(now.year - 18, now.month, now.day),
    );

    if (picked == null) return;

    _birthDateController.text = DateFormat('dd-MM-yyyy').format(picked);
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final student = Student(
      id: widget.student?.id ?? '',
      photoBase64: _photoBase64,
      name: _nameController.text.trim(),
      nim: _nimController.text.trim(),
      birthDate: _birthDateController.text.trim(),
      hobby: _hobbyController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
    );

    try {
      if (_isEditMode) {
        await FirebaseHelper.updateStudent(student);
        _showMessage('Data mahasiswa berhasil diperbarui.');
      } else {
        await FirebaseHelper.addStudent(student);
        _showMessage('Data mahasiswa berhasil ditambahkan.');
      }

      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Firebase Authentication error.');
    } catch (e) {
      _showMessage('Gagal menyimpan data: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Data?'),
          content: Text(
            'Data ${widget.student?.name ?? 'mahasiswa'} akan dihapus permanen dari Firestore. Lanjutkan?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || widget.student == null) return;

    try {
      await FirebaseHelper.deleteStudent(widget.student!.id);
      _showMessage('Data berhasil dihapus.');

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _showMessage('Gagal menghapus data: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Data Mahasiswa' : 'Tambah Data Mahasiswa'),
        actions: [
          if (_isEditMode)
            IconButton(
              tooltip: 'Hapus Data',
              onPressed: _deleteData,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              StudentAvatar(photoBase64: _photoBase64, radius: 52),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _pickImage,
                                icon: const Icon(Icons.image_outlined),
                                label: Text(_photoBase64.isEmpty ? 'Upload Foto' : 'Ganti Foto'),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Gunakan foto kecil agar aman untuk Web/Windows.',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        _InputField(
                          controller: _nameController,
                          label: 'Nama Mahasiswa',
                          icon: Icons.person_outline_rounded,
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) return 'Nama wajib diisi.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _InputField(
                          controller: _nimController,
                          label: 'NIM',
                          icon: Icons.badge_outlined,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final text = (value ?? '').trim();
                            if (text.isEmpty) return 'NIM wajib diisi.';
                            if (!RegExp(r'^[0-9]+$').hasMatch(text)) return 'NIM hanya boleh angka.';
                            if (text.length < 6) return 'NIM minimal 6 angka.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _birthDateController,
                          readOnly: true,
                          onTap: _selectDate,
                          decoration: const InputDecoration(
                            labelText: 'Tanggal Lahir',
                            prefixIcon: Icon(Icons.cake_outlined),
                            suffixIcon: Icon(Icons.calendar_month_rounded),
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) return 'Tanggal lahir wajib diisi.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _InputField(
                          controller: _hobbyController,
                          label: 'Hobi',
                          icon: Icons.favorite_border_rounded,
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) return 'Hobi wajib diisi.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _InputField(
                          controller: _phoneController,
                          label: 'Nomor HP',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            final text = (value ?? '').trim();
                            if (text.isEmpty) return 'Nomor HP wajib diisi.';
                            if (!RegExp(r'^[0-9+]+$').hasMatch(text)) return 'Nomor HP hanya boleh angka atau tanda +.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _addressController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Alamat',
                            prefixIcon: Icon(Icons.location_on_outlined),
                            alignLabelWithHint: true,
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) return 'Alamat wajib diisi.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton.icon(
                            onPressed: _isSaving ? null : _saveData,
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Data'),
                          ),
                        ),
                        if (_isEditMode) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: _deleteData,
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Hapus Data'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _InputField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
    );
  }
}
