import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

Future<bool> ensureCameraPermission(BuildContext context) async {
  PermissionStatus status = await Permission.camera.status;

  if (status.isGranted) {
    return true;
  }

  if (!status.isPermanentlyDenied) {
    status = await Permission.camera.request();
  }

  if (status.isGranted) {
    return true;
  }

  if (!context.mounted) return false;

  // Permanently denied
  if (status.isPermanentlyDenied) {
    await showDialog<void>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          icon: const Icon(
            Icons.no_photography_outlined,
            size: 55,
            color: Colors.red,
          ),

          title: const Text("Camera Permission Required"),

          content: const Text(
            "Camera permission has been permanently denied. "
            "Please enable it from your application settings.",
            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                final opened = await openAppSettings();

                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Unable to open settings")),
                  );
                }
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD94005),
                foregroundColor: Colors.white,
              ),

              child: const Text("Open settings"),
            ),
          ],
        );
      },
    );

    return false;
  }

  // Temporarily denied
  final bool? retry = await showDialog<bool>(
    context: context,

    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

        icon: const Icon(
          Icons.camera_alt_outlined,
          size: 55,
          color: Colors.orange,
        ),

        title: const Text("Camera Permission Denied"),

        content: const Text(
          "HomeChef Hub needs camera access to take photos.",
          textAlign: TextAlign.center,
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },

            child: const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD94005),
              foregroundColor: Colors.white,
            ),

            child: const Text("Try again"),
          ),
        ],
      );
    },
  );

  if (retry == true && context.mounted) {
    return ensureCameraPermission(context);
  }

  return false;
}
