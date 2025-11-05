import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/pages/signup_page.dart';
import 'package:myapp/providers.dart';
import 'package:myapp/utils/error_handler.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent, // Show background texture
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  'Welcome Back',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sign in to continue your journey',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onBackground.withOpacity(0.7)),
              ),
              const SizedBox(height: 48),
              Semantics(
                textField: true,
                label: 'Email address',
                child: TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                textField: true,
                label: 'Password',
                child: TextField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                ),
              ),
              const SizedBox(height: 32),
              Semantics(
                button: true,
                label: 'Sign In with email and password',
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        await ref
                            .read(authServiceProvider)
                            .signInWithEmailAndPassword(
                              emailController.text,
                              passwordController.text,
                            );
                      } catch (e) {
                        AuthExceptionHandler.showAuthErrorDialog(context, e);
                      }
                    },
                    child: const Text('Sign In'),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text('OR'),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 24),
              Semantics(
                button: true,
                label: 'Sign in with your Google account',
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const FaIcon(FontAwesomeIcons.google, size: 20),
                    onPressed: () async {
                      try {
                        await ref.read(authServiceProvider).signInWithGoogle();
                      } catch (e) {
                        AuthExceptionHandler.showAuthErrorDialog(context, e);
                      }
                    },
                    label: const Text('Sign in with Google'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.secondary,
                      foregroundColor: theme.colorScheme.onSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Semantics(
                button: true,
                label: 'Navigate to the sign up page',
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SignUpPage()),
                    );
                  },
                  child: Text(
                    'Don\'t have an account? Sign Up',
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
