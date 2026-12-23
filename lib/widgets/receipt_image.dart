import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ReceiptImage extends StatelessWidget {
  const ReceiptImage({super.key, required this.path, this.fit = BoxFit.cover, this.iconSize = 40});
  final String? path;
  final BoxFit fit;
  final double iconSize;

  Widget _placeholder(IconData icon) =>
      Center(child: Icon(icon, size: iconSize, color: AppColors.grey));

  @override
  Widget build(BuildContext context) {
    final f = path;
    if (f == null) return _placeholder(Icons.image_not_supported_outlined);
    return Image.file(
      File(f),
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(Icons.broken_image_outlined),
    );
  }
}
