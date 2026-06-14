import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../routes/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/constants.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _pages = const [
    _OnboardingData(
      icon: Icons.movie_filter_rounded,
      title: 'Thousands of Movies\nin One Place',
      subtitle: 'Enjoy the best movies and TV shows\nfrom around the world',
      color: Color(0xFF0A2A14),
    ),
    _OnboardingData(
      icon: Icons.tune_rounded,
      title: 'Filter by\nYour Taste',
      subtitle: 'Search by genre, year, rating\nand language with ease',
      color: Color(0xFF0A1A14),
    ),
    _OnboardingData(
      icon: Icons.bookmark_rounded,
      title: 'Save Your\nWatchlist',
      subtitle: 'Add any movie or show to your list\nand watch it whenever you want',
      color: Color(0xFF071A0A),
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboarded, true);
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) => _OnboardingPage(data: _pages[i]),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, AppColors.bgMain],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: _pages.length,
                    effect: ExpandingDotsEffect(
                      dotColor: AppColors.border,
                      activeDotColor: AppColors.primaryLight,
                      dotHeight: 8, dotWidth: 8, expansionFactor: 3,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentPage < _pages.length - 1) {
                          _pageController.nextPage(duration: AppConstants.durationMed, curve: Curves.easeInOut);
                        } else {
                          _finish();
                        }
                      },
                      child: Text(_currentPage < _pages.length - 1 ? 'Next' : 'Get Started'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_currentPage < _pages.length - 1)
                    TextButton(onPressed: _finish, child: const Text('Skip')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;
  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [data.color, AppColors.bgMain],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 140, height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.bgSurface,
                  border: Border.all(color: AppColors.borderLight, width: 1.5),
                  boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 32, spreadRadius: 8)],
                ),
                child: Icon(data.icon, color: AppColors.primaryLight, size: 64),
              ),
              const SizedBox(height: 48),
              Text(data.title, style: AppTextStyles.displayMedium, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text(data.subtitle, style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textMuted), textAlign: TextAlign.center),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  const _OnboardingData({required this.icon, required this.title, required this.subtitle, required this.color});
}