import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class StudentRepository {
  final CollectionReference _studentsCollection =
      FirebaseFirestore.instance.collection('students');
  final CollectionReference _enrollmentsCollection =
      FirebaseFirestore.instance.collection('enrollments');

  // 1. Add Student
  Future<void> addStudent(StudentModel student) async {
    // Check if ID exists or let Firestore generate? 
    // Requirement says studentId is Document ID.
    // If user provides custom ID (e.g. MSSV as ID), use .set()
    await _studentsCollection.doc(student.studentId).set(student.toJson());
  }

  // 2. Get Student by ID
  Future<StudentModel?> getStudent(String studentId) async {
    DocumentSnapshot doc = await _studentsCollection.doc(studentId).get();
    if (doc.exists) {
      return StudentModel.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // 3. Get All Students
  Future<List<StudentModel>> getAllStudents() async {
    QuerySnapshot snapshot = await _studentsCollection.get();
    return snapshot.docs
        .map((doc) => StudentModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  // 4. Update Student
  Future<void> updateStudent(StudentModel student) async {
    await _studentsCollection.doc(student.studentId).update(student.toJson());
  }

  // 5. Delete Student (Check active enrollments)
  Future<String?> deleteStudent(String studentId) async {
    // Check for active enrollments
    QuerySnapshot activeEnrollments = await _enrollmentsCollection
        .where('studentId', isEqualTo: studentId)
        .where('status', isEqualTo: 'active')
        .get();

    if (activeEnrollments.docs.isNotEmpty) {
      return "Cannot delete student with active enrollments.";
    }

    await _studentsCollection.doc(studentId).delete();
    return null; // Success
  }
}
