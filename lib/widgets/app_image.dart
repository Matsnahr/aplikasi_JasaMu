import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const AppImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return _buildErrorWidget();
    }

    Widget imageWidget;
    if (kIsWeb || path.startsWith('http') || path.startsWith('blob:')) {
      imageWidget = Image.network(
        path,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (ctx, err, stack) => _buildErrorWidget(),
      );
    } else {
      imageWidget = Image.file(
        File(path),
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (ctx, err, stack) => _buildErrorWidget(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }
    return imageWidget;
  }

  Widget _buildErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image_not_supported_rounded, color: Colors.grey, size: 28),
      ),
    );
  }
}
