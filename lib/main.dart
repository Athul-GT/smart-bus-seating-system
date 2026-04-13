import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();



  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: "/login",
      routes: {
        "/login": (context) => const LoginPage(),
        "/register": (context) => RegisterPage(),
        "/home": (context) => HomePage(),
      },
    );
  }
}

//
// ============================================================
// INITIALIZE SEATS FUNCTION
// ============================================================
// Creates 40 seats for the bus route inside Firestore:
//
// Seats 0–9   → reservedFor = "female"
// Seats 10–29 → reservedFor = null (common)
// Seats 30–39 → reservedFor = "male"
//
// You run this ONLY ONE TIME, then delete the call from main().
//
Future<void> initializeSeats(String routeId) async {
  var seatCol = FirebaseFirestore.instance
      .collection("bus_routes")
      .doc(routeId)
      .collection("seats");

  for (int i = 0; i < 40; i++) {
    await seatCol.doc(i.toString()).set({
      "id": i,
      "status": "available",
      "reservedFor": i < 10
          ? "female"
          : (i >= 30 ? "male" : null),
      "bookedBy": null,
    });
  }
}