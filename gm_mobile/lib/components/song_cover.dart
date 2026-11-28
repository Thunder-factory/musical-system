import 'package:flutter/material.dart';

class SongCover extends StatelessWidget {
  final String? imageUrl;
  final bool useAlbumCoverFallback;
  final double width;
  final double height;
  final double radius;

  const SongCover({
    super.key,
    required this.imageUrl,
    this.useAlbumCoverFallback = false,
    this.width = double.infinity,
    this.height = double.infinity,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(width: width, height: height, child: _image()),
      );

  Widget _image() {
    if (imageUrl?.startsWith('asset:') == true) {
      return Image.asset(imageUrl!.substring(6), fit: BoxFit.cover);
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(imageUrl!,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback());
    }
    return _fallback();
  }

  Widget _fallback() => useAlbumCoverFallback
      ? Image.asset('assets/Album-Cover.png', fit: BoxFit.cover)
      : Container(
          color: const Color(0xFF1E293B),
          child: const Center(
              child:
                  Icon(Icons.music_note, color: Color(0xFFD97745), size: 30)),
        );
}
