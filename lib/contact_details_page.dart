import 'package:flutter/material.dart';

class ContactDetailsPage extends StatelessWidget {
  final String name;
  final String age;
  final String gender;
  final String seat;

  const ContactDetailsPage({
    super.key,
    required this.name,
    required this.age,
    required this.gender,
    required this.seat,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text("Contact Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          "Passenger: $name\nAge: $age\nGender: $gender\nSeat: $seat",
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}