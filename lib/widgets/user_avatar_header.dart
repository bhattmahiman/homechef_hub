import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';

class UserAvatarHeader extends StatelessWidget {
  const UserAvatarHeader({super.key});

  Uint8List? decodePhoto(String? photo) {
    if (photo == null || photo.isEmpty) {
      return null;
    }

    try {
      return base64Decode(photo);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().user;

    if (user == null) {
      return const Text("HomeChef Hub");
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      key: ValueKey(user.uid),
      stream: FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();

        String name = (data?["name"] ?? "").toString().trim();

        if (name.isEmpty) {
          name = "User";
        }

        final photo = decodePhoto(data?["photoBase64"] as String?);

        return Row(
          children: [
            CircleAvatar(
              radius: 21,
              backgroundColor: Colors.orange.shade100,
              backgroundImage: photo != null ? MemoryImage(photo) : null,
              child: photo == null
                  ? Text(
                      name.characters.first.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    )
                  : null,
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "HomeChef Hub",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),

                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
