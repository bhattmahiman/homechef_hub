import 'dart:convert';

import 'package:provider/provider.dart';
import '../providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:homechef_hub/models/chef.dart';
import 'package:homechef_hub/screens/add_chef_screen.dart';
import 'package:homechef_hub/screens/cloud_plan_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChefListScreen extends StatefulWidget {
  final bool isFirebaseConnected;

  const ChefListScreen({super.key, required this.isFirebaseConnected});

  @override
  State<ChefListScreen> createState() => _ChefListScreenState();
}

class _ChefListScreenState extends State<ChefListScreen> {
  @override
  void initState() {
    super.initState();

    loadChefs();

    if (!widget.isFirebaseConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.cloud_off_outlined, color: Colors.white),

                SizedBox(width: 12),

                Expanded(
                  child: Text(
                    "Firebase not connected - working offline",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),

            margin: const EdgeInsets.all(16),
          ),
        );
      });
    }
  }

  List<Chef> chefs = [
    Chef(
      name: "Anita Kitchen",
      city: "Ahmedabad",
      dish: "Gujarati Thali",
      price: 150,
    ),
    Chef(name: "Priya Foods", city: "Surat", dish: "Surti Undhiyu", price: 180),
    Chef(
      name: "Kavita Kitchen",
      city: "Vadodara",
      dish: "Paneer Butter Masala",
      price: 220,
    ),
    Chef(
      name: "Riya's Kitchen",
      city: "Rajkot",
      dish: "Kathiyawadi Thali",
      price: 200,
    ),
    Chef(
      name: "Neha Foods",
      city: "Gandhinagar",
      dish: "Veg Biryani",
      price: 160,
    ),
  ];

  bool isLoading = true;

  Future<void> addChef() async {
    final newChef = await Navigator.push<Chef>(
      context,
      MaterialPageRoute(builder: (context) => const AddChefScreen()),
    );

    if (newChef != null && mounted) {
      setState(() {
        chefs.add(newChef);
      });

      try {
        await saveChefs();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Chef added successfully"),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        setState(() {
          chefs.remove(newChef);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to save chef"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> saveChefs() async {
    final prefs = await SharedPreferences.getInstance();

    List<Map<String, dynamic>> chefList = chefs
        .map((chef) => chef.toMap())
        .toList();

    String jsonString = jsonEncode(chefList);

    final saved = await prefs.setString("chefs", jsonString);

    if (!saved) {
      throw Exception("Failed to save chefs");
    }

    debugPrint("Chefs saved successfully");
  }

  Future<void> loadChefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String? jsonString = prefs.getString("chefs");

      if (jsonString != null) {
        List<dynamic> chefList = jsonDecode(jsonString);

        final savedChefs = chefList.map((item) {
          return Chef.fromMap(item as Map<String, dynamic>);
        }).toList();

        if (!mounted) return;

        setState(() {
          chefs = savedChefs;
        });

        debugPrint("Chefs loaded successfully");
      } else {
        // Save the five default chefs on first launch
        await saveChefs();
      }
    } catch (e) {
      debugPrint("Error loading chefs: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unable to load saved chefs")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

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
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    final String userEmail = widget.isFirebaseConnected
        ? session.user?.email ?? "Guest"
        : "Offline Mode";
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,
        toolbarHeight: 75,

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "HomeChef Hub",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            Text(
              userEmail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),

        actions: [
          // Cloud Plan
          IconButton(
            tooltip: "Cloud Plan",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CloudPlanScreen(),
                ),
              );
            },
            icon: const Icon(Icons.cloud_outlined),
          ),

          // Firebase Status
          IconButton(
            tooltip: "Firebase Status",
            onPressed: () {
              Navigator.pushNamed(context, "/firebase-status");
            },
            icon: const Icon(Icons.local_fire_department_outlined),
          ),

          // Logout
          if (widget.isFirebaseConnected)
            IconButton(
              tooltip: "Logout",
              onPressed: logout,
              icon: const Icon(Icons.logout_rounded),
            ),

          const SizedBox(width: 5),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD94005)),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFCC80)),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.phone_android,
                          color: Color(0xFFE65100),
                          size: 20,
                        ),

                        SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            "Saved on this phone only",
                            style: TextStyle(
                              color: Color(0xFFE65100),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    "Discover Home Chefs",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "${chefs.length} home chefs available",
                    style: const TextStyle(color: Colors.grey, fontSize: 15),
                  ),

                  const SizedBox(height: 16),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: chefs.length,
                      itemBuilder: (context, index) {
                        final chef = chefs[index];

                        return Card(
                          color: Colors.white,
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Color(0xFFFFE5D9),
                                  child: Icon(
                                    Icons.restaurant,
                                    color: Color(0xFFD94005),
                                    size: 30,
                                  ),
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        chef.name,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            size: 16,
                                            color: Colors.grey,
                                          ),

                                          const SizedBox(width: 4),

                                          Expanded(
                                            child: Text(
                                              chef.city,
                                              style: const TextStyle(
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 8),

                                      Text(
                                        chef.dish,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      Text(
                                        "₹${chef.price.toStringAsFixed(2)} / plate",
                                        style: const TextStyle(
                                          color: Color(0xFFD94005),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: isLoading ? null : addChef,
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("Add Chef"),
      ),
    );
  }
}
