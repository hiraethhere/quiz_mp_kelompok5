import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/student.dart';

class FirebaseHelper {
  FirebaseHelper._();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _studentsCollection {
    return _firestore.collection('students');
  }

  static User? get currentUser => _auth.currentUser;

  static Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  static Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  static Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static Stream<List<Student>> getStudentsStream() {
    return _studentsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Student.fromFirestore(doc)).toList();
    });
  }

  static Future<void> addStudent(Student student) async {
    final data = student.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    data['createdBy'] = currentUser?.email ?? 'unknown';

    await _studentsCollection.add(data);
  }

  static Future<void> updateStudent(Student student) async {
    final data = student.toMap();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _studentsCollection.doc(student.id).update(data);
  }

  static Future<void> deleteStudent(String id) async {
    await _studentsCollection.doc(id).delete();
  }
}
