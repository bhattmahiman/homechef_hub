import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/meal.dart';

class MealListScreen extends StatefulWidget {
  const MealListScreen({super.key});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  List<Meal> meals = [];

  bool isLoading = true;
  bool vegOnly = false;

  String? errorMessage;

  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    fetchMeals();
  }

  // Fetch meals from Firestore
  Future<void> fetchMeals() async {
    final requestId = ++_requestId;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection(
        "meals",
      );

      // Task 3 - Firestore vegetarian filter
      if (vegOnly) {
        query = query.where("isVeg", isEqualTo: true);
      }

      final snapshot = await query.get();

      final fetchedMeals = snapshot.docs.map((doc) {
        return Meal.fromMap(doc.id, doc.data());
      }).toList();

      if (!mounted || requestId != _requestId) return;

      setState(() {
        meals = fetchedMeals;
      });
    } on FirebaseException catch (e) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        errorMessage = e.code == "permission-denied"
            ? "Permission denied. Check Firestore rules."
            : "Unable to load meals. Please try again.";
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        errorMessage = "Something went wrong while loading meals.";
      });
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Open Add Meal Screen
  Future<void> addMeal() async {
    final result = await Navigator.pushNamed(context, "/add-meal");

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Meal added successfully"),
          backgroundColor: Colors.green,
        ),
      );

      await fetchMeals();
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to logout"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Meal list content
  Widget buildMealList() {
    // Loading State
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFD94005)),
      );
    }

    // Error State
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 65, color: Colors.red),

            const SizedBox(height: 15),

            Text(errorMessage!, textAlign: TextAlign.center),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: fetchMeals,
              icon: const Icon(Icons.refresh),
              label: const Text("Try again"),
            ),
          ],
        ),
      );
    }

    // Empty State
    if (meals.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.restaurant_menu, size: 80, color: Colors.grey),

            SizedBox(height: 15),

            Text(
              "No meals yet",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    // Meal List
    return RefreshIndicator(
      onRefresh: fetchMeals,
      color: const Color(0xFFD94005),

      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 90),

        itemCount: meals.length,

        itemBuilder: (context, index) {
          final meal = meals[index];

          return Card(
            elevation: 2,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 14),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),

            child: Padding(
              padding: const EdgeInsets.all(16),

              child: Row(
                children: [
                  // Meal Icon
                  Container(
                    height: 70,
                    width: 70,

                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE5D9),
                      borderRadius: BorderRadius.circular(16),
                    ),

                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: Color(0xFFD94005),
                      size: 35,
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Meal Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // Title and Veg Indicator
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),

                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: meal.isVeg ? Colors.green : Colors.red,
                                ),

                                borderRadius: BorderRadius.circular(4),
                              ),

                              child: Icon(
                                Icons.circle,
                                size: 10,
                                semanticLabel: meal.isVeg
                                    ? "Vegetarian"
                                    : "Non-vegetarian",
                                color: meal.isVeg ? Colors.green : Colors.red,
                              ),
                            ),

                            const SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                meal.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,

                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Chef Name
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 17,
                              color: Colors.grey,
                            ),

                            const SizedBox(width: 5),

                            Expanded(
                              child: Text(
                                meal.chefName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,

                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 5),

                        // City
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 17,
                              color: Colors.grey,
                            ),

                            const SizedBox(width: 5),

                            Expanded(
                              child: Text(
                                meal.city,

                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Price
                        Text(
                          "₹${meal.pricePerPlate} / plate",

                          style: const TextStyle(
                            fontSize: 18,
                            color: Color(0xFFD94005),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final String userEmail = FirebaseAuth.instance.currentUser?.email ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,
        toolbarHeight: 75,

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "HomeChef Hub",
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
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
          IconButton(
            tooltip: "Refresh",
            onPressed: isLoading ? null : fetchMeals,
            icon: const Icon(Icons.refresh),
          ),

          IconButton(
            tooltip: "Logout",
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              Navigator.pushNamed(context, value);
            },

            itemBuilder: (context) => const [
              PopupMenuItem(value: "/chefs", child: Text("Chef List")),

              PopupMenuItem(
                value: "/firebase-status",
                child: Text("Firebase Status"),
              ),

              PopupMenuItem(value: "/cloud-plan", child: Text("Cloud Plan")),
            ],
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              "Discover Meals",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 5),

            Text(
              isLoading
                  ? "Loading meals..."
                  : errorMessage != null
                  ? "Could not load meals"
                  : "${meals.length} meals found",

              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),

            const SizedBox(height: 16),

            // Veg Only Filter
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),

              child: SwitchListTile(
                secondary: const Icon(Icons.eco, color: Colors.green),

                title: const Text(
                  "Veg only",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                value: vegOnly,
                activeThumbColor: Colors.green,

                onChanged: (value) {
                  setState(() {
                    vegOnly = value;
                  });

                  fetchMeals();
                },
              ),
            ),

            const SizedBox(height: 16),

            Expanded(child: buildMealList()),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addMeal,
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          "Add Meal",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
