import 'package:flutter/material.dart';
import 'package:homechef_hub/screens/chef_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "HomeChef Hub",
      home: ChefListScreen(),
    );
  }
}
