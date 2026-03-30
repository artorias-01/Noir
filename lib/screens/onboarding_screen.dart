import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  // This function saves a flag to the phone so they never see this screen again!
  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
    
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(bottom: 80), // Space for the bottom buttons
        child: PageView(
          controller: _controller,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
          },
          children: [
            _buildPage(
              title: 'Build Better Habits',
              subtitle: 'Create small daily routines that lead to massive long-term results.',
              icon: Icons.auto_graph_rounded,
              color: Colors.blue,
              isDark: isDark,
            ),
            _buildPage(
              title: 'Stay Consistent',
              subtitle: 'Track your daily streaks and watch your progress grow over time.',
              icon: Icons.local_fire_department_rounded,
              color: Colors.orange,
              isDark: isDark,
            ),
            _buildPage(
              title: 'Celebrate Success',
              subtitle: 'Hit your goals, earn your streaks, and enjoy the confetti!',
              icon: Icons.celebration_rounded,
              color: Colors.purple,
              isDark: isDark,
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        color: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        height: 80,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // SKIP Button
            TextButton(
              onPressed: () => _controller.jumpToPage(2),
              child: const Text('SKIP'),
            ),
            
            // The 3 little animated dots
            Row(
              children: List.generate(3, (index) => _buildIndicator(index, isDark)),
            ),
            
            // NEXT or GET STARTED Button
            _currentPage == 2
                ? FilledButton(
                    onPressed: _completeOnboarding,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.bold)),
                  )
                : TextButton(
                    onPressed: () => _controller.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    ),
                    child: const Text('NEXT'),
                  ),
          ],
        ),
      ),
    );
  }

  // Helper widget to draw the little dots at the bottom
  Widget _buildIndicator(int index, bool isDark) {
    bool isCurrentPage = _currentPage == index;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isCurrentPage ? 24 : 8, // Make the active dot wider!
      decoration: BoxDecoration(
        color: isCurrentPage 
            ? Colors.deepPurple 
            : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  // Helper widget to design each swipeable page
  Widget _buildPage({required String title, required String subtitle, required IconData icon, required Color color, required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 100, color: color),
          ),
          const SizedBox(height: 48),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: isDark ? Colors.white70 : Colors.black54),
          ),
        ],
      ),
    );
  }
}