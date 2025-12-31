import 'package:cloud_firestore/cloud_firestore.dart';

class CourseModel {
  String courseId;
  String title;
  String description;
  String instructor;
  String category;
  String level;
  int duration;
  double price;
  String imageUrl;
  double rating;
  int studentCount;
  int lessonCount;
  bool isPublished;
  DateTime createdAt;

  CourseModel({
    required this.courseId,
    required this.title,
    required this.description,
    required this.instructor,
    required this.category,
    required this.level,
    required this.duration,
    required this.price,
    required this.imageUrl,
    required this.rating,
    required this.studentCount,
    required this.lessonCount,
    required this.isPublished,
    required this.createdAt,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      courseId: json['courseId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      instructor: json['instructor'] ?? '',
      category: json['category'] ?? '',
      level: json['level'] ?? '',
      duration: json['duration'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      studentCount: json['studentCount'] ?? 0,
      lessonCount: json['lessonCount'] ?? 0,
      isPublished: json['isPublished'] ?? false,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseId': courseId,
      'title': title,
      'description': description,
      'instructor': instructor,
      'category': category,
      'level': level,
      'duration': duration,
      'price': price,
      'imageUrl': imageUrl,
      'rating': rating,
      'studentCount': studentCount,
      'lessonCount': lessonCount,
      'isPublished': isPublished,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
