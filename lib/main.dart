import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth.dart';
import 'dashboard/dashboard.dart';
import 'theme/theme.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final configured = _supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty;
  if (configured) {
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabaseAnonKey,
    );
  }
  runApp(LeadsApp(isConfigured: configured));
}

class LeadsApp extends StatelessWidget {
  const LeadsApp({super.key, required this.isConfigured});

  final bool isConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Leads MVP',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: isConfigured ? const _AuthGate() : const _SupabaseSetupScreen(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? auth.currentSession;
        if (session == null) return const AuthScreen();
        final metadataName = session.user.userMetadata?['full_name'];
        return Dashboard(
          displayName: metadataName is String ? metadataName.trim() : '',
          email: session.user.email ?? '',
          onLogout: auth.signOut,
        );
      },
    );
  }
}

class _SupabaseSetupScreen extends StatelessWidget {
  const _SupabaseSetupScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connect your Supabase project',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Run the app with your project URL and publishable key. '
                  'These values configure the client; never put the Groq key here.',
                ),
                const SizedBox(height: 16),
                const SelectableText(
                  'flutter run -d chrome '
                  '--dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co '
                  '--dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
