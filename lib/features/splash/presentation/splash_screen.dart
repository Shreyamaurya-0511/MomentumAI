import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _finishSplash();
  }

  Future<void> _finishSplash() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (mounted) widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    final scale = Tween<double>(
      begin: 0.8,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF172554), Color(0xFF312E81), Color(0xFF581C87)],
          ),
        ),
        child: Stack(
          children: [
            const _Glow(color: Color(0xFF22D3EE), top: -100, left: -80),
            const _Glow(color: Color(0xFFF472B6), bottom: -120, right: -80),
            Center(
              child: FadeTransition(
                opacity: fade,
                child: ScaleTransition(
                  scale: scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                          Icons.emoji_symbols_sharp,
                          color: Colors.white,
                          size: 62,
                        ),

                      const SizedBox(height: 26),
                      const Text(
                        'AlgoVision',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Visualize. Understand. Master.',
                        style: TextStyle(
                          color: Color(0xFFE0E7FF),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ColourDot(Color(0xFFF472B6)),
                          SizedBox(width: 8),
                          _ColourDot(Color(0xFF22D3EE)),
                          SizedBox(width: 8),
                          _ColourDot(Color(0xFFFB923C)),
                          SizedBox(width: 8),
                          _ColourDot(Color(0xFFFACC15)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Align(
              alignment: Alignment(0, 0.86),
              child: SizedBox(
                width: 116,
                child: LinearProgressIndicator(
                  minHeight: 4,
                  borderRadius: BorderRadius.all(Radius.circular(99)),
                  color: Color(0xFF22D3EE),
                  backgroundColor: Color(0x33FFFFFF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColourDot extends StatelessWidget {
  const _ColourDot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _Glow extends StatelessWidget {
  const _Glow({
    required this.color,
    this.top,
    this.right,
    this.bottom,
    this.left,
  });

  final Color color;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;

  @override
  Widget build(BuildContext context) => Positioned(
    top: top,
    right: right,
    bottom: bottom,
    left: left,
    child: IgnorePointer(
      child: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.16),
          boxShadow: [BoxShadow(color: color, blurRadius: 72)],
        ),
      ),
    ),
  );
}
