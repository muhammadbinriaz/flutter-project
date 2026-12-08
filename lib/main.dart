import 'package:flutter/material.dart';

import 'auth/auth.dart';
import 'dashboard/dashboard.dart';
import 'theme/theme.dart';

void main() {
  runApp(const LeadsApp());
}

class LeadsApp extends StatefulWidget {
  const LeadsApp({super.key});

  @override
  State<LeadsApp> createState() => _LeadsAppState();
}

class _LeadsAppState extends State<LeadsApp> {
  bool _loggedIn = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Leads MVP',
      debugShowCheckedModeBanner: true,
      theme: appTheme(),
      home: _loggedIn
          ? Dashboard(onLogout: () => setState(() => _loggedIn = false))
          : AuthScreen(onLogin: () => setState(() => _loggedIn = true)),
    );
  }
}