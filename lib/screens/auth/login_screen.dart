import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_colors.dart';
import '../../services/auth_service.dart';
import '../../core/extensions.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _loading    = false;
  bool _passHidden = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.login(
        email:    _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) context.showSnack(_friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _googleLogin() async {
    setState(() => _loading = true);
    try {
      await AuthService.instance.signInWithGoogle();
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) context.showSnack(_friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('user-not-found'))     return 'No account found with this email.';
    if (msg.contains('wrong-password'))     return 'Incorrect password.';
    if (msg.contains('invalid-email'))      return 'Please enter a valid email.';
    if (msg.contains('too-many-requests'))  return 'Too many attempts. Try later.';
    if (msg.contains('cancelled'))         return 'Sign-in cancelled.';
    return 'Sign-in failed. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: 28, vertical: 24),
              child: Column(children: [
                // Logo
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color:        Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: const Center(
                    child: Text('📄',
                        style: TextStyle(
                            fontSize: 34, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 16),

                const Text('chatnotes',
                    style: TextStyle(
                      fontFamily: 'Playfair',
                      fontSize:   32,
                      fontWeight: FontWeight.w700,
                      color:      Colors.white,
                    )),
                const SizedBox(height: 4),
                Text('Connect · Organize · Remember',
                    style: TextStyle(
                      fontSize: 13,
                      color:    Colors.white.withValues(alpha: 0.65),
                      letterSpacing: 0.5,
                    )),
                const SizedBox(height: 36),

                // Form card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color:        Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(children: [
                      // Email
                      TextFormField(
                        controller:    _emailCtrl,
                        keyboardType:  TextInputType.emailAddress,
                        style:         const TextStyle(
                            color: Colors.white, fontSize: 14),
                        decoration: _inputDecoration('Email address',
                            Icons.email_outlined),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Email required';
                          if (!v.trim().isValidEmail)
                            return 'Invalid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Password
                      TextFormField(
                        controller:  _passCtrl,
                        obscureText: _passHidden,
                        style:       const TextStyle(
                            color: Colors.white, fontSize: 14),
                        decoration: _inputDecoration(
                            'Password', Icons.lock_outline,
                            suffix: IconButton(
                              icon: Icon(
                                _passHidden
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Colors.white60,
                                size: 18,
                              ),
                              onPressed: () => setState(
                                  () => _passHidden = !_passHidden),
                            )),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'Password required';
                          if (v.length < 6)
                            return 'Min 6 characters';
                          return null;
                        },
                      ),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => _showForgotPassword(),
                          child: Text('Forgot password?',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 12)),
                        ),
                      ),

                      // Sign in button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _login,
                          child: _loading
                              ? const SizedBox(
                                  height: 20, width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.burgundyDark))
                              : const Text('Sign In'),
                        ),
                      ),
                    ]),
                  ),
                ),

                const SizedBox(height: 16),

                // Divider
                Row(children: [
                  Expanded(child: Divider(
                      color: Colors.white.withValues(alpha: 0.3))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('OR',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 12)),
                  ),
                  Expanded(child: Divider(
                      color: Colors.white.withValues(alpha: 0.3))),
                ]),

                const SizedBox(height: 16),

                // Google button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : _googleLogin,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.4)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Text('G',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    label: const Text('Continue with Google'),
                  ),
                ),

                const SizedBox(height: 20),

                // Register link
                Row(mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  Text("Don't have an account? ",
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 13)),
                  GestureDetector(
                    onTap: () => context.go('/register'),
                    child: const Text('Register',
                        style: TextStyle(
                          color:      Colors.white,
                          fontSize:   13,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                        )),
                  ),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      String hint, IconData icon,
      {Widget? suffix}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.45), fontSize: 14),
        prefixIcon: Icon(icon,
            color: Colors.white.withValues(alpha: 0.6), size: 18),
        suffixIcon: suffix,
        filled:      true,
        fillColor:   Colors.white.withValues(alpha: 0.12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: Colors.white.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: Colors.white.withValues(alpha: 0.25)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
              color: AppColors.gold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        errorStyle: const TextStyle(
            color: Colors.redAccent, fontSize: 11),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );

  void _showForgotPassword() {
    final emailCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset password'),
        content: TextField(
          controller: emailCtrl,
          decoration:
              const InputDecoration(hintText: 'Enter your email'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await AuthService.instance
                    .sendPasswordReset(emailCtrl.text.trim());
                if (mounted) {
                  context.showSnack('Reset email sent!');
                }
              } catch (e) {
                if (mounted) context.showSnack('Failed: $e', error: true);
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }
}