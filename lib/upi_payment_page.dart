import 'package:flutter/material.dart';
import 'booking_confirmation_page.dart';

class UpiPaymentPage extends StatelessWidget {
  final double amount;
  final String passengerName;
  final List<String> seats;

  const UpiPaymentPage({
    super.key,
    required this.amount,
    required this.passengerName,
    required this.seats,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("UPI Payment"),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Icon(
                Icons.account_balance_wallet,
                size: 80,
                color: Colors.green,
              ),

              const SizedBox(height: 30),

              const Text(
                "Pay Using UPI",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "Amount to Pay: ₹${amount.toInt()}",
                style: const TextStyle(fontSize: 20),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookingConfirmationPage(
                          passengerName: passengerName,
                          bookedSeats: seats,
                        ),
                      ),
                    );

                  },
                  child: const Text(
                    "OK",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}