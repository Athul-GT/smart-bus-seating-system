import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_options_page.dart';

class SeatLayoutPage extends StatefulWidget {
  final Map<String, dynamic> busDetails;
  final String passengerName;
  final String passengerAge;
  final String passengerGender;
  final String journeyDate;

  const SeatLayoutPage({
    super.key,
    required this.busDetails,
    required this.passengerName,
    required this.passengerAge,
    required this.passengerGender,
    required this.journeyDate,
  });

  @override
  State<SeatLayoutPage> createState() => _SeatLayoutPageState();
}

class _SeatLayoutPageState extends State<SeatLayoutPage> {

  FirebaseFirestore db = FirebaseFirestore.instance;

  int? selectedSeat;
  String routeId = "101";

  @override
  void initState() {
    super.initState();
    initializeSeatsForDate(widget.journeyDate);
  }

  Future<void> initializeSeatsForDate(String date) async {

    final col = db
        .collection("bus_routes")
        .doc(routeId)
        .collection("dates")
        .doc(date)
        .collection("seats");

    var snap = await col.get();

    if (snap.docs.isEmpty) {
      for (int i = 1; i <= 50; i++) {
        await col.doc(i.toString()).set({
          "status": "available",
          "reservedFor": null,
        });
      }
    }
  }

  Color getSeatColor(int seatNumber, Map<String, dynamic> seatData) {

    if (seatData["status"] == "booked") return Colors.grey;

    if (seatData["reservedFor"] == "female") return Colors.pinkAccent;

    if (seatData["reservedFor"] == "male") return Colors.blueAccent;

    if (selectedSeat == seatNumber) return Colors.green;

    if (seatNumber <= 10) return Colors.pinkAccent;

    if (seatNumber >= 41) return Colors.blueAccent;

    return Colors.white;
  }

  /// SAFETY POPUP
  Future<bool?> showSafetyDialog() {

    String gender = widget.passengerGender.toLowerCase();

    String message = gender == "female"
        ? "Do you have any problems sitting next to an unknown male passenger?"
        : "Do you have any problems sitting next to an unknown female passenger?";

    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Seat Confirmation"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
        ],
      ),
    );
  }

  /// FIND ADJACENT SEATS
  List<int> getNearbySeats(int seatNumber) {

    List<int> seats = [];
    int mod = seatNumber % 5;

    if (mod == 1) {
      seats.add(seatNumber + 1);
    }
    else if (mod == 2) {
      seats.add(seatNumber - 1);
    }
    else if (mod == 3) {
      seats.add(seatNumber + 1);
    }
    else if (mod == 4) {
      seats.add(seatNumber - 1);
      seats.add(seatNumber + 1);
    }
    else if (mod == 0) {
      seats.add(seatNumber - 1);
    }

    return seats;
  }

  /// BLOCK ADJACENT SEATS
  Future<void> reserveNearbySeats(int seatNumber, String gender) async {

    var col = db
        .collection("bus_routes")
        .doc(routeId)
        .collection("dates")
        .doc(widget.journeyDate)
        .collection("seats");

    List<int> nearbySeats = getNearbySeats(seatNumber);

    for (int s in nearbySeats) {

      if (s < 11 || s > 40) continue;

      var doc = await col.doc(s.toString()).get();

      if (doc.exists) {

        var data = doc.data()!;

        if (data["status"] == "available") {

          await col.doc(s.toString()).update({
            "reservedFor": gender
          });

        }
      }
    }
  }

  Future<void> onSeatTap(int seatNumber, Map<String, dynamic> seatData) async {

    String gender = widget.passengerGender.toLowerCase();

    if (seatData["status"] == "booked") {

      String bookedGender = seatData["gender"] ?? "someone";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Seat already booked by a $bookedGender"),
        ),
      );

      return;
    }

    if (seatData["reservedFor"] != null &&
        seatData["reservedFor"] != gender) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Seat reserved")));
      return;
    }

    if (seatNumber <= 10 && gender == "male") {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Women's reserved seat")));
      return;
    }

    if (seatNumber >= 41 && gender == "female") {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Men's reserved seat")));
      return;
    }

    bool isCommonSeat = seatNumber > 10 && seatNumber < 41;

    if (isCommonSeat) {

      bool? confirm = await showSafetyDialog();

      if (confirm == true) {

        await reserveNearbySeats(seatNumber, gender);

      }
    }

    setState(() {
      selectedSeat = seatNumber;
    });
  }

  Future<void> confirmBooking() async {

    if (selectedSeat == null) return;

    int seat = selectedSeat!;

    await db
        .collection("bus_routes")
        .doc(routeId)
        .collection("dates")
        .doc(widget.journeyDate)
        .collection("seats")
        .doc(seat.toString())
        .update({
      "status": "booked",
      "bookedBy": widget.passengerName,
      "gender": widget.passengerGender,
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentOptionsPage(
          amount: 500,
          passengerName: widget.passengerName,
          seats: [seat.toString()],
        ),
      ),
    );
  }

  Widget seatBox(int seatNumber, Map<String, dynamic> seatData) {

    return GestureDetector(
      onTap: () => onSeatTap(seatNumber, seatData),
      child: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: getSeatColor(seatNumber, seatData),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green, width: 2),
        ),
        child: Center(
          child: Text(
            seatNumber.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final seatRef = db
        .collection("bus_routes")
        .doc(routeId)
        .collection("dates")
        .doc(widget.journeyDate)
        .collection("seats");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Seat Selection"),
        backgroundColor: Colors.green,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: seatRef.snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var seats = snapshot.data!.docs;

          seats.sort((a, b) => int.parse(a.id).compareTo(int.parse(b.id)));

          List<Widget> seatRows = [];
          int seatNum = 1;

          while (seatNum <= 50) {

            List<Widget> left = [];
            for (int i = 0; i < 2; i++) {
              var seat = seats[seatNum - 1].data() as Map<String, dynamic>;
              left.add(seatBox(seatNum, seat));
              seatNum++;
            }

            List<Widget> right = [];
            for (int i = 0; i < 3; i++) {
              var seat = seats[seatNum - 1].data() as Map<String, dynamic>;
              right.add(seatBox(seatNum, seat));
              seatNum++;
            }

            seatRows.add(Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...left,
                const SizedBox(width: 40),
                ...right,
              ],
            ));

            seatRows.add(const SizedBox(height: 15));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: seatRows),
          );
        },
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [

            const Spacer(),

            ElevatedButton(
              onPressed: selectedSeat == null ? null : confirmBooking,
              child: const Text("CONFIRM"),
            )

          ],
        ),
      ),
    );
  }
}