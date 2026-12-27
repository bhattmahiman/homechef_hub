import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../widgets/photo_picker_buttons.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final cityController = TextEditingController();

  String email = "";
  String role = "Customer";

  bool isLoading = true;
  bool isSaving = false;
  bool profileExists = false;

  String? errorMessage;
  Uint8List? profilePhoto;

  @override
  void initState() {
    super.initState();

    loadProfile();
  }

  // Load profile from Firestore
  Future<void> loadProfile() async {
    final user = context.read<SessionProvider>().user;

    if (user == null) {
      setState(() {
        isLoading = false;
        errorMessage = "No user is signed in.";
      });

      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final document = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (!mounted) return;

      final data = document.data();

      setState(() {
        profileExists = document.exists;

        nameController.text = data?["name"] as String? ?? "";

        cityController.text = data?["city"] as String? ?? "";

        email = data?["email"] as String? ?? user.email ?? "";

        role = data?["role"] as String? ?? "Customer";

        String photoBase64 = data?["photoBase64"] ?? "";

        if (photoBase64.isNotEmpty) {
          try {
            profilePhoto = base64Decode(photoBase64);
          } catch (e) {
            profilePhoto = null;
          }
        } else {
          profilePhoto = null;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = "Unable to load profile.";
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Save profile changes
  Future<void> saveProfile() async {
    if (isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final user = context.read<SessionProvider>().user;

    if (user == null) return;

    setState(() {
      isSaving = true;
    });

    try {
      final document = FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid);

      if (profileExists) {
        // Update existing profile
        await document.update({
          "name": nameController.text.trim(),
          "city": cityController.text.trim(),
          if (profilePhoto != null) "photoBase64": base64Encode(profilePhoto!),
        });
      } else {
        // Create missing profile for older accounts
        await document.set({
          "name": nameController.text.trim(),
          "email": user.email,
          "city": cityController.text.trim(),
          "role": role,
          "createdAt": FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      setState(() {
        profileExists = true;
      });

      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile updated successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == "permission-denied"
                ? "Permission denied. Check Firestore rules."
                : "Unable to update profile.",
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // Logout using Provider
  Future<void> logout() async {
    final session = context.read<SessionProvider>();

    final success = await session.logout();

    if (!mounted) return;

    if (success) {
      Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(session.errorMessage ?? "Unable to logout"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    cityController.dispose();

    super.dispose();
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),

      filled: true,
      fillColor: Colors.white,

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),

        borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),

        borderSide: const BorderSide(color: Color(0xFFD94005), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,

        title: const Text(
          "My Profile",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        centerTitle: true,
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD94005)),
            )
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),

                  const SizedBox(height: 15),

                  Text(errorMessage!),

                  const SizedBox(height: 15),

                  ElevatedButton.icon(
                    onPressed: loadProfile,
                    icon: const Icon(Icons.refresh),
                    label: const Text("Try again"),
                  ),

                  TextButton(
                    onPressed: session.isLoading ? null : logout,
                    child: const Text("Logout"),
                  ),
                ],
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      // Profile Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),

                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF7043), Color(0xFFD94005)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),

                          borderRadius: BorderRadius.circular(24),
                        ),

                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 45,
                              backgroundColor: Colors.orange.shade100,
                              backgroundImage: profilePhoto != null
                                  ? MemoryImage(profilePhoto!)
                                  : null,
                              child: profilePhoto == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Colors.deepOrange,
                                    )
                                  : null,
                            ),

                            const SizedBox(height: 12),

                            PhotoPickerButtons(
                              maxWidth: 300,
                              imageQuality: 60,
                              isProfile: false,
                              enabled: !isSaving,
                              onPhotoSelected: (Uint8List bytes) {
                                if (!mounted) return;

                                if (bytes.lengthInBytes > 100000) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Image is too large. Select an image under 100000 bytes.",
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }

                                setState(() {
                                  profilePhoto = bytes;
                                });
                              },
                            ),

                            const SizedBox(height: 15),

                            Text(
                              nameController.text.isEmpty
                                  ? "HomeChef User"
                                  : nameController.text,

                              textAlign: TextAlign.center,

                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              email,
                              textAlign: TextAlign.center,

                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                              ),
                            ),

                            const SizedBox(height: 15),

                            Chip(
                              avatar: Icon(
                                role == "Chef"
                                    ? Icons.restaurant_menu
                                    : Icons.person_outline,

                                color: const Color(0xFFD94005),
                              ),

                              label: Text(
                                role,
                                style: const TextStyle(
                                  color: Color(0xFFD94005),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              backgroundColor: Colors.white,
                              side: BorderSide.none,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        "Personal Information",

                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Name
                      TextFormField(
                        controller: nameController,
                        enabled: !isSaving,

                        textCapitalization: TextCapitalization.words,

                        decoration: inputDecoration(
                          "Full Name",
                          Icons.person_outline,
                        ),

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please enter your name";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      // City
                      TextFormField(
                        controller: cityController,
                        enabled: !isSaving,

                        textCapitalization: TextCapitalization.words,

                        decoration: inputDecoration(
                          "City",
                          Icons.location_on_outlined,
                        ),

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please enter your city";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      // Read-only email
                      TextFormField(
                        initialValue: email,
                        readOnly: true,

                        decoration: inputDecoration(
                          "Email Address",
                          Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Read-only role
                      TextFormField(
                        initialValue: role,
                        readOnly: true,

                        decoration: inputDecoration(
                          "Role",
                          Icons.badge_outlined,
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Save Changes
                      SizedBox(
                        width: double.infinity,
                        height: 55,

                        child: ElevatedButton(
                          onPressed: isSaving || session.isLoading
                              ? null
                              : saveProfile,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD94005),

                            foregroundColor: Colors.white,

                            disabledBackgroundColor: const Color(0xFFD94005),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),

                          child: isSaving
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,

                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  "Save Changes",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Logout Button
                      SizedBox(
                        width: double.infinity,
                        height: 55,

                        child: OutlinedButton.icon(
                          onPressed: isSaving || session.isLoading
                              ? null
                              : logout,

                          icon: const Icon(Icons.logout),

                          label: const Text(
                            "Logout",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,

                            side: const BorderSide(color: Colors.red),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
