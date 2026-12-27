import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../utils/camera_permission.dart';

class PhotoPickerButtons extends StatefulWidget {
  final double maxWidth;
  final int imageQuality;
  final ValueChanged<Uint8List> onPhotoSelected;
  final bool isProfile;
  final bool enabled;

  const PhotoPickerButtons({
    super.key,
    required this.maxWidth,
    required this.imageQuality,
    required this.onPhotoSelected,
    this.isProfile = false,
    this.enabled = true,
  });

  @override
  State<PhotoPickerButtons> createState() => _PhotoPickerButtonsState();
}

class _PhotoPickerButtonsState extends State<PhotoPickerButtons> {
  final ImagePicker picker = ImagePicker();

  bool isPicking = false;

  Future<void> pickPhoto(ImageSource source) async {
    if (isPicking || !widget.enabled) return;

    setState(() {
      isPicking = true;
    });

    try {
      // Request permission only for camera
      if (source == ImageSource.camera) {
        final permissionGranted = await ensureCameraPermission(context);

        if (!permissionGranted || !mounted) {
          return;
        }
      }

      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: widget.maxWidth,
        imageQuality: widget.imageQuality,
      );

      // User cancelled selection
      if (image == null) return;

      final Uint8List bytes = await image.readAsBytes();

      if (!mounted) return;

      widget.onPhotoSelected(bytes);
    } catch (e) {
      debugPrint("Image picker error: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to select photo. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPicking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool disabled = isPicking || !widget.enabled;

    return Column(
      children: [
        if (isPicking)
          const Padding(
            padding: EdgeInsets.only(bottom: 15),
            child: CircularProgressIndicator(color: Color(0xFFD94005)),
          ),

        if (widget.isProfile) ...[
          // Profile Gallery Button
          SizedBox(
            width: double.infinity,
            height: 55,

            child: ElevatedButton.icon(
              onPressed: disabled ? null : () => pickPhoto(ImageSource.gallery),

              icon: const Icon(Icons.photo_library_outlined),

              label: const Text(
                "Choose from gallery",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD94005),
                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),

          // Profile Camera Button
          SizedBox(
            width: double.infinity,
            height: 55,

            child: OutlinedButton.icon(
              onPressed: disabled ? null : () => pickPhoto(ImageSource.camera),

              icon: const Icon(Icons.camera_alt_outlined),

              label: const Text(
                "Take photo",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFD94005),

                side: const BorderSide(color: Color(0xFFD94005)),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ] else ...[
          // Meal Camera and Gallery Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,

                  child: ElevatedButton.icon(
                    onPressed: disabled
                        ? null
                        : () => pickPhoto(ImageSource.camera),

                    icon: const Icon(Icons.camera_alt_outlined),

                    label: const Text("Camera"),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD94005),
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: SizedBox(
                  height: 52,

                  child: OutlinedButton.icon(
                    onPressed: disabled
                        ? null
                        : () => pickPhoto(ImageSource.gallery),

                    icon: const Icon(Icons.photo_outlined, color: Colors.white),

                    label: const Text(
                      "Gallery",
                      style: TextStyle(color: Colors.white),
                    ),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFD94005),

                      side: const BorderSide(color: Color(0xFFFFFFFF)),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
