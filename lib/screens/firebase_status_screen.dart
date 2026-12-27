import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseStatusScreen extends StatelessWidget {
  final bool isFirebaseConnected;

  const FirebaseStatusScreen({super.key, required this.isFirebaseConnected});

  @override
  Widget build(BuildContext context) {
    final options = isFirebaseConnected ? Firebase.app().options : null;

    final Color statusColor = isFirebaseConnected ? Colors.green : Colors.red;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFFD94005),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          "Firebase Status",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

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
                  offset: const Offset(0, 5),
                ),
              ],
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Status Icon
                Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    isFirebaseConnected ? Icons.check_circle : Icons.cancel,
                    color: statusColor,
                    size: 75,
                  ),
                ),

                const SizedBox(height: 20),

                // Status Title
                Text(
                  isFirebaseConnected
                      ? "Firebase Connected"
                      : "Firebase Not Connected",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),

                const SizedBox(height: 10),

                // Status Description
                Text(
                  options != null
                      ? "Connected to ${options.projectId}"
                      : "Firebase initialization failed. "
                            "The application is working offline.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                if (options != null) ...[
                  const Divider(),

                  const SizedBox(height: 15),

                  // Project ID
                  buildInfoCard(
                    icon: Icons.folder_outlined,
                    title: "Project ID",
                    value: options.projectId,
                    color: Colors.orange,
                  ),

                  const SizedBox(height: 14),

                  // App ID
                  buildInfoCard(
                    icon: Icons.apps,
                    title: "App ID",
                    value: options.appId,
                    color: Colors.blue,
                  ),

                  const SizedBox(height: 24),
                ],

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),

                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(30),
                  ),

                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isFirebaseConnected
                            ? Icons.cloud_done_outlined
                            : Icons.cloud_off_outlined,
                        size: 20,
                        color: statusColor,
                      ),

                      const SizedBox(width: 8),

                      Flexible(
                        child: Text(
                          isFirebaseConnected
                              ? "Initialized Successfully"
                              : "Working Offline",
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }

  Widget buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        children: [
          Icon(icon, color: color, size: 30),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),

                const SizedBox(height: 5),

                SelectableText(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
