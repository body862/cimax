import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/constants.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _dotsController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _dotsOpacity;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startSplash();
  }

  void _setupAnimations() {
    _logoController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.elasticOut));
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeIn));
    _textController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _textController, curve: Curves.easeIn));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));
    _dotsController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _dotsOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _dotsController, curve: Curves.easeIn));
  }

  Future<void> _startSplash() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    _textController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _dotsController.forward();
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) _navigate();
  }

  Future<void> _navigate() async {
    final prefs = await SharedPreferences.getInstance();
    final isOnboarded = prefs.getBool(AppConstants.keyOnboarded) ?? false;
    if (!mounted) return;
    final authState = ref.read(authStateProvider);
    final isLoggedIn = authState.valueOrNull != null;
    if (!isOnboarded) {
      context.go(AppRoutes.onboarding);
    } else if (isLoggedIn) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF070B14), Color(0xFF0A1A0F), Color(0xFF070B14)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _logoController,
                builder: (_, __) => Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(scale: _logoScale.value, child: _buildLogo()),
                ),
              ),
              const SizedBox(height: 24),
              AnimatedBuilder(
                animation: _textController,
                builder: (_, __) => Opacity(
                  opacity: _textOpacity.value,
                  child: SlideTransition(position: _textSlide, child: _buildAppName()),
                ),
              ),
              const SizedBox(height: 60),
              AnimatedBuilder(
                animation: _dotsController,
                builder: (_, __) => Opacity(opacity: _dotsOpacity.value, child: _buildLoadingDots()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 90, height: 90,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(colors: [Color(0xFF158A3E), Color(0xFF0A1A0F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: AppColors.borderLight, width: 1.5),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 24, spreadRadius: 4)],
      ),
      child: const Center(child: Icon(Icons.play_arrow_rounded, color: AppColors.primaryLight, size: 48)),
    );
  }

  Widget _buildAppName() {
    return Column(
      children: [
        Text('CIMAX', style: AppTextStyles.appBarTitle.copyWith(fontSize: 36, letterSpacing: 8,
            shadows: [Shadow(color: AppColors.primaryLight.withValues(alpha: 0.5), blurRadius: 16)])),
        const SizedBox(height: 6),
        Text('STREAM BEYOND LIMITS', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryLight, letterSpacing: 2)),
      ],
    );
  }

  Widget _buildLoadingDots() {
    return Row(mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (i) => _AnimatedDot(index: i)));
  }
}

class _AnimatedDot extends StatefulWidget {
  final int index;
  const _AnimatedDot({required this.index});
  @override
  State<_AnimatedDot> createState() => _AnimatedDotState();
}

class _AnimatedDotState extends State<_AnimatedDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _anim = Tween<double>(begin: 0.3, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    Future.delayed(Duration(milliseconds: widget.index * 150), () { if (mounted) _controller.repeat(reverse: true); });
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.index == 0 ? 16 : 8, height: 8,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
            color: AppColors.primaryLight.withValues(alpha: _anim.value)),
      ),
    );
  }
}