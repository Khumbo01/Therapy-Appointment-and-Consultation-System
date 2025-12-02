import 'package:flutter/material.dart';

class PayChanguTestScreen extends StatelessWidget {
  final String amount;
  final String customerName;

  const PayChanguTestScreen({
    super.key,
    required this.amount,
    required this.customerName,
  });

  void _simulatePayment(BuildContext context) async {
    // Simulate waiting
    await Future.delayed(Duration(seconds: 2));

    // Show success
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Payment Successful"),
        content: Text("MWK $amount has been paid successfully (TEST MODE)."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pay with PayChangu (Test Mode)")),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _simulatePayment(context),
          child: Text("Simulate Payment of MWK $amount"),
        ),
      ),
    );
  }
}
