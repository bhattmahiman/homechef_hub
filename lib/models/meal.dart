import 'package:cloud_firestore/cloud_firestore.dart';

class Meal {
  final String id;
  final String title;
  final String chefName;
  final String city;
  final int pricePerPlate;
  final bool isVeg;
  final bool isAvailable;
  final Timestamp? createdAt;

  // Session 6
  final String? photoBase64;
  final int? photoKb;

  Meal({
    required this.id,
    required this.title,
    required this.chefName,
    required this.city,
    required this.pricePerPlate,
    required this.isVeg,
    required this.isAvailable,
    this.createdAt,
    this.photoBase64,
    this.photoKb,
  });

  factory Meal.fromMap(String id, Map<String, dynamic> data) {
    return Meal(
      id: id,
      title: data["title"] as String? ?? "",
      chefName: data["chefName"] as String? ?? "",
      city: data["city"] as String? ?? "",

      pricePerPlate: (data["pricePerPlate"] as num?)?.toInt() ?? 0,

      isVeg: data["isVeg"] as bool? ?? false,

      isAvailable: data["isAvailable"] as bool? ?? true,

      createdAt: data["createdAt"] as Timestamp?,

      photoBase64: data["photoBase64"] as String?,

      photoKb: (data["photoKb"] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "chefName": chefName,
      "city": city,
      "pricePerPlate": pricePerPlate,
      "isVeg": isVeg,
      "isAvailable": isAvailable,
      "createdAt": createdAt ?? FieldValue.serverTimestamp(),

      if (photoBase64 != null) "photoBase64": photoBase64,

      if (photoKb != null) "photoKb": photoKb,
    };
  }
}
