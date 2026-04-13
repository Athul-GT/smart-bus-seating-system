import 'package:flutter/material.dart';
import 'upi_payment_page.dart';

class PaymentOptionsPage extends StatefulWidget {

  final double amount;
  final String passengerName;
  final List<String> seats;

  const PaymentOptionsPage({
    super.key,
    required this.amount,
    required this.passengerName,
    required this.seats,
  });

  @override
  State<PaymentOptionsPage> createState() => _PaymentOptionsPageState();
}

class _PaymentOptionsPageState extends State<PaymentOptionsPage> {

  String selectedPayment = "";

  Widget paymentOption(String title, String value) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),

      leading: Radio<String>(
        value: value,
        groupValue: selectedPayment,
        onChanged: (value) {
          setState(() {
            selectedPayment = value!;
          });
        },
      ),

      title: Text(
        title,
        style: const TextStyle(fontSize: 16),
      ),

      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),

      onTap: () {
        setState(() {
          selectedPayment = value;
        });
      },
    );
  }

  void proceedPayment() {

    if (selectedPayment == "upi") {

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UpiPaymentPage(
            amount: widget.amount,
            passengerName: widget.passengerName,
            seats: widget.seats,
          ),
        ),
      );

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select UPI payment"),
        ),
      );

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text("Select Payment Option"),
      ),

      body: Column(
        children: [

          /// PAY AMOUNT SECTION
          Container(
            color: const Color(0xffe6efe7),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Text(
                  "PAY ₹${widget.amount.toInt()}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),

                const Row(
                  children: [
                    Text(
                      "View Details",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.green,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.green,
                    )
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// PAYMENT OPTIONS CARD
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 3,

              child: Column(
                children: [

                  paymentOption(
                    "UPI Payment – Installed UPI Apps",
                    "upi",
                  ),

                  const Divider(height: 1),

                  paymentOption(
                    "Debit Card / Credit Card",
                    "card",
                  ),

                  const Divider(height: 1),

                  paymentOption(
                    "Net Banking",
                    "netbanking",
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          /// PROCEED BUTTON
          Padding(
            padding: const EdgeInsets.all(15),

            child: SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),

                onPressed: proceedPayment,

                child: const Text(
                  "Proceed to Pay",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}