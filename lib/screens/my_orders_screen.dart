import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  Color getStatusColor(String status) {
    switch (status) {
      case "placed":
        return Colors.blue;

      case "cooking":
        return Colors.orange;

      case "ready":
        return Colors.green;

      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case "placed":
        return Icons.receipt_long;

      case "cooking":
        return Icons.soup_kitchen;

      case "ready":
        return Icons.check_circle;

      default:
        return Icons.info_outline;
    }
  }

  String formatDate(Timestamp? timestamp) {
    if (timestamp == null) {
      return "Date unavailable";
    }

    final date = timestamp.toDate().toLocal();

    String twoDigits(int value) {
      return value.toString().padLeft(2, "0");
    }

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;

    final period = date.hour >= 12 ? "PM" : "AM";

    return "${twoDigits(date.day)}/"
        "${twoDigits(date.month)}/"
        "${date.year}  "
        "$hour:${twoDigits(date.minute)} $period";
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().user;

    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),

      appBar: AppBar(
        title: const Text(
          "My Orders",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),

      body: user == null
          ? const Center(child: Text("Please login first"))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              key: ValueKey(user.uid),

              stream: FirebaseFirestore.instance
                  .collection("orders")
                  .where("customerUid", isEqualTo: user.uid)
                  .snapshots(),

              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        "Error loading orders: ${snapshot.error}",
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.deepOrange),
                  );
                }

                final orders = snapshot.data!.docs.toList();

                // Sort orders in Dart, newest first.
                orders.sort((a, b) {
                  final timeA = a.data()["placedAt"] as Timestamp?;

                  final timeB = b.data()["placedAt"] as Timestamp?;

                  if (timeA == null && timeB == null) {
                    return 0;
                  }

                  if (timeA == null) return 1;
                  if (timeB == null) return -1;

                  return timeB.compareTo(timeA);
                });

                if (orders.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 90,
                          color: Colors.grey,
                        ),

                        SizedBox(height: 15),

                        Text(
                          "No Orders Yet",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          "Order your favourite meal!",
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,

                  itemBuilder: (context, index) {
                    final order = orders[index].data();

                    final String title = order["mealTitle"] ?? "Unknown Meal";

                    final num price = order["pricePerPlate"] ?? 0;

                    final String status = order["status"] ?? "placed";

                    final Timestamp? placedAt = order["placedAt"] as Timestamp?;

                    final color = getStatusColor(status);

                    return Card(
                      color: Colors.white,
                      elevation: 2,

                      margin: const EdgeInsets.only(bottom: 14),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(16),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),

                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),

                                  child: const Icon(
                                    Icons.restaurant,
                                    color: Colors.deepOrange,
                                    size: 28,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,

                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                Text(
                                  "₹$price",
                                  style: const TextStyle(
                                    fontSize: 19,
                                    color: Colors.deepOrange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const Divider(height: 28),

                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 17,
                                  color: Colors.grey,
                                ),

                                const SizedBox(width: 6),

                                Expanded(
                                  child: Text(
                                    formatDate(placedAt),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),

                                Chip(
                                  avatar: Icon(
                                    getStatusIcon(status),
                                    color: color,
                                    size: 18,
                                  ),

                                  label: Text(
                                    status.toUpperCase(),
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),

                                  backgroundColor: color.withAlpha(30),

                                  side: BorderSide(color: color.withAlpha(80)),

                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
