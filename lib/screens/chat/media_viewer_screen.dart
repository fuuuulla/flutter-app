import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import '../../core/app_colors.dart';

class MediaViewerScreen extends StatelessWidget {
  final String url;
  final bool   isImage;
  final String fileName;

  const MediaViewerScreen({
    required this.url,
    required this.isImage,
    required this.fileName,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation:       0,
        title: Text(fileName,
            style: const TextStyle(
                fontSize: 14, color: Colors.white70)),
        actions: [
          IconButton(
            icon:    const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: isImage
          ? PhotoView(
              imageProvider:
                  CachedNetworkImageProvider(url),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2.5,
              backgroundDecoration:
                  const BoxDecoration(color: Colors.black),
              loadingBuilder: (_, __) => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.gold)),
              errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.broken_image,
                      color: Colors.white54, size: 48)),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.insert_drive_file,
                      color: Colors.white54, size: 72),
                  const SizedBox(height: 16),
                  Text(fileName,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(url,
                      style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      // TODO: download file using url_launcher
                    },
                    icon:  const Icon(Icons.download),
                    label: const Text('Download'),
                  ),
                ],
              ),
            ),
    );
  }
}