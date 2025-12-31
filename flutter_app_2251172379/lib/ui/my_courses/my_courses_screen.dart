import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/enrollment_repository.dart';
import '../../models/enrollment_model.dart';
import '../../models/course_model.dart';
import '../courses/lesson_list_screen.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {

  // Simulate watching a lesson
  Future<void> _updateProgress(EnrollmentModel enrollment) async {
      final repo = Provider.of<EnrollmentRepository>(context, listen: false);
      // Simulate lesson ID
      String lessonId = DateTime.now().millisecondsSinceEpoch.toString(); 
      // Assume total lessons = 10 for simplicity
      int total = enrollment.course?.lessonCount ?? 10;
      if (total == 0) total = 10; 
      
      await repo.updateProgress(enrollment.enrollmentId, lessonId, total);
      // No need to reload manually, Stream will update
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final repo = Provider.of<EnrollmentRepository>(context, listen: false);

    if (auth.currentStudent == null) {
       return const Scaffold(body: Center(child: Text("Please login.")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('My Learning - 2251172379', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: StreamBuilder<List<EnrollmentModel>>(
        stream: repo.getEnrollmentsByStudentStream(auth.currentStudent!.studentId),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final enrollments = snapshot.data ?? [];

          if (enrollments.isEmpty) {
             return Center(
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   Icon(Icons.book_outlined, size: 80, color: Colors.grey[300]),
                   const SizedBox(height: 16),
                   Text('No Enrollments Yet', style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.bold)),
                   const SizedBox(height: 16),
                   ElevatedButton(
                     onPressed: () => Navigator.pop(context),
                     child: const Text('Go Explore Courses'),
                   ),
                 ],
               ),
             );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: enrollments.length,
            itemBuilder: (context, index) {
              final enrollment = enrollments[index];
              final course = enrollment.course;
              final isCompleted = enrollment.progress >= 100;
              
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D47A1).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.school_outlined, color: Color(0xFF0D47A1)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course?.title ?? 'Loading Course...',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                Text(course?.instructor ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                              ],
                            ),
                          ),
                          if (isCompleted)
                            const Icon(Icons.check_circle, color: Color(0xFF00BFA5)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: enrollment.progress / 100,
                                minHeight: 8,
                                backgroundColor: Colors.grey[200],
                                color: isCompleted ? const Color(0xFF00BFA5) : const Color(0xFF0D47A1),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text('${enrollment.progress}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (enrollment.certificateIssued)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                              child: const Row(
                                children: [
                                  Icon(Icons.workspace_premium, color: Colors.amber, size: 16),
                                  SizedBox(width: 4),
                                  Text('CERTIFICATE', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 10)),
                                ],
                              ),
                            )
                          else
                            const SizedBox(),
                          if (!isCompleted)
                            ElevatedButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LessonListScreen(enrollment: enrollment),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0D47A1),
                                minimumSize: const Size(140, 44),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('CONTINUE'),
                            )
                          else
                             OutlinedButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LessonListScreen(enrollment: enrollment),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF0D47A1)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                minimumSize: const Size(140, 44),
                              ),
                              child: const Text('VIEW LESSONS'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
