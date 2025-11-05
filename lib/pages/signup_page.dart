import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/pages/login_page.dart';
import 'package:myapp/providers.dart';
import 'package:myapp/utils/error_handler.dart';

class SignUpPage extends ConsumerWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayNameController = TextEditingController();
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
                  'Create Account',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start your journey with us today',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: theme.colorScheme.onBackground.withOpacity(0.7)),
              ),
              const SizedBox(height: 48),
              Semantics(
                textField: true,
                label: 'Display Name',
                child: TextField(
                  controller: displayNameController,
                  decoration: const InputDecoration(labelText: 'Display Name'),
                ),
              ),
              const SizedBox(height: 16),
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
                label: 'Register a new account',
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        await ref.read(authServiceProvider).registerWithEmailAndPassword(
                              emailController.text,
                              passwordController.text,
                              displayNameController.text,
                            );
                        // Pop the sign up page on success
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        AuthExceptionHandler.showAuthErrorDialog(context, e);
                      }
                    },
                    child: const Text('Register'),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Semantics(
                button: true,
                label: 'Navigate back to the sign in page',
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                    );
                  },
                  child: Text(
                    'Already have an account? Sign In',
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
