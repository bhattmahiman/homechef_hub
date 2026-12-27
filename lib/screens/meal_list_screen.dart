import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/session_provider.dart';
import 'package:homechef_hub/widgets/meal_photo.dart';
import '../widgets/user_avatar_header.dart';

import '../models/meal.dart';

class MealListScreen extends StatefulWidget {
  const MealListScreen({super.key});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final CollectionReference<Map<String, dynamic>> mealsCollection =
      FirebaseFirestore.instance.collection("meals");

  bool vegOnly = false;

  late Stream<QuerySnapshot<Map<String, dynamic>>> mealStream;

  String lastUpdate = "--:--:--";

  final Set<String> orderingMealIds = {};

  Future<void> placeOrder(Meal meal) async {
    final user = context.read<SessionProvider>().user;

    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please login first")));
      return;
    }

    if (!meal.isAvailable || orderingMealIds.contains(meal.id)) {
      return;
    }

    setState(() {
      orderingMealIds.add(meal.id);
    });

    try {
      await FirebaseFirestore.instance.collection("orders").add({
        "mealId": meal.id,
        "mealTitle": meal.title,
        "pricePerPlate": meal.pricePerPlate,
        "customerUid": user.uid,
        "status": "placed",
        "placedAt": Timestamp.now(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${meal.title} ordered successfully!"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to place order: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          orderingMealIds.remove(meal.id);
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    mealStream = getMealStream();
  }

  // Task 1 - Real-time Firestore stream
  Stream<QuerySnapshot<Map<String, dynamic>>> getMealStream() {
    Query<Map<String, dynamic>> query = mealsCollection;

    if (vegOnly) {
      query = query.where("isVeg", isEqualTo: true);
    }

    return query.snapshots().map((snapshot) {
      lastUpdate = formatTime(DateTime.now());
      return snapshot;
    });
  }

  // Task 2 - Format time without intl
  String formatTime(DateTime time) {
    String hour = time.hour.toString().padLeft(2, "0");
    String minute = time.minute.toString().padLeft(2, "0");
    String second = time.second.toString().padLeft(2, "0");

    return "$hour:$minute:$second";
  }

  // Veg only filter
  void changeVegFilter(bool value) {
    setState(() {
      vegOnly = value;
      mealStream = getMealStream();
    });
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
    }
  }

  // Task 3 - Update meal availability
  Future<void> updateAvailability(String id, bool value) async {
    try {
      await mealsCollection.doc(id).update({"isAvailable": value});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to update availability"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Task 4 - Delete meal
  Future<void> deleteMeal(String id) async {
    try {
      await mealsCollection.doc(id).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Meal removed"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to delete meal"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Delete confirmation dialog
  Future<void> confirmDelete(Meal meal) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          icon: const Icon(Icons.delete_outline, color: Colors.red, size: 45),

          title: const Text("Delete Meal"),

          content: Text(
            "Are you sure you want to delete ${meal.title}?",
            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      await deleteMeal(meal.id);
    }
  }

  // Logout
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

  // Task 2 - Live header
  Widget buildLiveHeader(int totalMeals) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xFFFFEDE5),
        borderRadius: BorderRadius.circular(14),

        border: Border.all(color: const Color(0xFFFFCCBC)),
      ),

      child: Row(
        children: [
          const Icon(Icons.circle, color: Colors.green, size: 12),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              "$totalMeals meals - Last update $lastUpdate",

              style: const TextStyle(
                color: Color(0xFFD94005),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Meal Card
  Widget buildMealCard(Meal meal) {
    final bool available = meal.isAvailable;

    final Color titleColor = available ? Colors.black87 : Colors.grey;

    final Color detailColor = available ? Colors.black54 : Colors.grey;

    return Card(
      key: ValueKey(meal.id),

      color: available ? Colors.white : const Color(0xFFF0F0F0),

      elevation: available ? 2 : 0,

      margin: const EdgeInsets.only(bottom: 16),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // Meal Icon
                MealPhoto(
                  photoBase64: meal.photoBase64,
                  isAvailable: meal.isAvailable,
                ),

                const SizedBox(width: 14),

                // Meal Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      // Veg indicator and title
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

                              color: meal.isVeg ? Colors.green : Colors.red,

                              semanticLabel: meal.isVeg
                                  ? "Vegetarian"
                                  : "Non-vegetarian",
                            ),
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              meal.title,

                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,

                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: titleColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Chef Name
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 17,
                            color: detailColor,
                          ),

                          const SizedBox(width: 5),

                          Expanded(
                            child: Text(
                              meal.chefName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,

                              style: TextStyle(
                                color: detailColor,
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
                          Icon(
                            Icons.location_on_outlined,
                            size: 17,
                            color: detailColor,
                          ),

                          const SizedBox(width: 5),

                          Expanded(
                            child: Text(
                              meal.city,

                              style: TextStyle(
                                color: detailColor,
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

                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,

                          color: available
                              ? const Color(0xFFD94005)
                              : Colors.grey,
                        ),
                      ),

                      if (meal.photoKb != null) ...[
                        const SizedBox(height: 6),

                        Row(
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              size: 15,
                              color: Colors.grey,
                            ),

                            const SizedBox(width: 5),

                            Text(
                              "${meal.photoKb} KB",

                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Task 4 - Delete button
                IconButton(
                  tooltip: "Delete Meal",

                  onPressed: () {
                    confirmDelete(meal);
                  },

                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            const Divider(),

            const SizedBox(height: 5),

            // Task 3 - Availability Section
            Row(
              children: [
                // Available / Sold out badge
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),

                    decoration: BoxDecoration(
                      color: available
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFEBEE),

                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Row(
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        Icon(
                          available
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,

                          size: 16,

                          color: available ? Colors.green : Colors.red,
                        ),

                        const SizedBox(width: 5),

                        Flexible(
                          child: Text(
                            available ? "Available" : "Sold out",

                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,

                              color: available ? Colors.green : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                Switch(
                  value: meal.isAvailable,

                  activeThumbColor: Colors.green,
                  inactiveThumbColor: Colors.grey,

                  onChanged: (value) {
                    updateAvailability(meal.id, value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed:
                    meal.isAvailable && !orderingMealIds.contains(meal.id)
                    ? () => placeOrder(meal)
                    : null,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                icon: orderingMealIds.contains(meal.id)
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.deepOrange,
                        ),
                      )
                    : Icon(
                        meal.isAvailable
                            ? Icons.shopping_bag_outlined
                            : Icons.block,
                      ),

                label: Text(
                  orderingMealIds.contains(meal.id)
                      ? "Placing Order..."
                      : meal.isAvailable
                      ? "Order"
                      : "Sold Out",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Task 1 - StreamBuilder
  Widget buildMealStream() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      key: ValueKey(vegOnly),

      stream: mealStream,

      builder: (context, snapshot) {
        // Error State
        if (snapshot.hasError) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 65),

                SizedBox(height: 15),

                Text(
                  "Unable to load meals.",
                  textAlign: TextAlign.center,

                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),

                SizedBox(height: 8),

                Text(
                  "Check your connection and Firestore permissions.",
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        // Loading State
        if (snapshot.connectionState == ConnectionState.waiting ||
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFD94005)),
          );
        }

        final documents = snapshot.data!.docs;

        final meals = documents.map((doc) {
          return Meal.fromMap(doc.id, doc.data());
        }).toList();

        return Column(
          children: [
            // Live count and timestamp
            buildLiveHeader(meals.length),

            const SizedBox(height: 16),

            // Empty State
            if (meals.isEmpty)
              const Expanded(
                child: Center(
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
                ),
              )
            // Meal List
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 90),

                  itemCount: meals.length,

                  itemBuilder: (context, index) {
                    return buildMealCard(meals[index]);
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    final String userEmail = session.user?.email ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,
        toolbarHeight: 75,

        title: const UserAvatarHeader(),

        actions: [
          IconButton(
            tooltip: "My Profile",

            onPressed: () {
              Navigator.pushNamed(context, "/profile");
            },

            icon: const Icon(Icons.account_circle_outlined, size: 28),
          ),
          // Logout
          IconButton(
            tooltip: "Logout",

            onPressed: session.isLoading ? null : logout,

            icon: const Icon(Icons.logout_rounded),
          ),

          // Previous session screens
          PopupMenuButton<String>(
            onSelected: (value) {
              Navigator.pushNamed(context, value);
            },

            itemBuilder: (context) => const [
              PopupMenuItem(
                value: "/profile-photo",

                child: Row(
                  children: [
                    Icon(
                      Icons.account_circle_outlined,
                      color: Color(0xFFD94005),
                    ),

                    SizedBox(width: 12),

                    Text("Profile Photo"),
                  ],
                ),
              ),

              PopupMenuItem(
                value: "/chefs",

                child: Row(
                  children: [
                    Icon(Icons.restaurant, color: Color(0xFFD94005)),

                    SizedBox(width: 12),

                    Text("Chef List"),
                  ],
                ),
              ),

              PopupMenuItem(
                value: "/firebase-status",

                child: Row(
                  children: [
                    Icon(
                      Icons.local_fire_department_outlined,
                      color: Color(0xFFD94005),
                    ),

                    SizedBox(width: 12),

                    Text("Firebase Status"),
                  ],
                ),
              ),

              PopupMenuItem(
                value: "/cloud-plan",

                child: Row(
                  children: [
                    Icon(Icons.cloud_outlined, color: Color(0xFFD94005)),

                    SizedBox(width: 12),

                    Text("Cloud Plan"),
                  ],
                ),
              ),

              PopupMenuItem<String>(
                value: "/my-orders",
                child: Row(
                  children: [
                    Icon(Icons.shopping_bag_outlined, color: Colors.deepOrange),

                    SizedBox(width: 12),

                    Text("My Orders"),
                  ],
                ),
              ),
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

                onChanged: changeVegFilter,
              ),
            ),

            const SizedBox(height: 16),

            Expanded(child: buildMealStream()),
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
