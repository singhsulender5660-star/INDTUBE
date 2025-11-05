import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/pages/auth_page.dart';
import 'package:myapp/pages/main_screen.dart';
import 'package:myapp/providers.dart';
import 'package:myapp/providers/theme_provider.dart';
import 'package:provider/provider.dart' as provider;

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStateChanges = ref.watch(authStateChangesProvider);
    final themeProvider = provider.Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Flutter TikTok Clone',
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.themeMode,
      home: authStateChanges.when(
        data: (User? user) {
          if (user != null) {
            return const MainScreen();
          }
          return const AuthPage();
        },
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) => Scaffold(
          body: Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
