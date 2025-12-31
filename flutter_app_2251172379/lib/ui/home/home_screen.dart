import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_app_2251172379/providers/auth_provider.dart';
import 'package:flutter_app_2251172379/repositories/course_repository.dart';
import 'package:flutter_app_2251172379/models/course_model.dart';
import 'package:flutter_app_2251172379/ui/courses/course_detail_screen.dart';
import 'package:flutter_app_2251172379/ui/my_courses/my_courses_screen.dart';
import 'package:flutter_app_2251172379/repositories/enrollment_repository.dart';
import 'package:flutter_app_2251172379/models/enrollment_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  // Filters
  String _selectedCategory = 'All';
  String _selectedLevel = 'All';
  RangeValues _priceRange = const RangeValues(0, 500);

  final List<String> _categories = ['All', 'Programming', 'Design', 'Business', 'Language', 'Music'];
  final List<String> _levels = ['All', 'Beginner', 'Intermediate', 'Advanced'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filter Courses'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Category'),
                    value: _selectedCategory,
                    items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Level'),
                    value: _selectedLevel,
                    items: _levels.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                    onChanged: (v) => setState(() => _selectedLevel = v!),
                  ),
                  const SizedBox(height: 16),
                  Text('Price Range: \$${_priceRange.start.toInt()} - \$${_priceRange.end.toInt()}'),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 1000,
                    divisions: 20,
                    labels: RangeLabels('\$${_priceRange.start.toInt()}', '\$${_priceRange.end.toInt()}'),
                    onChanged: (v) => setState(() => _priceRange = v),
                  ),
                ],
              ),
              actions: [
                TextButton(
                   onPressed: () {
                     // Reset
                     setState(() {
                       _selectedCategory = 'All';
                        _selectedLevel = 'All';
                        _priceRange = const RangeValues(0, 500);
                     });
                   },
                   child: const Text('Reset'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Apply (just pop, parent setState will be called after pop if we return result, 
                    // but since variables are in parent state, we need to call setState in parent. 
                    // Actually, StatefulBuilder only updates Dialog. We need to update parent state.)
                    Navigator.pop(context, true);
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    ).then((result) {
       if (result == true) {
         setState(() {}); // Rebuild main screen with new filters
       }
    });
  }

  List<CourseModel> _filterCourses(List<CourseModel> allCourses) {
     return allCourses.where((course) {
       // Search
       final query = _searchController.text.toLowerCase();
       final matchesSearch = course.title.toLowerCase().contains(query) ||
           course.description.toLowerCase().contains(query) ||
           course.instructor.toLowerCase().contains(query);
       
       if (!matchesSearch) return false;

       // Category
       if (_selectedCategory != 'All' && course.category != _selectedCategory) return false;

       // Level
       if (_selectedLevel != 'All' && course.level != _selectedLevel) return false;

       // Price
       if (course.price < _priceRange.start || course.price > _priceRange.end) return false;

       return true;
     }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final repo = Provider.of<CourseRepository>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Online Learning - 2251172379', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_for_offline_rounded),
            onPressed: () async {
              await repo.seedCourses(onlyCategory: _selectedCategory);
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_selectedCategory == 'All' ? 'All' : _selectedCategory} courses loaded!')));
            },
            tooltip: 'Load Data',
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => Navigator.pushNamed(context, '/certificates'),
            tooltip: 'My Certificates',
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_outline_rounded),
            onPressed: () => Navigator.pushNamed(context, '/my-courses'),
            tooltip: 'My Courses',
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildFilters(),
          Expanded(
            child: StreamBuilder<List<CourseModel>>(
              stream: repo.getCoursesStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                
                final allCourses = snapshot.data ?? [];
                final visibleCourses = _filterCourses(allCourses);

                if (visibleCourses.isEmpty) return _buildNoResults(repo);

                final enrollmentRepo = Provider.of<EnrollmentRepository>(context, listen: false);
                return StreamBuilder<List<EnrollmentModel>>(
                  stream: enrollmentRepo.getEnrollmentsByStudentStream(auth.currentStudent?.studentId ?? ''),
                  builder: (context, enrollmentSnapshot) {
                    final enrollments = enrollmentSnapshot.data ?? [];
                    final enrolledIds = enrollments.map((e) => e.courseId).toSet();

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: visibleCourses.length,
                      itemBuilder: (context, index) {
                        final course = visibleCourses[index];
                        return _buildCourseCard(course, enrolledIds.contains(course.courseId));
                      },
                    );
                  }
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0D47A1),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.black87),
            decoration: InputDecoration(
              hintText: 'Search for courses...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF0D47A1)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              suffixIcon: _searchController.text.isNotEmpty 
                ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState((){}); }) 
                : IconButton(icon: const Icon(Icons.filter_list), onPressed: _showFilterDialog),
            ),
            onChanged: (val) => setState((){}),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        children: _categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedCategory = cat),
              selectedColor: const Color(0xFF0D47A1).withOpacity(0.2),
              checkmarkColor: const Color(0xFF0D47A1),
              labelStyle: TextStyle(
                color: isSelected ? const Color(0xFF0D47A1) : Colors.black54,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? const Color(0xFF0D47A1) : Colors.transparent)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCourseCard(CourseModel course, bool isEnrolled) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  course.imageUrl.isNotEmpty
                      ? Image.network(course.imageUrl, fit: BoxFit.cover, errorBuilder: (_,__,___)=> const Icon(Icons.book, size: 50))
                      : Container(color: const Color(0xFF0D47A1).withOpacity(0.1), child: const Icon(Icons.book, size: 40, color: Color(0xFF0D47A1))),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(8)),
                      child: Text('\$${course.price.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                    ),
                  ),
                  if (isEnrolled)
                     Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00BFA5),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)],
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white, size: 12),
                            SizedBox(width: 4),
                            Text('JOINED', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(course.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(course.instructor, style: TextStyle(fontSize: 12, color: Colors.grey[600]), overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text('4.5', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                            const Spacer(),
                            Text(course.level, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF00BFA5))),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults(CourseRepository repo) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(_selectedCategory == 'All' ? 'No courses found' : 'No ${_selectedCategory} courses found', 
            style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              await repo.seedCourses(onlyCategory: _selectedCategory);
              if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_selectedCategory} data created!')));
            },
            icon: const Icon(Icons.cloud_download_rounded),
            label: Text('Load ${_selectedCategory == 'All' ? 'All' : _selectedCategory} Data'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
          ),
        ],
      ),
    );
  }
}
