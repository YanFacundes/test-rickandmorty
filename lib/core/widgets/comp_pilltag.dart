import 'package:flutter/material.dart';

class PillTag extends StatelessWidget {
  final String? label;
  final VoidCallback? onTap;
  final Widget? icon;

  const PillTag({
    super.key,
    this.label,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: Colors.white.withOpacity(0.30), // contorno claro suave
            width: 1,
          ),
          color: Colors.white.withOpacity(0.05), // fundo translúcido
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            if(label != null)
            Text(
              label!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),

            if(icon != null)
            icon!,

          ],
        ),
      ),
    );
  }
}
