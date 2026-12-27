import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

class MealPhoto extends StatefulWidget {
  final String? photoBase64;
  final bool isAvailable;

  const MealPhoto({
    super.key,
    required this.photoBase64,
    required this.isAvailable,
  });

  @override
  State<MealPhoto> createState() => _MealPhotoState();
}

class _MealPhotoState extends State<MealPhoto> {
  Uint8List? imageBytes;

  @override
  void initState() {
    super.initState();
    decodePhoto();
  }

  @override
  void didUpdateWidget(covariant MealPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.photoBase64 != widget.photoBase64) {
      decodePhoto();
    }
  }

  void decodePhoto() {
    final photo = widget.photoBase64;

    if (photo == null || photo.isEmpty) {
      imageBytes = null;
      return;
    }

    try {
      imageBytes = base64Decode(photo);
    } on FormatException {
      imageBytes = null;
    }
  }

  Widget defaultPhoto() {
    return Container(
      height: 56,
      width: 56,

      decoration: BoxDecoration(
        color: widget.isAvailable
            ? const Color(0xFFFFE5D9)
            : Colors.grey.shade300,

        borderRadius: BorderRadius.circular(12),
      ),

      child: Icon(
        Icons.restaurant_menu_rounded,

        color: widget.isAvailable ? const Color(0xFFD94005) : Colors.grey,

        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageBytes == null) {
      return defaultPhoto();
    }

    return Opacity(
      opacity: widget.isAvailable ? 1.0 : 0.45,

      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),

        child: Image.memory(
          imageBytes!,

          height: 56,
          width: 56,
          fit: BoxFit.cover,

          errorBuilder: (context, error, stackTrace) {
            return defaultPhoto();
          },
        ),
      ),
    );
  }
}
