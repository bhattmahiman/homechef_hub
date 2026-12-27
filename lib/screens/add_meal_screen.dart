import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:homechef_hub/widgets/photo_picker_buttons.dart';
// import 'package:homechef_hub/widgets/photo_strip.dart';

import '../models/meal.dart';

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({super.key});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final chefNameController = TextEditingController();
  final cityController = TextEditingController();
  final priceController = TextEditingController();

  bool isVeg = true;
  bool isSaving = false;
  Uint8List? selectedPhotoBytes;

  // Save meal to Firestore
  Future<void> saveMeal() async {
    if (isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final bytes = selectedPhotoBytes;

    // Check for selected image
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a meal photo"),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    // Calculate image size
    final int photoKb = (bytes.length / 1000).ceil();

    // Validate image size
    if (bytes.length > 150000) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Photo too large: $photoKb KB, limit 150 KB"),

          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // Convert selected image bytes into Base64
      final String photoBase64 = base64Encode(bytes);

      // Create meal object
      final meal = Meal(
        id: "",
        title: titleController.text.trim(),
        chefName: chefNameController.text.trim(),
        city: cityController.text.trim(),

        pricePerPlate: int.parse(priceController.text.trim()),

        isVeg: isVeg,
        isAvailable: true,

        photoBase64: photoBase64,
        photoKb: photoKb,
      );

      // Save to Firestore
      await FirebaseFirestore.instance.collection("meals").add(meal.toMap());

      debugPrint("Meal saved successfully");
      debugPrint("Image size: $photoKb KB");

      if (!mounted) return;

      Navigator.pop(context, true);
    } on FirebaseException catch (e) {
      if (!mounted) return;

      final message = e.code == "permission-denied"
          ? "Permission denied. Check Firestore rules."
          : "Unable to save meal. Please try again.";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } catch (e) {
      debugPrint("Save meal error: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong"),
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

  @override
  void dispose() {
    titleController.dispose();
    chefNameController.dispose();
    cityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  // Reusable input decoration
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
    return PopScope(
      canPop: !isSaving,

      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),

        appBar: AppBar(
          title: const Text(
            "Add Meal",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: const Color(0xFFD94005),
          foregroundColor: Colors.white,
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: CircleAvatar(
                      radius: 45,
                      backgroundColor: Color(0xFFFFE5D9),
                      child: Icon(
                        Icons.restaurant_menu_rounded,
                        size: 45,
                        color: Color(0xFFD94005),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    "Meal Details",
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    "Add a delicious homemade meal.",
                    style: TextStyle(color: Colors.grey, fontSize: 15),
                  ),

                  const SizedBox(height: 25),

                  // Meal title
                  TextFormField(
                    controller: titleController,
                    enabled: !isSaving,
                    textCapitalization: TextCapitalization.words,

                    decoration: inputDecoration(
                      "Meal Title",
                      Icons.fastfood_outlined,
                    ),

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter meal title";
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Chef name
                  TextFormField(
                    controller: chefNameController,
                    enabled: !isSaving,
                    textCapitalization: TextCapitalization.words,

                    decoration: inputDecoration(
                      "Chef Name",
                      Icons.person_outline,
                    ),

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter chef name";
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
                        return "Please enter city";
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Price
                  TextFormField(
                    controller: priceController,
                    enabled: !isSaving,
                    keyboardType: TextInputType.number,

                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],

                    decoration:
                        inputDecoration(
                          "Price per plate",
                          Icons.currency_rupee,
                        ).copyWith(
                          helperText: "Enter a whole number from ₹20 to ₹1000",
                        ),

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter price";
                      }

                      final price = int.tryParse(value.trim());

                      if (price == null) {
                        return "Price must be a whole number";
                      }

                      if (price < 20 || price > 1000) {
                        return "Price must be between ₹20 and ₹1000";
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Veg / Non-Veg Switch
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFDDDDDD)),
                    ),

                    child: SwitchListTile(
                      secondary: Icon(
                        Icons.circle,
                        color: isVeg ? Colors.green : Colors.red,
                        size: 20,
                      ),

                      title: Text(
                        isVeg ? "Vegetarian" : "Non-Vegetarian",
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),

                      subtitle: const Text("Meal Type"),

                      activeThumbColor: Colors.green,
                      inactiveThumbColor: Colors.red,

                      value: isVeg,

                      onChanged: isSaving
                          ? null
                          : (value) {
                              setState(() {
                                isVeg = value;
                              });
                            },
                    ),
                  ),

                  const SizedBox(height: 25),

                  const SizedBox(height: 25),

                  const Text(
                    "Meal Photo",

                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Take a photo or choose from gallery. Maximum 150 KB.",

                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),

                  const SizedBox(height: 15),

                  // Image Preview
                  Container(
                    height: 200,
                    width: double.infinity,

                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),

                      borderRadius: BorderRadius.circular(18),

                      border: Border.all(color: const Color(0xFFFFCCBC)),
                    ),

                    child: selectedPhotoBytes == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,

                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 60,
                                color: Color(0xFFD94005),
                              ),

                              SizedBox(height: 10),

                              Text(
                                "No photo selected",

                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          )
                        : Stack(
                            children: [
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),

                                  child: Image.memory(
                                    selectedPhotoBytes!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),

                              // Remove image button
                              Positioned(
                                top: 10,
                                right: 10,

                                child: CircleAvatar(
                                  backgroundColor: Colors.black54,

                                  child: IconButton(
                                    onPressed: isSaving
                                        ? null
                                        : () {
                                            setState(() {
                                              selectedPhotoBytes = null;
                                            });
                                          },

                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 12),

                  // Image Size Information
                  if (selectedPhotoBytes != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: selectedPhotoBytes!.length > 150000
                            ? const Color(0xFFFFEBEE)
                            : const Color(0xFFE8F5E9),

                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: Row(
                        children: [
                          Icon(
                            selectedPhotoBytes!.length > 150000
                                ? Icons.error_outline
                                : Icons.check_circle_outline,

                            color: selectedPhotoBytes!.length > 150000
                                ? Colors.red
                                : Colors.green,
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              "Image size: "
                              "${(selectedPhotoBytes!.length / 1000).ceil()} KB"
                              " / 150 KB",

                              style: TextStyle(
                                fontWeight: FontWeight.w600,

                                color: selectedPhotoBytes!.length > 150000
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 15),

                  // Camera and Gallery Buttons
                  PhotoPickerButtons(
                    maxWidth: 600,
                    imageQuality: 60,
                    enabled: !isSaving,

                    onPhotoSelected: (bytes) {
                      setState(() {
                        selectedPhotoBytes = bytes;
                      });
                    },
                  ),

                  const SizedBox(height: 25),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveMeal,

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
                              height: 25,
                              width: 25,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline),
                                SizedBox(width: 10),
                                Text(
                                  "Save Meal",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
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
