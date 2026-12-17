import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import 'doctors_screen.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget{
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _authenticate({required bool isRegister}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = ServiceScope
          .of(context)
          .auth;

      if (isRegister) {
        await auth.register(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        await auth.signIn(
          _emailController.text.trim(),
          _passwordController.text,
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DoctorsScreen(),
        ),
      );
    } catch (e) {
      if(!mounted) return;

      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if(mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildTheme(),
      child: Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.local_hospital,
                  size: 75,
                  color: Color(0xFF00897B),
                ),
                const SizedBox(height: 12),
                const Text(
                  'MediBook',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00897B),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Student ID: 22P0259',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 32),

                TextField(
                  key: K.email,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  key: K.password,
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 16),

                if (_errorMessage != null) ...[
                  Text(
                    _errorMessage!,
                    key: K.loginError,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                ],

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    key: K.signIn,
                    onPressed: _isLoading
                      ?null
                      : () => _authenticate(isRegister: false),
                    child: _isLoading
                      ? const CircularProgressIndicator(
                      color: Colors.white,
                        )
                      : const Text('Sign in'),

                  ),
                ),

                const SizedBox(height: 12),

                  SizedBox(
                  width: double.infinity,
                  height: 48,
                    child: OutlinedButton(
                      key: K.register,
                      onPressed: _isLoading
                          ? null
                          : () => _authenticate(isRegister: true),
                      child: const Text('Create Account'),
                    ),
              ),
            ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}