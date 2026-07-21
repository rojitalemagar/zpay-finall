import 'package:flutter/material.dart';
import '../theme.dart';

class ZPayLogo extends StatelessWidget {
  const ZPayLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.18), blurRadius: 22, offset: const Offset(0, 12))],
      ),
      child: Center(
        child: Text('Z', style: TextStyle(color: Colors.white, fontSize: size * 0.56, fontWeight: FontWeight.w900)),
      ),
    );
  }
}
