import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800));
  late final Animation<double> _fade =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _controller.forward();
    Timer(const Duration(seconds: 2), _decideNext);
  }

  void _decideNext() {
    final bool isLoggedIn = _authService.currentUser != null;
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacementNamed(isLoggedIn ? AppRoutes.home : AppRoutes.login);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              FlutterLogo(size: 96),
              SizedBox(height: 16),
              Text('Silent SOS',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Safety, silently delivered.',
                  style: TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
