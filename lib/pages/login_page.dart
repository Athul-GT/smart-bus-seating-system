import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _loading = false;

  Future<void> loginUser() async {
    print("STEP 1: Login button pressed");

    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      print("STEP 2: Trying Firebase login...");

      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print("STEP 3: Firebase login success");

      String uid = userCredential.user!.uid;

      print("STEP 4: Fetching gender from Firestore...");

      String gender = "Unknown";

      try {
        DocumentSnapshot snapshot =
            await FirebaseFirestore.instance.collection("users").doc(uid).get();

        if (snapshot.exists && snapshot.data() != null) {
          gender = snapshot["gender"];
          print("STEP 5: Gender fetched: $gender");
        } else {
          print("STEP 5: No Firestore document found for this user");
        }
      } catch (e) {
        print("Firestore ERROR: $e");
      }

      print("STEP 6: Navigating to Home Page...");

      if (mounted) {
        Navigator.pushReplacementNamed(context, "/home");
      }

    } on FirebaseAuthException catch (e) {
      print("FirebaseAuth ERROR: ${e.message}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Login failed")),
      );
    } catch (e) {
      print("GENERAL ERROR: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong")),
      );
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        backgroundColor: Colors.green,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 10),
            const Text("Enter Login Credentials",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

            const SizedBox(height: 20),
            const Text("Email"),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(hintText: "Enter Email"),
            ),

            const SizedBox(height: 20),
            const Text("Password"),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: "Enter Password"),
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : loginUser,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 15)),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("LOGIN", style: TextStyle(fontSize: 18)),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, "/register");
              },
              child: const Text("Create New Account"),
            ),
          ],
        ),
      ),
    );
  }
}
