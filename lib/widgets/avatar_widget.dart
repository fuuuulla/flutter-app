import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/app_colors.dart';

class AvatarWidget extends StatelessWidget {
  final String? photoUrl;
  final String  name;
  final double  size;
  final bool    showOnline;
  final bool    isOnline;
  final Color?  backgroundColor;
  final bool    isEditable; // ✅ AJOUTÉ : Permet de basculer en mode modification
  final VoidCallback? onTap; // ✅ AJOUTÉ : L'action au clic sur l'avatar

  const AvatarWidget({
    required this.name,
    this.photoUrl,
    this.size        = 42,
    this.showOnline  = false,
    this.isOnline    = false,
    this.backgroundColor,
    this.isEditable  = false, // Par défaut, désactivé partout dans l'app
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ On entoure le tout avec un GestureDetector pour capter le clic si éditable
    return GestureDetector(
      onTap: isEditable ? onTap : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width:  size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: backgroundColor ?? _colorFromName(name),
            ),
            child: photoUrl != null && photoUrl!.isNotEmpty
                ? ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: photoUrl!,
                      fit:      BoxFit.cover,
                      width:    size,
                      height:   size,
                      placeholder: (_, __) =>
                          _initialsWidget(),
                      errorWidget: (_, __, ___) =>
                          _initialsWidget(),
                    ),
                  )
                : _initialsWidget(),
          ),
          if (showOnline)
            Positioned(
              bottom: 0,
              right:  0,
              child: Container(
                width:  size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOnline ? AppColors.success : Colors.grey.shade400,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),

          // ✅ AJOUTÉ : Petit badge appareil photo si le mode édition est actif
          if (isEditable)
            Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(
                backgroundColor: AppColors.burgundy,
                radius: size * 0.15,
                child: Icon(
                  Icons.camera_alt,
                  size: size * 0.18,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _initialsWidget() {
    final initials = _initials(name);
    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color:      Colors.white,
          fontSize:   size * 0.38,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _initials(String n) {
    final parts = n.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Color _colorFromName(String n) {
    final colors = [
      AppColors.burgundy,
      AppColors.brown,
      const Color(0xFF4A7060),
      const Color(0xFF2A4A70),
      const Color(0xFF5A2A70),
      const Color(0xFF70502A),
    ];
    final idx = n.isNotEmpty ? n.codeUnitAt(0) % colors.length : 0;
    return colors[idx];
  }
} 