import 'package:flutter/material.dart';
import '../models/chef.dart';

class AddChefScreen extends StatefulWidget {
  const AddChefScreen({super.key});

  @override
  State<AddChefScreen> createState() => _AddChefScreenState();
}

class _AddChefScreenState extends State<AddChefScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();

  final TextEditingController cityController = TextEditingController();

  final TextEditingController dishController = TextEditingController();

  final TextEditingController priceController = TextEditingController();

  void saveChef() {
    if (_formKey.currentState!.validate()) {
      Chef chef = Chef(
        name: nameController.text.trim(),
        city: cityController.text.trim(),
        dish: dishController.text.trim(),
        price: double.parse(priceController.text.trim()),
      );

      Navigator.pop(context, chef);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    cityController.dispose();
    dishController.dispose();
    priceController.dispose();
    super.dispose();
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Chef"),
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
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
                    Icons.restaurant_menu,
                    size: 45,
                    color: Color(0xFFD94005),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                "Chef Details",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              // Chef Name
              TextFormField(
                controller: nameController,
                decoration: inputDecoration("Chef Name", Icons.person_outline),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter chef name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // City
              TextFormField(
                controller: cityController,
                decoration: inputDecoration("City", Icons.location_city),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter city";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Signature Dish
              TextFormField(
                controller: dishController,
                decoration: inputDecoration("Signature Dish", Icons.restaurant),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter dish name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Price
              TextFormField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: inputDecoration(
                  "Price per plate",
                  Icons.currency_rupee,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter price";
                  }

                  final price = double.tryParse(value.trim());

                  if (price == null || !price.isFinite || price <= 0) {
                    return "Please enter a valid price";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 25),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: saveChef,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text(
                    "Save Chef",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD94005),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
