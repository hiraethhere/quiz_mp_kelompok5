import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student.dart';

class StudentHelper {
  static final CollectionReference<Map<String, dynamic>> _students =
      FirebaseFirestore.instance.collection('students');

  static Stream<List<Student>> streamStudents() {
    return _students
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Student.fromFirestore(doc)).toList());
  }

  static Future<void> addStudent(Student student) async {
    await _students.add(student.toMap());
  }

  static Future<void> updateStudent(Student student) async {
    await _students.doc(student.id).update(student.toMap(isUpdate: true));
  }

  static Future<void> deleteStudent(String id) async {
    await _students.doc(id).delete();
  }
}
