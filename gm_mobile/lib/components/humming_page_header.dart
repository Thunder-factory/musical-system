import 'package:flutter/material.dart';

class HummingPageHeader extends StatelessWidget {
  const HummingPageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 18),
      child: Text(
        'Convierte un tarareo en una melodía',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
