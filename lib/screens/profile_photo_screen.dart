import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../widgets/photo_picker_buttons.dart';

class ProfilePhotoScreen extends StatefulWidget {
  const ProfilePhotoScreen({super.key});

  @override
  State<ProfilePhotoScreen> createState() => _ProfilePhotoScreenState();
}

class _ProfilePhotoScreenState extends State<ProfilePhotoScreen> {
  Uint8List? profilePhoto;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,

        centerTitle: true,

        title: const Text(
          "Profile Photo",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(24),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  // Profile Photo
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),

                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          border: Border.all(
                            color: const Color(0xFFD94005),
                            width: 2,
                          ),
                        ),

                        child: CircleAvatar(
                          radius: 60,

                          backgroundColor: const Color(0xFFFFE5D9),

                          backgroundImage: profilePhoto != null
                              ? MemoryImage(profilePhoto!)
                              : null,

                          child: profilePhoto == null
                              ? const Icon(
                                  Icons.person_outline,
                                  size: 65,
                                  color: Color(0xFFD94005),
                                )
                              : null,
                        ),
                      ),

                      Positioned(
                        right: 0,
                        bottom: 0,

                        child: Container(
                          padding: const EdgeInsets.all(9),

                          decoration: BoxDecoration(
                            color: const Color(0xFFD94005),
                            shape: BoxShape.circle,

                            border: Border.all(color: Colors.white, width: 3),
                          ),

                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Your Profile Photo",

                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Choose a picture from your gallery "
                    "or take a new photo.",

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Image Size
                  if (profilePhoto != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),

                      margin: const EdgeInsets.only(bottom: 20),

                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Text(
                        "Photo selected • "
                        "${(profilePhoto!.length / 1000).ceil()} KB",

                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  // Camera and Gallery
                  PhotoPickerButtons(
                    maxWidth: 400,
                    imageQuality: 70,
                    isProfile: true,

                    onPhotoSelected: (bytes) {
                      setState(() {
                        profilePhoto = bytes;
                      });
                    },
                  ),

                  // Remove Photo
                  if (profilePhoto != null)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          profilePhoto = null;
                        });
                      },

                      icon: const Icon(Icons.delete_outline, color: Colors.red),

                      label: const Text(
                        "Remove photo",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
