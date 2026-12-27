class Chef {
  final String name;
  final String city;
  final String dish;
  final double price;

  Chef({
    required this.name,
    required this.city,
    required this.dish,
    required this.price,
  });
  Map<String, dynamic> toMap() {
    return {"name": name, "city": city, "dish": dish, "price": price};
  }

  factory Chef.fromMap(Map<String, dynamic> map) {
    return Chef(
      name: map["name"] as String,
      city: map["city"] as String,
      dish: map["dish"] as String,
      price: (map["price"] as num).toDouble(),
    );
  }
}
