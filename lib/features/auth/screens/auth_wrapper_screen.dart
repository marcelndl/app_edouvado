import 'package:flutter/material.dart';

import 'package:edouavodo/features/auth/screens/login_screen.dart';
import 'package:edouavodo/features/auth/presentation/pages/signup_page.dart';

class AuthWrapperScreen extends StatefulWidget {
  final String initialLocation;

  const AuthWrapperScreen({super.key, required this.initialLocation});

  @override
  State<AuthWrapperScreen> createState() => _AuthWrapperScreenState();
}

class _AuthWrapperScreenState extends State<AuthWrapperScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.initialLocation == '/login' ? 0 : 1,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        children: const [
          LoginScreen(),
          SignUpPage(),
        ],
      ),
    );
  }
}
