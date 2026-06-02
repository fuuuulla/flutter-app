import 'dart:typed_data'; 
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 

import '../../core/app_colors.dart';
import '../../core/extensions.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/avatar_widget.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  bool  _editing  = false;
  bool  _loading  = false;
  Uint8List? _webImage; 

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => _webImage = bytes);
    }
  }

  Future<void> _save(String uid) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    
    // Si l'UID est vide, on essaie de le récupérer directement depuis le provider
    final currentUid = uid.isNotEmpty ? uid : ref.read(currentUserProvider).asData?.value?.uid ?? '';
    if (currentUid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: User ID is empty'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      // 1. Met à jour le nom dans l'authentification
      await AuthService.instance.updateDisplayName(name);

      // 2. Upload l'avatar sur Firebase Storage si une image web a été choisie
      if (_webImage != null) {
        await UserService.instance.uploadAvatarBytes(currentUid, _webImage!);
      } else {
        // Si pas d'image, on met quand même à jour le nom dans Firestore pour tester
        await FirebaseFirestore.instance.collection('users').doc(currentUid).update({
          'displayName': name,
        });
      }

      if (mounted) {
        setState(() {
          _editing = false;
          _webImage = null; 
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully! ✅')),
        );
      }
    } catch (e) {
      print("SAVE ERROR: $e"); // ✅ Regarde ton terminal VS Code pour voir ce message si ça plante !
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final user      = userAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.burgundy, // ✅ Utilise une couleur unie ou une propriété stable à la place du flexibleSpace
        actions: [
          IconButton(
            icon:  Icon(_editing ? Icons.close : Icons.edit_outlined),
            onPressed: _editing
                ? () => setState(() {
                      _editing = false;
                      _webImage = null;
                    })
                : () {
                    _nameCtrl.text = user?.displayName ?? '';
                    setState(() => _editing = true);
                  },
          ),
          if (_editing)
            TextButton(
              onPressed: _loading ? null : () => _save(user?.uid ?? ''),
              child: const Text('Save',
                  style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: userAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(
                color: AppColors.burgundy)),
        error:   (e, _) => Center(child: Text('Error: $e')),
        data: (user) => ListView(
          children: [
            Container(
              alignment: Alignment.center,
              padding:   const EdgeInsets.symmetric(vertical: 28),
              color:     Colors.white,
              child: Column(children: [
                _webImage != null
                    ? GestureDetector(
                        onTap: _editing ? _pickImage : null,
                        child: Stack(
                          children: [
                            Container(
                              width: 104,
                              height: 104,
                              decoration: const BoxDecoration(shape: BoxShape.circle),
                              child: ClipOval(
                                child: Image.memory(_webImage!, fit: BoxFit.cover),
                              ),
                            ),
                            if (_editing)
                              const Positioned(
                                bottom: 0,
                                right: 0,
                                child: CircleAvatar(
                                  backgroundColor: AppColors.burgundy,
                                  radius: 15,
                                  child: Icon(
                                    Icons.camera_alt,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    : AvatarWidget(
                        name:       user?.displayName ?? '',
                        photoUrl:   user?.photoUrl,
                        size:       104,
                        isEditable: _editing,
                        onTap:      _pickImage,
                      ),
                const SizedBox(height: 12),
                _editing
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32),
                        child: TextField(
                          controller: _nameCtrl,
                          textAlign:  TextAlign.center,
                          style: const TextStyle(
                              fontSize:   20,
                              fontWeight: FontWeight.w600),
                          decoration: const InputDecoration(
                              hintText: 'Your name'),
                        ),
                      )
                    : Text(user?.displayName ?? '',
                        style: const TextStyle(
                            fontSize:   20,
                            fontWeight: FontWeight.w600,
                            color:      AppColors.burgundyDark)),
                const SizedBox(height: 4),
                Text(user?.email ?? '',
                    style: TextStyle(
                        color:    AppColors.brown.withOpacity(0.6), 
                        fontSize: 13)),
              ]),
            ),

            const SizedBox(height: 8),

            _InfoTile(
                icon:  Icons.email_outlined,
                label: 'Email',
                value: user?.email ?? ''),
            _InfoTile(
                icon:  Icons.circle,
                label: 'Status',
                value: user?.isOnline == true ? 'Online' : 'Offline',
                valueColor: user?.isOnline == true
                    ? AppColors.success
                    : Colors.grey),

            const SizedBox(height: 8),

            ListTile(
              leading: const Icon(Icons.settings_outlined,
                  color: AppColors.brown),
              title:   const Text('Settings'),
              trailing: const Icon(Icons.chevron_right),
              onTap:   () => context.push('/settings'),
            ),

            ListTile(
              leading: const Icon(Icons.logout,
                  color: Colors.red),
              title: const Text('Log out',
                  style: TextStyle(color: Colors.red)),
              onTap: () async {
                await AuthService.instance.logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  final Color?   valueColor;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    tileColor: Colors.white,
    leading: Icon(icon, color: AppColors.brown, size: 20),
    title: Text(label,
        style: TextStyle(
            fontSize: 12,
            color:    AppColors.brown.withOpacity(0.6))), 
    subtitle: Text(value,
        style: TextStyle(
            fontSize:   14,
            fontWeight: FontWeight.w500,
            color:      valueColor ?? AppColors.darkSurface)),
  );
}