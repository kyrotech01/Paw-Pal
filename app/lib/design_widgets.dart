import 'dart:async';
import 'package:flutter/material.dart';

const _pine = Color(0xFF0D4339);
const _mint = Color(0xFFD7F1E5);
const _surface = Color(0xFFF9FAF7);
const _muted = Color(0xFF55706A);

class PawSplash extends StatefulWidget {
  const PawSplash({
    super.key,
    required this.onContinue,
    required this.returning,
  });
  final VoidCallback onContinue;
  final bool returning;
  @override
  State<PawSplash> createState() => _PawSplashState();
}

class _PawSplashState extends State<PawSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..forward();
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    if (widget.returning)
      _timer = Timer(const Duration(milliseconds: 1600), widget.onContinue);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _pine,
    body: Stack(
      children: [
        Positioned(
          top: -100,
          right: -90,
          child: Container(
            width: 250,
            height: 250,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF23564C),
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -100,
          child: Container(
            width: 250,
            height: 250,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF294A3D),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _pill(
                      const Icon(
                        Icons.verified_outlined,
                        size: 14,
                        color: _mint,
                      ),
                      'Trusted Pet Community',
                    ),
                    if (!widget.returning)
                      InkWell(
                        onTap: () => _animation.forward(from: 0),
                        child: _pill(
                          const Icon(
                            Icons.replay,
                            size: 16,
                            color: Colors.white,
                          ),
                          'Replay',
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FadeTransition(
                          opacity: _animation,
                          child: ScaleTransition(
                            scale: CurvedAnimation(
                              parent: _animation,
                              curve: Curves.easeOutCubic,
                            ),
                            child: Container(
                              width: 218,
                              height: 218,
                              padding: const EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white24,
                                  width: 2,
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _mint,
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/branding/paw_pal_mark.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Paw & Pal',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Buy · Adopt · Care',
                          style: TextStyle(color: _mint, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!widget.returning) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final color in const [
                        Color(0xFF778147),
                        Color(0xFF9FC5B8),
                        Color(0xFFE96E3F),
                      ])
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _mint,
                        foregroundColor: _pine,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: widget.onContinue,
                      icon: const Text('Get started'),
                      label: const Icon(Icons.arrow_forward, size: 18),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Verified breeders, shelters & care near you',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _mint, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _pill(Widget icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: _mint,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class PawOnboarding extends StatefulWidget {
  const PawOnboarding({super.key, required this.onComplete});
  final VoidCallback onComplete;
  @override
  State<PawOnboarding> createState() => _PawOnboardingState();
}

class _PawOnboardingState extends State<PawOnboarding> {
  final _controller = PageController();
  int _page = 0;
  static const _slides = [
    (
      'Find your companion',
      'Explore pets for adoption and sale from local breeders and shelters near you.',
      'Adoption & Breeders',
    ),
    (
      'Verified health first',
      'Review vaccination records, age details, and seller verification before you ever meet.',
      'Vet Checked & Vaccinated',
    ),
    (
      'Chat, shop & care',
      'Message sellers directly, order quality food and toys, and book local vet visits in one app.',
      'Direct Chat & Shop',
    ),
  ];
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _move(int index) => _controller.animateToPage(
    index,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _surface,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/branding/paw_pal_mark.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Paw & Pal',
                    style: TextStyle(
                      color: _pine,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: widget.onComplete,
                  style: TextButton.styleFrom(foregroundColor: _pine),
                  child: const Text('Skip'),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, index) {
                final slide = _slides[index];
                return LayoutBuilder(
                  builder: (context, box) {
                    final size = (box.maxHeight * .53)
                        .clamp(110.0, 300.0)
                        .clamp(110.0, box.maxWidth - 48)
                        .toDouble();
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: size,
                                  height: size,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _mint,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFFCADBD4),
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.asset(
                                          'assets/stitch/onboarding_${index + 1}.jpg',
                                          fit: BoxFit.cover,
                                        ),
                                        Align(
                                          alignment: Alignment.bottomCenter,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 8,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                slide.$3,
                                                style: const TextStyle(
                                                  color: _pine,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  slide.$1,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: _pine,
                                    fontSize: 30,
                                    fontFamily: 'RedHatText',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  slide.$2,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 16,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _page ? 24 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: i == _page ? _pine : const Color(0xFFD0E0D9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (_page > 0) ...[
                      OutlinedButton(
                        onPressed: () => _move(_page - 1),
                        child: const Text('Back'),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _pine,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => _page == 2
                              ? widget.onComplete()
                              : _move(_page + 1),
                          child: Text(_page == 2 ? 'Get started' : 'Next'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
