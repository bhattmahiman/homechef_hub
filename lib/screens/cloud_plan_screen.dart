import 'package:flutter/material.dart';

class CloudPlanScreen extends StatefulWidget {
  const CloudPlanScreen({super.key});

  @override
  State<CloudPlanScreen> createState() => _CloudPlanScreenState();
}

class _CloudPlanScreenState extends State<CloudPlanScreen> {
  int? selectedIndex;

  final List<Map<String, dynamic>> features = [
    {
      "title": "User sign-up and login",
      "service": "Firebase Authentication",
      "icon": Icons.lock_outline,
      "color": Colors.purple,
      "reason":
          "Firebase Authentication securely manages user registration and login.",
    },
    {
      "title": "One chef list shared by all phones",
      "service": "Firestore",
      "icon": Icons.people_outline,
      "color": Colors.blue,
      "reason":
          "Firestore stores chef information in the cloud so all devices can access the same list.",
    },
    {
      "title": "Live order status",
      "service": "Firestore",
      "icon": Icons.delivery_dining,
      "color": Colors.blue,
      "reason":
          "Firestore provides real-time updates whenever an order status changes.",
    },
    {
      "title": "Chef profile photo",
      "service": "Cloud Storage",
      "icon": Icons.add_a_photo_outlined,
      "color": Colors.orange,
      "reason": "Cloud Storage is designed to store and retrieve image files.",
    },
    {
      "title": "Favourites that work offline",
      "service": "Local storage",
      "icon": Icons.favorite_border,
      "color": Colors.green,
      "reason":
          "Local storage keeps favourite items available without an internet connection.",
    },
    {
      "title": "Order history per customer",
      "service": "Firestore",
      "icon": Icons.history,
      "color": Colors.blue,
      "reason":
          "Firestore can store orders and retrieve them using each customer's unique ID.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          "Cloud Plan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Cloud Services",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 5),

              const Text(
                "Tap a feature to understand why we use this service.",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),

              const SizedBox(height: 16),

              // Feature List
              Expanded(
                child: ListView.builder(
                  itemCount: features.length,
                  itemBuilder: (context, index) {
                    final feature = features[index];

                    final Color color = feature["color"];
                    final bool isSelected = selectedIndex == index;

                    return Card(
                      elevation: isSelected ? 3 : 1,
                      color: isSelected
                          ? color.withValues(alpha: 0.06)
                          : Colors.white,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected ? color : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },

                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              // Feature Icon
                              Container(
                                height: 50,
                                width: 50,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  feature["icon"],
                                  color: color,
                                  size: 26,
                                ),
                              ),

                              const SizedBox(width: 14),

                              // Feature Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      feature["title"],
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Chip(
                                      label: Text(
                                        feature["service"],
                                        style: TextStyle(
                                          color: color,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      backgroundColor: color.withValues(
                                        alpha: 0.12,
                                      ),
                                      side: BorderSide.none,
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 5),

                              // Selection Indicator
                              Icon(
                                isSelected
                                    ? Icons.check_circle
                                    : Icons.arrow_forward_ios,
                                color: isSelected ? color : Colors.grey,
                                size: isSelected ? 22 : 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Reason Section
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFCC80)),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Color(0xFFD94005)),

                        SizedBox(width: 8),

                        Text(
                          "Why this service?",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD94005),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        selectedIndex == null
                            ? "Select a feature above to see the reason."
                            : features[selectedIndex!]["reason"],
                        key: ValueKey(selectedIndex),
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
