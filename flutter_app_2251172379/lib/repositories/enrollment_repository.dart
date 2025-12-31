import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/enrollment_model.dart';
import '../models/course_model.dart';
import '../models/student_model.dart';

class EnrollmentRepository {
  final CollectionReference _enrollmentsCollection =
      FirebaseFirestore.instance.collection('enrollments');
  final CollectionReference _coursesCollection =
      FirebaseFirestore.instance.collection('courses');
  final CollectionReference _studentsCollection =
      FirebaseFirestore.instance.collection('students');

  // 1. Enroll Course
  Future<void> enrollCourse(String studentId, String courseId) async {
    // Check if student exists (optional)
    
    // Refined check: get all enrollments for this student/course and check status locally
    // to avoid complex composite indexes on != 'dropped'
    QuerySnapshot check = await _enrollmentsCollection
        .where('studentId', isEqualTo: studentId)
        .where('courseId', isEqualTo: courseId)
        .get();
    
    for (var doc in check.docs) {
      var data = doc.data() as Map<String, dynamic>;
      if (data['status'] != 'dropped') {
        throw Exception('Student already enrolled in this course.');
      }
    }

    String enrollmentId = _enrollmentsCollection.doc().id;
    EnrollmentModel enrollment = EnrollmentModel(
      enrollmentId: enrollmentId,
      studentId: studentId,
      courseId: courseId,
      enrollmentDate: DateTime.now(),
      progress: 0,
      completedLessons: [],
      status: 'active',
      certificateIssued: false,
    );

    await _enrollmentsCollection.doc(enrollmentId).set(enrollment.toJson());

    // Update studentCount in Course
    await _coursesCollection.doc(courseId).update({
      'studentCount': FieldValue.increment(1),
    });
  }

  // 2. Update Progress
  Future<void> updateProgress(String enrollmentId, String lessonId, int totalLessons) async {
    DocumentSnapshot doc = await _enrollmentsCollection.doc(enrollmentId).get();
    if (!doc.exists) return;

    EnrollmentModel enrollment = EnrollmentModel.fromJson(doc.data() as Map<String, dynamic>);
    
    if (!enrollment.completedLessons.contains(lessonId)) {
      enrollment.completedLessons.add(lessonId);
      
      int completedCount = enrollment.completedLessons.length;
      int progress = ((completedCount / totalLessons) * 100).toInt();
      if (progress > 100) progress = 100;

      bool isComplete = progress == 100;
      
      await _enrollmentsCollection.doc(enrollmentId).update({
        'completedLessons': enrollment.completedLessons,
        'progress': progress,
        'status': isComplete ? 'completed' : enrollment.status,
        'certificateIssued': isComplete,
        'lastAccessedAt': Timestamp.now(),
      });
    }
  }

  // 3. Get Enrollments by Student (include Course info)
  Future<List<EnrollmentModel>> getEnrollmentsByStudent(String studentId) async {
    QuerySnapshot snapshot = await _enrollmentsCollection
        .where('studentId', isEqualTo: studentId)
        .get();

    List<EnrollmentModel> enrollments = [];
    for (var doc in snapshot.docs) {
      EnrollmentModel enrollment = EnrollmentModel.fromJson(doc.data() as Map<String, dynamic>);
      
      // Fetch Course info
      DocumentSnapshot courseDoc = await _coursesCollection.doc(enrollment.courseId).get();
      if (courseDoc.exists) {
        enrollment.course = CourseModel.fromJson(courseDoc.data() as Map<String, dynamic>);
      }
      
      enrollments.add(enrollment);
    }
    return enrollments;
  }

  // 3.1 Get Enrollments Stream (Real-time)
  // Note: Joining data (Course info) in Stream is complex in Firestore.
  // We will stream enrollments, and for each enrollment in the list, we might need to fetch course info async within the UI or use a combined stream (rxdart).
  // For simplicity in this exam context, we can just stream enrollments and use a FutureBuilder for course info in the UI item, 
  // OR fetch course info for all items every time the stream emits.
  Stream<List<EnrollmentModel>> getEnrollmentsByStudentStream(String studentId) {
    return _enrollmentsCollection
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .asyncMap((snapshot) async {
          List<EnrollmentModel> enrollments = [];
          for (var doc in snapshot.docs) {
            EnrollmentModel enrollment = EnrollmentModel.fromJson(doc.data() as Map<String, dynamic>);
            
             // Fetch Course info
            DocumentSnapshot courseDoc = await _coursesCollection.doc(enrollment.courseId).get();
            if (courseDoc.exists) {
              enrollment.course = CourseModel.fromJson(courseDoc.data() as Map<String, dynamic>);
            }
            enrollments.add(enrollment);
          }
          return enrollments;
        });
  }
  
  // 4. Get Enrollments by Course (include Student info) - Optional but requested
  Future<List<EnrollmentModel>> getEnrollmentsByCourse(String courseId) async {
      QuerySnapshot snapshot = await _enrollmentsCollection
        .where('courseId', isEqualTo: courseId)
        .get();
        
      List<EnrollmentModel> enrollments = [];
      for(var doc in snapshot.docs) {
          EnrollmentModel enrollment = EnrollmentModel.fromJson(doc.data() as Map<String, dynamic>);
          
          DocumentSnapshot studentDoc = await _studentsCollection.doc(enrollment.studentId).get();
          if(studentDoc.exists) {
              // enrollment.student = StudentModel.fromJson(...) // If we added student field
          }
           enrollments.add(enrollment);
      }
      return enrollments;
  }

  // 5. Drop Enrollment
  Future<void> dropEnrollment(String enrollmentId) async {
    DocumentSnapshot doc = await _enrollmentsCollection.doc(enrollmentId).get();
    if (!doc.exists) return;
    
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    String courseId = data['courseId'];
    String currentStatus = data['status'];
    
    if (currentStatus != 'dropped') {
        await _enrollmentsCollection.doc(enrollmentId).update({
          'status': 'dropped',
        });

        // Decrease studentCount
        await _coursesCollection.doc(courseId).update({
          'studentCount': FieldValue.increment(-1),
        });
    }
  }
}
