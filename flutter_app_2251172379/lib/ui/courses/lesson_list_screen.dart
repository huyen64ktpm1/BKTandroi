import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/enrollment_model.dart';
import '../../repositories/enrollment_repository.dart';

class LessonListScreen extends StatelessWidget {
  final EnrollmentModel enrollment;

  const LessonListScreen({super.key, required this.enrollment});

  @override
  Widget build(BuildContext context) {
    final repo = EnrollmentRepository();
    
    // Generate dummy lessons for exam
    final lessons = List.generate(
      enrollment.course?.lessonCount ?? 10,
      (index) => "Lesson ${index + 1}: Content for ${enrollment.course?.title ?? 'this course'}",
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('${enrollment.course?.title ?? 'Course Content'} - 2251172379'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF0D47A1),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Course Progress',
                      style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${enrollment.progress}%',
                      style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: enrollment.progress / 100,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00BFA5)),
                    minHeight: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${enrollment.completedLessons.length} of ${enrollment.course?.lessonCount ?? 10} lessons completed',
                  style: GoogleFonts.inter(color: Colors.white.withOpacity(0.8), fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: lessons.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final lessonId = "L${index + 1}";
                final isCompleted = enrollment.completedLessons.contains(lessonId);

                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey[200]!),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    leading: CircleAvatar(
                      backgroundColor: isCompleted ? const Color(0xFF00BFA5).withOpacity(0.1) : Colors.grey[100],
                      child: Text(
                        "${index + 1}",
                        style: TextStyle(
                          color: isCompleted ? const Color(0xFF00BFA5) : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      lessons[index],
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    trailing: isCompleted
                        ? const Icon(Icons.check_circle, color: Color(0xFF00BFA5))
                        : OutlinedButton(
                            onPressed: () async {
                              await repo.updateProgress(
                                enrollment.enrollmentId,
                                lessonId,
                                enrollment.course?.lessonCount ?? 10,
                              );
                              // Simple reload strategy: pop or use a stream
                              if (context.mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Lesson marked as completed!')),
                                );
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF0D47A1)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Complete'),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
