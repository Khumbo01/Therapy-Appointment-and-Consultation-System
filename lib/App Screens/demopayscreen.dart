import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_firebase_project/App%20Screens/main_screen.dart';
import 'package:uuid/uuid.dart';

class DemoPaymentScreen extends StatefulWidget {
  final Map<String, dynamic> doctor;
  final String slotId;

  const DemoPaymentScreen({
    Key? key,
    required this.doctor,
    required this.slotId,
  }) : super(key: key);

  @override
  _DemoPaymentScreenState createState() => _DemoPaymentScreenState();
}

class _DemoPaymentScreenState extends State<DemoPaymentScreen> {
  final _formKey = GlobalKey<FormState>();

  String _paymentMethod = "Mobile Money";

  // Mobile Money
  String provider = "Airtel Money";
  late TextEditingController phoneController;

  // Bank Transfer / Card (use controllers so UI updates properly)
  late TextEditingController cardNumberController;
  late TextEditingController cardHolderController;
  late TextEditingController expiryController;
  late TextEditingController cvvController;

  bool savePayment = false;
  final double amount = 15000.0;

  // Test Mobile Numbers
  final airtelNumbers = ["0999123456", "0999876543"];
  final mpambaNumbers = ["0888123456", "0888765432"];

  // Test Cards
  final testCards = [
    {
      "number": "1234 5678 9012 3456",
      "holder": "JOHN DOE",
      "expiry": "12/25",
      "cvv": "123",
    },
    {
      "number": "9876 5432 1098 7654",
      "holder": "JANE DOE",
      "expiry": "11/26",
      "cvv": "456",
    },
  ];

  @override
  void initState() {
    super.initState();
    // init controllers with defaults
    phoneController = TextEditingController(text: airtelNumbers.first);
    cardNumberController = TextEditingController(
      text: testCards.first['number'],
    );
    cardHolderController = TextEditingController(
      text: testCards.first['holder'],
    );
    expiryController = TextEditingController(text: testCards.first['expiry']);
    cvvController = TextEditingController(text: testCards.first['cvv']);
    // set defaults once
    _setDefaults();
  }

  @override
  void dispose() {
    phoneController.dispose();
    cardNumberController.dispose();
    cardHolderController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  void _setDefaults() {
    // update phoneController based on provider
    if (provider == "Airtel Money") {
      phoneController.text = airtelNumbers.first;
    } else if (provider == "TNM Mpamba") {
      phoneController.text = mpambaNumbers.first;
    } else {
      phoneController.text = "";
    }
  }

  Future<void> _processPayment() async {
    // validate and save from controllers
    if (!_formKey.currentState!.validate()) return;

    // ensure latest values are captured
    final phoneNumber = phoneController.text.trim();
    final cardNumber = cardNumberController.text.trim();
    final cardHolder = cardHolderController.text.trim();
    final expiryDate = expiryController.text.trim();
    final cvv = cvvController.text.trim();

    // Show info popup for MM or Card
    if (_paymentMethod == "Mobile Money") {
      final pinController = TextEditingController();
      final didPay = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            title: const Text("Confirm Mobile Money Payment"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Provider: $provider"),
                Text("Phone Number: $phoneNumber"),
                Text("Amount: MWK ${amount.toStringAsFixed(0)}"),
                const SizedBox(height: 10),
                TextField(
                  controller: pinController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Enter Wallet PIN",
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  if (pinController.text.length >= 4) {
                    Navigator.pop(ctx, true);
                  }
                },
                child: const Text("Pay"),
              ),
            ],
          );
        },
      );
      if (didPay != true) return; // user cancelled or invalid PIN
    } else if (_paymentMethod == "Bank Transfer") {
      // show card confirmation using the controllers
      final didPay = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            title: const Text("Confirm Bank Card Payment"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Card Number: ${cardNumber}"),
                Text("Card Holder: ${cardHolder}"),
                Text("Expiry Date: ${expiryDate}"),
                Text("Amount: MWK ${amount.toStringAsFixed(0)}"),
                Text("CVV: ${cvv}"),
                const SizedBox(height: 10),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx, true);
                },
                child: const Text("Pay"),
              ),
            ],
          );
        },
      );
      if (didPay != true) return;
    }

    // simulate outcome
    final bool success = true;
    final String txnId = const Uuid().v4();
    final DateTime now = DateTime.now();

    // Record transaction
    await FirebaseFirestore.instance.collection("transactions").add({
      "txnId": txnId,
      "method": _paymentMethod,
      "amount": amount,
      "datetime": Timestamp.fromDate(now),
      "datetimeStr": now.toIso8601String(),
      "status": success ? "Success" : "Failure",
      "therapistId": widget.doctor["uid"],
      "slotId": widget.slotId,
      "meta": {
        "provider": _paymentMethod == "Mobile Money" ? provider : null,
        "phoneNumber": _paymentMethod == "Mobile Money"
            ? phoneController.text
            : null,
        "cardNumber": _paymentMethod == "Bank Transfer"
            ? cardNumberController.text
            : null,
        "cardHolder": _paymentMethod == "Bank Transfer"
            ? cardHolderController.text
            : null,
        "expiryDate": _paymentMethod == "Bank Transfer"
            ? expiryController.text
            : null,
        "cvv": _paymentMethod == "Bank Transfer" ? cvvController.text : null,
        "saved": savePayment,
      },
    });

    final therapistRef = FirebaseFirestore.instance
        .collection("therapists")
        .doc(widget.doctor["uid"]);

    if (success) {
      final slotDoc = await therapistRef
          .collection("availability")
          .doc(widget.slotId)
          .get();
      final slotData = slotDoc.exists ? slotDoc.data()! : <String, dynamic>{};

      await FirebaseFirestore.instance.collection("appointments").add({
        "therapistId": widget.doctor["uid"],
        "slotId": widget.slotId,
        "userId": FirebaseAuth.instance.currentUser?.uid,
        "doctorName": widget.doctor["name"],
        "specialty": widget.doctor["specialty"],
        "profileImage": widget.doctor["image"],
        "date": slotData["date"] ?? "",
        "time": slotData["time"] ?? "",
        "txnId": txnId,
        "amount": amount,
        "paymentMethod": _paymentMethod,
        "status": "booked",
        "createdAt": Timestamp.fromDate(now),
      });

      try {
        await therapistRef.collection("availability").doc(widget.slotId).update(
          {"status": "booked"},
        );
      } catch (_) {}
    }

    // Show result
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(success ? "Payment Successful" : "Payment Failed"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText("Transaction ID: $txnId"),
            const SizedBox(height: 6),
            Text("Amount: MWK ${amount.toStringAsFixed(0)}"),
            Text("Date: ${now.toLocal()}"),
            Text("Status: ${success ? "Success ✅" : "Failure ❌"}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (success) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const MainScreen2(initialIndex: 2),
                  ),
                );
              }
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // IMPORTANT: do NOT call _setDefaults() here. It was causing the freeze.
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 4,
        centerTitle: true,
        title: Image.asset("images/PayChangu_Logo.png", height: 40),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _amountCard(),
            const SizedBox(height: 20),
            _paymentTabs(),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: _paymentMethod == "Mobile Money"
                  ? _mobileMoneyForm()
                  : _bankTransferForm(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Checkbox(
                  value: savePayment,
                  onChanged: (val) =>
                      setState(() => savePayment = val ?? false),
                ),
                const Expanded(child: Text("Save for future payments")),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.lock),
              label: Text("Pay MWK ${amount.toStringAsFixed(0)}"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _processPayment,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _amountCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Amount",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 6),
                Text(
                  "Payable",
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
            Text(
              "MWK ${amount.toStringAsFixed(0)}",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentTabs() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _tabButton("Mobile Money", [
            "images/Airtel-Logo.png",
            "images/mpamba.png",
          ]),
          _tabButton("Bank Transfer", [
            "images/visa.png",
            "images/mastercard.png",
          ]),
        ],
      ),
    );
  }

  Widget _tabButton(String label, List<String> imagePaths) {
    bool isSelected = _paymentMethod == label;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _paymentMethod = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blueAccent : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: imagePaths.map((path) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: CircleAvatar(
                      radius: 10, // smallest size as requested
                      backgroundColor: Colors.white,
                      backgroundImage: AssetImage(path),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black54,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mobileMoneyForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Mobile Money Provider",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: provider,
          items: const [
            DropdownMenuItem(
              value: "Airtel Money",
              child: Text("Airtel Money"),
            ),
            DropdownMenuItem(value: "TNM Mpamba", child: Text("TNM Mpamba")),
          ],
          onChanged: (val) {
            setState(() {
              provider = val ?? provider;
              _setDefaults(); // safely update phoneController
            });
          },
          validator: (val) =>
              val == null || val.isEmpty ? "Select provider" : null,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.sim_card),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: phoneController,
          decoration: const InputDecoration(
            labelText: "Phone Number",
            hintText: "e.g. 0991234567",
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.phone),
          ),
          keyboardType: TextInputType.phone,
          validator: (val) =>
              val == null || val.isEmpty ? "Enter phone number" : null,
        ),
      ],
    );
  }

  Widget _bankTransferForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Bank Transfer / Card Payment",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: cardNumberController,
          decoration: const InputDecoration(
            labelText: "Card Number",
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.credit_card),
          ),
          keyboardType: TextInputType.number,
          validator: (val) =>
              val == null || val.isEmpty ? "Enter card number" : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: cardHolderController,
          decoration: const InputDecoration(
            labelText: "Card Holder",
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
          validator: (val) =>
              val == null || val.isEmpty ? "Enter card holder" : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: expiryController,
          decoration: const InputDecoration(
            labelText: "Expiry Date (MM/YY)",
            border: OutlineInputBorder(),
          ),
          validator: (val) =>
              val == null || val.isEmpty ? "Enter expiry date" : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: cvvController,
          decoration: const InputDecoration(
            labelText: "CVV",
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          validator: (val) => val == null || val.isEmpty ? "Enter CVV" : null,
        ),
      ],
    );
  }
}
