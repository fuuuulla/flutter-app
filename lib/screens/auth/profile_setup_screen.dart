import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_colors.dart';
import '../../core/extensions.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/avatar_widget.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState
    extends ConsumerState<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
  File?  _image;
  bool   _loading = false;

  Future<void> _pickImage() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  
  Future<void> _save() async {
  final name = _nameCtrl.text.trim();
  if (name.isEmpty) {
    context.showSnack('Please enter your name', error: true);
    return;
  }
  setState(() => _loading = true);
  try {
    final uid = AuthService.instance.currentUid;
    await AuthService.instance.updateDisplayName(name);

    // ✅ uploadAvatarFile au lieu de uploadAvatar
    if (_image != null) {
      await UserService.instance.uploadAvatarFile(uid, _image!);
    }

    if (mounted) context.go('/');
  } catch (e) {
    if (mounted) context.showSnack('$e', error: true);
  } finally {
    if (mounted) setState(() => _loading = false);
  }
}

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).asData?.value;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title:      const Text('Set Up Profile'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 24),

          // Avatar picker
          GestureDetector(
            onTap: _pickImage,
            child: Stack(children: [
              _image != null
                  ? CircleAvatar(
                      radius: 52,
                      backgroundImage: FileImage(_image!),
                    )
                  : AvatarWidget(
                      name:     _nameCtrl.text.isNotEmpty
                          ? _nameCtrl.text
                          : (user?.displayName ?? 'U'),
                      photoUrl: user?.photoUrl,
                      size:     104,
                    ),
              Positioned(
                bottom: 0, right: 0,
                child: Container(
                  width: 32, height: 32,
                  decoration: const BoxDecoration(
                    color:  AppColors.burgundy,
                    shape:  BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt,
                      color: Colors.white, size: 16),
                ),
              ),
            ]),
          ),

          const SizedBox(height: 8),
          Text('Tap to add photo',
              style: TextStyle(
                  color:    AppColors.brown.withValues(alpha: 0.6),
                  fontSize: 12)),

          const SizedBox(height: 32),

          TextField(
            controller:         _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText:  'Your name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            onChanged: (_) => setState(() {}),
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.burgundyDark))
                  : const Text('Continue'),
            ),
          ),

          const SizedBox(height: 12),

          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('Skip for now'),
          ),
        ]),
      ),
    );
  }
}