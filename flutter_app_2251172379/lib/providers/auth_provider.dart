import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_model.dart';
import '../repositories/student_repository.dart';

class AuthProvider with ChangeNotifier {
  final StudentRepository _studentRepository = StudentRepository();
  StudentModel? _currentStudent;
  bool _isLoading = false;

  StudentModel? get currentStudent => _currentStudent;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentStudent != null;

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final String? studentId = prefs.getString('studentId');

    if (studentId != null) {
      _isLoading = true;
      notifyListeners();
      
      try {
        final student = await _studentRepository.getStudent(studentId);
        if (student != null) {
          _currentStudent = student;
        } else {
          // If student not found in DB, clear preference
          await logout();
        }
      } catch (e) {
        debugPrint('Error checking login status: $e');
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> login(String email, String password) async {
    // Note: This is an exam requirement "Simulate login". 
    // In real app, we use Firebase Auth. 
    // Here we might just query Firestore for a student with this email.
    // Or we assume "password" is not checked strictly since StudentModel doesn't have password.
    
    _isLoading = true;
    notifyListeners();

    try {
      // Find student by email
      final students = await _studentRepository.getAllStudents();
      final student = students.firstWhere(
        (s) => s.email == email,
        orElse: () => throw Exception('Email not found'),
      );

      // (Optional) Check password if we had one.
      
      _currentStudent = student;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('studentId', student.studentId);
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Login error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(StudentModel student) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Check if email exits
       final students = await _studentRepository.getAllStudents();
       final exists = students.any((s) => s.email == student.email);
       if (exists) {
         throw Exception('Email already exists');
       }

      await _studentRepository.addStudent(student);
      _currentStudent = student;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('studentId', student.studentId);
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Register error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentStudent = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('studentId');
    notifyListeners();
  }
}
