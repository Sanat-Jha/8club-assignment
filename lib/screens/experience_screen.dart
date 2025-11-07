import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/experience_provider.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/experience_card.dart';
import 'question_screen.dart';

class ExperienceScreen extends ConsumerStatefulWidget {
  const ExperienceScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ExperienceScreen> createState() => _ExperienceScreenState();
}

class _ExperienceScreenState extends ConsumerState<ExperienceScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _buttonController;
  late AnimationController _waveController;
  late Animation<double> _headerSlideAnimation;
  late Animation<double> _headerFadeAnimation;
  late Animation<double> _buttonPulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // Header animation controller
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _headerSlideAnimation = Tween<double>(begin: -50, end: 0).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic),
    );

    _headerFadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeIn),
    );

    // Button pulse animation
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _buttonPulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.easeInOut),
    );

    // Wave animation controller
    _waveController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    _buttonController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  double _getAspectRatio(Set<int> selectedIds, List<dynamic> experiences) {
    return selectedIds.isNotEmpty ? 0.65 : 0.85;
  }

  @override
  Widget build(BuildContext context) {
    final experiencesAsync = ref.watch(experienceProvider);
    final onboardingState = ref.watch(onboardingProvider);
    final onboardingNotifier = ref.read(onboardingProvider.notifier);
    final hasSelection = onboardingState.selectedIds.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Animated diagonal waves background
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              return CustomPaint(
                painter: DiagonalWavesPainter(
                  animationValue: _waveController.value,
                  hasSelection: hasSelection,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Radial gradient overlay for depth
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topRight,
                radius: 1.2,
                colors: [
                  const Color(0xFF00D9FF).withOpacity(0.03),
                  Colors.transparent,
                  Colors.transparent,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Custom AppBar with electric blue theme
                _buildCustomAppBar(hasSelection),
                
                Expanded(
                  child: experiencesAsync.when(
                    data: (experiences) => _buildMainContent(
                      experiences,
                      onboardingState,
                      onboardingNotifier,
                      hasSelection,
                    ),
                    loading: () => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF00D9FF).withOpacity(0.2),
                                  const Color(0xFF0099FF).withOpacity(0.1),
                                ],
                              ),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF00D9FF),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Loading experiences...',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    error: (e, _) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.error_outline_rounded,
                              color: Colors.red.withOpacity(0.7),
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error: $e',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar(bool hasSelection) {
    return AnimatedBuilder(
      animation: _headerController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _headerSlideAnimation.value),
          child: Opacity(
            opacity: _headerFadeAnimation.value,
            child: Container(
              height: 100,
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF00D9FF).withOpacity(0.12),
                    const Color(0xFF0099FF).withOpacity(0.06),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFF00D9FF).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  // Animated progress indicator
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF00D9FF),
                          Color(0xFF0099FF),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00D9FF).withOpacity(0.6),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Title with modern styling
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Color(0xFF00D9FF),
                              Color(0xFFFFFFFF),
                            ],
                          ).createShader(bounds),
                          child: const Text(
                            'Host Onboarding',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: Color(0xFF00D9FF),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'STEP 1 OF 3',
                              style: TextStyle(
                                color: const Color(0xFF00D9FF).withOpacity(0.7),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Selection counter with electric blue theme
                  if (hasSelection)
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 400),
                      tween: Tween(begin: 0, end: 1),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF00D9FF),
                                  Color(0xFF0099FF),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00D9FF).withOpacity(0.4),
                                  blurRadius: 16,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${ref.watch(onboardingProvider).selectedIds.length}',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.black,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainContent(
    List<dynamic> experiences,
    dynamic onboardingState,
    dynamic onboardingNotifier,
    bool hasSelection,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          
          // Animated heading with electric blue accents
          AnimatedBuilder(
            animation: _headerController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _headerSlideAnimation.value * 0.5),
                child: Opacity(
                  opacity: _headerFadeAnimation.value,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            Color(0xFFCCCCCC),
                            Color(0xFF00D9FF),
                          ],
                          stops: [0.0, 0.7, 1.0],
                        ).createShader(bounds),
                        child: const Text(
                          'What kind of experiences\ndo you want to host?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            height: 4,
                            width: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF00D9FF),
                                  Color(0xFF0099FF),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(2),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00D9FF).withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            height: 4,
                            width: 20,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00D9FF).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 32),
          
          // Grid with staggered animation
          Expanded(
            child: GridView.builder(
              physics: const BouncingScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: _getAspectRatio(
                  onboardingState.selectedIds,
                  experiences,
                ),
              ),
              itemCount: experiences.length,
              itemBuilder: (context, index) {
                final exp = experiences[index];
                final selected = onboardingState.selectedIds.contains(exp.id);
                
                return TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 400 + (index * 80)),
                  tween: Tween(begin: 0, end: 1),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(0, 30 * (1 - value)),
                      child: Opacity(
                        opacity: value,
                        child: ExperienceCard(
                          key: ValueKey(exp.id),
                          experience: exp,
                          selected: selected,
                          onTap: () {
                            onboardingNotifier.toggleExperience(exp.id);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Enhanced text field with electric blue styling
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 600),
            tween: Tween(begin: 0, end: 1),
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF00D9FF).withOpacity(0.08),
                          const Color(0xFF0099FF).withOpacity(0.04),
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFF00D9FF).withOpacity(0.2),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      maxLines: 3,
                      maxLength: 250,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.6,
                        letterSpacing: 0.3,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Add a note about your hosting experience (optional)',
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 14,
                          letterSpacing: 0.5,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: Color(0xFF00D9FF),
                            width: 2.5,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        counterStyle: TextStyle(
                          color: const Color(0xFF00D9FF).withOpacity(0.5),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        fillColor: Colors.transparent,
                        filled: true,
                        contentPadding: const EdgeInsets.all(20),
                      ),
                      onChanged: (val) {
                        onboardingNotifier.updateExperienceNote(val);
                      },
                    ),
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 28),
          
          // Enhanced button with electric blue theme - NO GLOW
          AnimatedBuilder(
            animation: _buttonPulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: hasSelection ? _buttonPulseAnimation.value : 1.0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  width: double.infinity,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: hasSelection
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF00D9FF),
                              Color(0xFF0099FF),
                              Color(0xFF0077DD),
                            ],
                          )
                        : LinearGradient(
                            colors: [
                              const Color(0xFF00D9FF).withOpacity(0.12),
                              const Color(0xFF0099FF).withOpacity(0.08),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: hasSelection
                          ? const Color(0xFF00D9FF).withOpacity(0.6)
                          : const Color(0xFF00D9FF).withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      splashColor: Colors.white.withOpacity(0.1),
                      highlightColor: Colors.white.withOpacity(0.05),
                      onTap: hasSelection
                          ? () {
                              print({
                                'selected_experiences': onboardingState.selectedIds.toList(),
                                'experience_note': onboardingState.experienceNote,
                              });
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder: (context, animation, secondaryAnimation) =>
                                      const QuestionScreen(),
                                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                    const begin = Offset(1.0, 0.0);
                                    const end = Offset.zero;
                                    const curve = Curves.easeInOutCubic;
                                    var tween = Tween(begin: begin, end: end)
                                        .chain(CurveTween(curve: curve));
                                    return SlideTransition(
                                      position: animation.drive(tween),
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                                ),
                              );
                            }
                          : null,
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'NEXT',
                              style: TextStyle(
                                color: hasSelection ? Colors.black : Colors.white.withOpacity(0.3),
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                letterSpacing: 2.0,
                              ),
                            ),
                            const SizedBox(width: 12),
                            AnimatedRotation(
                              turns: hasSelection ? 0 : -0.5,
                              duration: const Duration(milliseconds: 400),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: hasSelection 
                                      ? Colors.black.withOpacity(0.2)
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: hasSelection ? Colors.black : Colors.white.withOpacity(0.3),
                                  size: 22,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// Custom painter for animated diagonal waves
class DiagonalWavesPainter extends CustomPainter {
  final double animationValue;
  final bool hasSelection;

  DiagonalWavesPainter({
    required this.animationValue,
    required this.hasSelection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Wave 1 - Fastest, lightest
    _drawDiagonalWave(
      canvas,
      size,
      animationValue * 2 * pi,
      const Color(0xFF00D9FF).withOpacity(hasSelection ? 0.06 : 0.04),
      0.8,
      30.0,
    );

    // Wave 2 - Medium speed
    _drawDiagonalWave(
      canvas,
      size,
      animationValue * 1.5 * pi,
      const Color(0xFF0099FF).withOpacity(hasSelection ? 0.05 : 0.03),
      1.2,
      40.0,
    );

    // Wave 3 - Slowest, darkest
    _drawDiagonalWave(
      canvas,
      size,
      animationValue * 1.0 * pi,
      const Color(0xFF0077DD).withOpacity(hasSelection ? 0.04 : 0.02),
      1.5,
      50.0,
    );
  }

  void _drawDiagonalWave(
    Canvas canvas,
    Size size,
    double phase,
    Color color,
    double frequency,
    double amplitude,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);

    final path = Path();
    
    // Start from top-left, but offset for diagonal effect
    path.moveTo(-size.width * 0.2, 0);

    // Create wave pattern diagonally across the screen
    for (double i = -size.width * 0.2; i <= size.width * 1.2; i++) {
      // Calculate y position with sine wave
      final waveHeight = sin((i * 0.01 * frequency) + phase) * amplitude;
      // Add diagonal offset (y increases with x)
      final diagonalOffset = (i / size.width) * size.height * 0.3;
      final y = (size.height * 0.3) + diagonalOffset + waveHeight;
      
      path.lineTo(i, y);
    }

    // Complete the path
    path.lineTo(size.width * 1.2, size.height);
    path.lineTo(-size.width * 0.2, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(DiagonalWavesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.hasSelection != hasSelection;
  }
}
