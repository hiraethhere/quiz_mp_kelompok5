import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id;
  final String photoBase64;
  final String name;
  final String nim;
  final String birthDate;
  final String hobby;
  final String phone;
  final String address;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String createdBy;

  Student({
    this.id = '',
    required this.photoBase64,
    required this.name,
    required this.nim,
    required this.birthDate,
    required this.hobby,
    required this.phone,
    required this.address,
    this.createdAt,
    this.updatedAt,
    this.createdBy = '',
  });

  factory Student.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    return Student(
      id: doc.id,
      photoBase64: data['photoBase64'] ?? '',
      name: data['name'] ?? '',
      nim: data['nim'] ?? '',
      birthDate: data['birthDate'] ?? '',
      hobby: data['hobby'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      createdAt: _convertToDateTime(data['createdAt']),
      updatedAt: _convertToDateTime(data['updatedAt']),
      createdBy: data['createdBy'] ?? '',
    );
  }

  static DateTime? _convertToDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  Map<String, dynamic> toMap({bool isUpdate = false}) {
    final data = <String, dynamic>{
      'photoBase64': photoBase64,
      'name': name,
      'nim': nim,
      'birthDate': birthDate,
      'hobby': hobby,
      'phone': phone,
      'address': address,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!isUpdate) {
      data['createdAt'] = FieldValue.serverTimestamp();
      data['createdBy'] = createdBy;
    }

    return data;
  }
}