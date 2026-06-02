import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_colors.dart';
import '../../core/extensions.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _nameCtrl   = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _pass2Ctrl  = TextEditingController();
  bool _loading     = false;
  bool _passHidden  = true;
  bool _pass2Hidden = true;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _pass2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.register(
        email:       _emailCtrl.text.trim(),
        password:    _passCtrl.text,
        displayName: _nameCtrl.text.trim(),
      );
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) context.showSnack(_friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('email-already-in-use'))
      return 'An account already exists with this email.';
    if (msg.contains('weak-password'))
      return 'Password is too weak.';
    if (msg.contains('invalid-email'))
      return 'Please enter a valid email.';
    return 'Registration failed. Please try again.';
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
                // Back button
                Row(children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios,
                        color: Colors.white, size: 18),
                    onPressed: () => context.go('/login'),
                  ),
                ]),

                const Text('Create Account',
                    style: TextStyle(
                      fontFamily: 'Playfair',
                      fontSize:   28,
                      fontWeight: FontWeight.w700,
                      color:      Colors.white,
                    )),
                const SizedBox(height: 6),
                Text('Join chatnotes today',
                    style: TextStyle(
                        color:    Colors.white.withValues(alpha: 0.6),
                        fontSize: 13)),
                const SizedBox(height: 28),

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
                      _field(_nameCtrl,  'Full name',
                          Icons.person_outline, false,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty)
                              return 'Name required';
                            if (v.trim().length < 2)
                              return 'Name too short';
                            return null;
                          }),
                      const SizedBox(height: 14),
                      _field(_emailCtrl, 'Email address',
                          Icons.email_outlined, false,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty)
                              return 'Email required';
                            if (!v.trim().isValidEmail)
                              return 'Invalid email';
                            return null;
                          }),
                      const SizedBox(height: 14),
                      _field(_passCtrl, 'Password',
                          Icons.lock_outline, _passHidden,
                          suffixTap: () => setState(
                              () => _passHidden = !_passHidden),
                          validator: (v) {
                            if (v == null || v.isEmpty)
                              return 'Password required';
                            if (v.length < 6)
                              return 'Min 6 characters';
                            return null;
                          }),
                      const SizedBox(height: 14),
                      _field(_pass2Ctrl, 'Confirm password',
                          Icons.lock_outline, _pass2Hidden,
                          suffixTap: () => setState(
                              () => _pass2Hidden = !_pass2Hidden),
                          validator: (v) {
                            if (v != _passCtrl.text)
                              return 'Passwords do not match';
                            return null;
                          }),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _register,
                          child: _loading
                              ? const SizedBox(
                                  height: 20, width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.burgundyDark))
                              : const Text('Create Account'),
                        ),
                      ),
                    ]),
                  ),
                ),

                const SizedBox(height: 20),

                Row(mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  Text('Already have an account? ',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 13)),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: const Text('Sign In',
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

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon,
    bool obscure, {
    TextInputType? keyboardType,
    VoidCallback? suffixTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller:    ctrl,
      obscureText:   obscure,
      keyboardType:  keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.45), fontSize: 14),
        prefixIcon: Icon(icon,
            color: Colors.white.withValues(alpha: 0.6), size: 18),
        suffixIcon: suffixTap != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white60, size: 18,
                ),
                onPressed: suffixTap,
              )
            : null,
        filled:    true,
        fillColor: Colors.white.withValues(alpha: 0.12),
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
          borderSide:
              const BorderSide(color: AppColors.gold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Colors.redAccent),
        ),
        errorStyle: const TextStyle(
            color: Colors.redAccent, fontSize: 11),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      validator: validator,
    );
  }
}