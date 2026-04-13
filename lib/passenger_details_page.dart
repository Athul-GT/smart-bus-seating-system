import 'package:flutter/material.dart';
import '../seat_layout_page.dart';
class PassengerDetailsPage extends StatefulWidget {
  final Map<String, dynamic> busDetails;

  const PassengerDetailsPage({
    super.key,
    required this.busDetails,
  });

  @override
  State<PassengerDetailsPage> createState() => _PassengerDetailsPageState();
}

class _PassengerDetailsPageState extends State<PassengerDetailsPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  String? gender;

  String getJourneyDate() {
    dynamic d;

    List<String> keys = ["date", "journeyDate", "travelDate", "selectedDate", "tripDate"];

    for (var k in keys) {
      if (widget.busDetails.containsKey(k)) {
        d = widget.busDetails[k];
        break;
      }
    }

    if (d == null) {
      DateTime now = DateTime.now();
      d = "${now.year}-${now.month}-${now.day}";
    }

    return d.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Passenger Details"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: "Enter Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: "Enter Age",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: gender,
              decoration: const InputDecoration(
                hintText: "Select Gender",
                border: OutlineInputBorder(),
              ),
              items: ["Male", "Female", "Other"]
                  .map((g) => DropdownMenuItem(
                        value: g,
                        child: Text(g),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  gender = value;
                });
              },
            ),

            const Spacer(),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                if (nameController.text.isEmpty ||
                    ageController.text.isEmpty ||
                    gender == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill all details")),
                  );
                  return;
                }

                String journeyDate = getJourneyDate();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SeatLayoutPage(
                      busDetails: widget.busDetails,
                      passengerName: nameController.text,
                      passengerAge: ageController.text,
                      passengerGender: gender!,
                      journeyDate: journeyDate,
                    ),
                  ),
                );
              },
              child: const Text("SELECT SEAT"),
            )
          ],
        ),
      ),
    );
  }
}