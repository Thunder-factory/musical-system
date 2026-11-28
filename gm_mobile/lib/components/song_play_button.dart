import 'package:flutter/material.dart';

class SongPlayButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isPlaying;
  final bool isLoading;
  final double size;
  final Color backgroundColor;
  final Color iconColor;

  const SongPlayButton({
    super.key,
    required this.onPressed,
    required this.isPlaying,
    this.isLoading = false,
    this.size = 38,
    this.backgroundColor = const Color(0xFFD97745),
    this.iconColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        tooltip: isPlaying ? 'Pausar' : 'Reproducir',
        icon: Icon(
          isLoading
              ? Icons.hourglass_empty
              : isPlaying
                  ? Icons.pause
                  : Icons.play_arrow,
          size: size * .52,
        ),
        color: iconColor,
        style: IconButton.styleFrom(
          backgroundColor: backgroundColor,
          fixedSize: Size(size, size),
          padding: EdgeInsets.zero,
        ),
      );
}
