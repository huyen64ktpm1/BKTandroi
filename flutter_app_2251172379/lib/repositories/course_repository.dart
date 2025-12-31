import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class CourseRepository {
  final CollectionReference _coursesCollection =
      FirebaseFirestore.instance.collection('courses');

  // 1. Add Course
  Future<void> addCourse(CourseModel course) async {
    await _coursesCollection.doc(course.courseId).set(course.toJson());
  }

  // 2. Get Course by ID
  Future<CourseModel?> getCourse(String courseId) async {
    DocumentSnapshot doc = await _coursesCollection.doc(courseId).get();
    if (doc.exists) {
      return CourseModel.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // 3. Get All Courses
  Future<List<CourseModel>> getAllCourses() async {
    QuerySnapshot snapshot = await _coursesCollection.get();
    return snapshot.docs
        .map((doc) => CourseModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  // 3.1 Get All Courses Stream (Real-time)
  Stream<List<CourseModel>> getCoursesStream() {
    return _coursesCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CourseModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // 4. Search Courses (Title, Description, Instructor)
  // Firestore doesn't support full-text search easily.
  // We will do client-side filtering or basic prefix match on title.
  // Requirement says "Search in title, description, instructor".
  // For extensive search, usually need Algolia, but simple contains check on client side for small data is acceptable for exam.
  Future<List<CourseModel>> searchCourses(String query) async {
    // Fetch all (assuming small dataset for exam) and filter
    QuerySnapshot snapshot = await _coursesCollection.get();
    List<CourseModel> allCourses = snapshot.docs
        .map((doc) => CourseModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();

    if (query.isEmpty) return allCourses;

    String lowerQuery = query.toLowerCase();
    return allCourses.where((course) {
      return course.title.toLowerCase().contains(lowerQuery) ||
          course.description.toLowerCase().contains(lowerQuery) ||
          course.instructor.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // 5. Filter Courses
  Future<List<CourseModel>> filterCourses({
    String? category,
    String? level,
    double? minPrice,
    double? maxPrice,
  }) async {
    Query query = _coursesCollection;

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    if (level != null && level.isNotEmpty) {
      query = query.where('level', isEqualTo: level);
    }
    // Firestore range filter limitation: can only range filter on one field per query if strict.
    // Price range
    if (minPrice != null) {
      query = query.where('price', isGreaterThanOrEqualTo: minPrice);
    }
    if (maxPrice != null) {
      query = query.where('price', isLessThanOrEqualTo: maxPrice);
    }

    QuerySnapshot snapshot = await query.get();
    return snapshot.docs
        .map((doc) => CourseModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }
  // 6. Seed Sample Data
  // 6. Seed Sample Data (Optionally by category)
  Future<void> seedCourses({String? onlyCategory}) async {
    final List<CourseModel> sampleCourses = [
      CourseModel(
        courseId: 'c001',
        title: 'Flutter for Beginners',
        description: 'Learn Flutter from scratch. Build Android and iOS apps.',
        instructor: 'Le Van A',
        category: 'Programming',
        level: 'Beginner',
        duration: 120,
        price: 0.0,
        imageUrl: 'https://storage.googleapis.com/cms-storage-bucket/70760bf1e88b184bb1bc.png',
        rating: 4.5,
        studentCount: 100,
        lessonCount: 20,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
      CourseModel(
        courseId: 'c101',
        title: 'SwiftUI Masterclass',
        description: 'Build premium iOS applications with SwiftUI.',
        instructor: 'Sarah Connor',
        category: 'Programming',
        level: 'Intermediate',
        duration: 180,
        price: 49.99,
        imageUrl: 'https://developer.apple.com/assets/elements/icons/swiftui/swiftui-96x96_2x.png',
        rating: 4.9,
        studentCount: 120,
        lessonCount: 35,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
       CourseModel(
        courseId: 'c002',
        title: 'Advanced Dart Patterns',
        description: 'Deep dive into Dart language features and patterns.',
        instructor: 'Nguyen Van B',
        category: 'Programming',
        level: 'Advanced',
        duration: 90,
        price: 49.99,
        imageUrl: 'https://dart.dev/assets/img/dash/dash-fainting.png',
        rating: 4.8,
        studentCount: 50,
        lessonCount: 15,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
       CourseModel(
        courseId: 'c003',
        title: 'UI/UX Design Masterclass',
        description: 'Master the art of user interface design.',
        instructor: 'Tran Thi C',
        category: 'Design',
        level: 'Intermediate',
        duration: 150,
        price: 29.99,
        imageUrl: 'https://cdn-icons-png.flaticon.com/512/5228/5228834.png',
        rating: 4.7,
        studentCount: 200,
        lessonCount: 30,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
      CourseModel(
        courseId: 'c301',
        title: 'Graphic Design Basics',
        description: 'Learn color theory, typography and composition.',
        instructor: 'Elena Gilbert',
        category: 'Design',
        level: 'Beginner',
        duration: 100,
        price: 19.99,
        imageUrl: 'https://cdn-icons-png.flaticon.com/512/2991/2991148.png',
        rating: 4.5,
        studentCount: 180,
        lessonCount: 12,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
      CourseModel(
        courseId: 'c004',
        title: 'Data Science with Python',
        description: 'Learn data analysis, visualization and machine learning.',
        instructor: 'Pham Van D',
        category: 'Programming',
        level: 'Beginner',
        duration: 180,
        price: 39.99,
        imageUrl: 'https://cdn-icons-png.flaticon.com/512/2103/2103633.png',
        rating: 4.6,
        studentCount: 300,
        lessonCount: 40,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
      CourseModel(
        courseId: 'c401',
        title: 'Business Strategy 101',
        description: 'Learn how to build and grow a successful business.',
        instructor: 'Mark Cuban',
        category: 'Business',
        level: 'Intermediate',
        duration: 120,
        price: 89.99,
        imageUrl: 'https://cdn-icons-png.flaticon.com/512/1055/1055687.png',
        rating: 4.9,
        studentCount: 150,
        lessonCount: 20,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
      CourseModel(
        courseId: 'c501',
        title: 'English for Beginners',
        description: 'Master basic English grammar and conversation.',
        instructor: 'John Doe',
        category: 'Language',
        level: 'Beginner',
        duration: 200,
        price: 24.99,
        imageUrl: 'https://cdn-icons-png.flaticon.com/512/1055/1055683.png',
        rating: 4.4,
        studentCount: 500,
        lessonCount: 45,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
      CourseModel(
        courseId: 'c006',
        title: 'Ethical Hacking 101',
        description: 'Learn the fundamentals of cybersecurity and hacking.',
        instructor: 'Bui Van F',
        category: 'Data Science',
        level: 'Beginner',
        duration: 120,
        price: 44.99,
        imageUrl: 'https://cdn-icons-png.flaticon.com/512/1055/1055683.png',
        rating: 4.4,
        studentCount: 250,
        lessonCount: 25,
        isPublished: true,
        createdAt: DateTime.now(),
      ),
    ];

    for (var course in sampleCourses) {
      if (onlyCategory == null || onlyCategory == 'All' || course.category == onlyCategory) {
        await _coursesCollection.doc(course.courseId).set(course.toJson());
      }
    }
  }
}
