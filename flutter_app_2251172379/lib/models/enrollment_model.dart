import 'package:cloud_firestore/cloud_firestore.dart';
import 'course_model.dart';

class EnrollmentModel {
  String enrollmentId;
  String studentId;
  String courseId;
  DateTime enrollmentDate;
  int progress;
  List<String> completedLessons;
  String status;
  DateTime? lastAccessedAt;
  bool certificateIssued;
  String? notes;
  
  // Transient fields for UI (not stored in Firestore)
  CourseModel? course; 
  // StudentModel? student; // If needed for admin view

  EnrollmentModel({
    required this.enrollmentId,
    required this.studentId,
    required this.courseId,
    required this.enrollmentDate,
    required this.progress,
    required this.completedLessons,
    required this.status,
    this.lastAccessedAt,
    required this.certificateIssued,
    this.notes,
    this.course,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    return EnrollmentModel(
      enrollmentId: json['enrollmentId'] ?? '',
      studentId: json['studentId'] ?? '',
      courseId: json['courseId'] ?? '',
      enrollmentDate: (json['enrollmentDate'] as Timestamp).toDate(),
      progress: json['progress'] ?? 0,
      completedLessons: List<String>.from(json['completedLessons'] ?? []),
      status: json['status'] ?? 'active',
      lastAccessedAt: json['lastAccessedAt'] != null
          ? (json['lastAccessedAt'] as Timestamp).toDate()
          : null,
      certificateIssued: json['certificateIssued'] ?? false,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enrollmentId': enrollmentId,
      'studentId': studentId,
      'courseId': courseId,
      'enrollmentDate': Timestamp.fromDate(enrollmentDate),
      'progress': progress,
      'completedLessons': completedLessons,
      'status': status,
      'lastAccessedAt': lastAccessedAt != null ? Timestamp.fromDate(lastAccessedAt!) : null,
      'certificateIssued': certificateIssued,
      'notes': notes,
    };
  }
}
