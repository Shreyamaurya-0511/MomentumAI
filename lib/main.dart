import 'package:algovisionapp/features/home/presentation/home_screen.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/ai/presentation/ai_chat_cubit.dart';
import 'features/ai/presentation/ai_chat_screen.dart';
import 'firebase_options.dart';
import 'features/splash/presentation/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    appleProvider: kDebugMode ? AppleProvider.debug : AppleProvider.deviceCheck,
    androidProvider: kDebugMode
        ? AndroidProvider.debug
        : AndroidProvider.playIntegrity,
  );

  runApp(const AlgoVisionApp());
}

class AlgoVisionApp extends StatefulWidget {
  const AlgoVisionApp({super.key});
  static final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  State<AlgoVisionApp> createState() => _AlgoVisionAppState();
}

class _AlgoVisionAppState extends State<AlgoVisionApp> {
  var _themeMode = ThemeMode.light;
  var _showSplash = true;

  void _toggleTheme() => setState(() {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AiChatCubit(),
    child: MaterialApp(
      navigatorKey: AlgoVisionApp._navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'AlgoVision',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: _showSplash
          ? SplashScreen(onFinished: () => setState(() => _showSplash = false))
          : const HomeScreen(),
      builder: (context, child) => _AppControls(
        navigatorKey: AlgoVisionApp._navigatorKey,
        isDark: _themeMode == ThemeMode.dark,
        showControls: !_showSplash,
        onThemeToggle: _toggleTheme,
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
}

class _AppControls extends StatefulWidget {
  const _AppControls({
    required this.navigatorKey,
    required this.child,
    required this.isDark,
    required this.showControls,
    required this.onThemeToggle,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;
  final bool isDark;
  final bool showControls;
  final VoidCallback onThemeToggle;

  @override
  State<_AppControls> createState() => _AppControlsState();
}

class _AppControlsState extends State<_AppControls> {
  var _isChatOpen = false;

  Future<void> _openChat() async {
    final navigatorContext = widget.navigatorKey.currentContext;
    if (navigatorContext == null || _isChatOpen) return;
    setState(() => _isChatOpen = true);
    try {
      await showModalBottomSheet<void>(
        context: navigatorContext,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const FractionallySizedBox(
          heightFactor: 0.94,
          child: AiChatScreen(),
        ),
      );
    } finally {
      if (mounted) setState(() => _isChatOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (widget.showControls && !_isChatOpen)
        Positioned(
          top: 8,
          right: 12,
          child: SafeArea(
            child: Semantics(
              label: widget.isDark ? 'Use light mode' : 'Use dark mode',
              button: true,
              child: IconButton.filled(
                onPressed: widget.onThemeToggle,
                icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
              ),
            ),
          ),
        ),
      if (widget.showControls && !_isChatOpen)
        Positioned(
          right: 24,
          bottom: 24,
          child: SafeArea(
            child: FloatingActionButton(
              heroTag: 'global-ai-chat',
              shape: const CircleBorder(),
              onPressed: _openChat,
              child: const Icon(Icons.auto_awesome),
            ),
          ),
        ),
    ],
  );
}
