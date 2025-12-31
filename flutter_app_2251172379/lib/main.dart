import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'repositories/course_repository.dart';
import 'repositories/enrollment_repository.dart';
// import 'firebase_options.dart'; // Uncomment if generated

import 'package:google_fonts/google_fonts.dart';

import 'ui/auth/login_screen.dart';
import 'ui/home/home_screen.dart';
import 'ui/my_courses/my_courses_screen.dart';
import 'ui/certificate/certificate_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase using default options
  // If you haven't generated firebase_options.dart, make sure google-services.json is in android/app
  try {
     await Firebase.initializeApp(
       // options: DefaultFirebaseOptions.currentPlatform, // Uncomment if using CLI
     );
  } catch (e) {
    debugPrint("Firebase init error (ignore if hot reload/hot restart issue): $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        Provider(create: (_) => CourseRepository()),
        Provider(create: (_) => EnrollmentRepository()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'Online Learning System',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF0D47A1),
                primary: const Color(0xFF0D47A1),
                secondary: const Color(0xFF00BFA5),
                error: const Color(0xFFFF5252),
                surface: Colors.white,
              ),
              textTheme: GoogleFonts.outfitTextTheme().copyWith(
                bodyLarge: GoogleFonts.inter(fontSize: 16),
                bodyMedium: GoogleFonts.inter(fontSize: 14),
              ),
              appBarTheme: AppBarTheme(
                centerTitle: true,
                backgroundColor: const Color(0xFF0D47A1),
                foregroundColor: Colors.white,
                elevation: 0,
                titleTextStyle: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              cardTheme: CardThemeData(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF0D47A1), width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFFF5252), width: 1),
                ),
                hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D47A1),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  textStyle: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            home: auth.isLoggedIn ? const HomeScreen() : const LoginScreen(),
            routes: {
              '/home': (context) => const HomeScreen(),
              '/my-courses': (context) => const MyCoursesScreen(),
              '/login': (context) => const LoginScreen(),
              '/certificates': (context) => const CertificateScreen(),
            },
          );
        },
      ),
    );
  }
}
