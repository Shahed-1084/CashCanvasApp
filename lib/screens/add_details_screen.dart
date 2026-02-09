import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddDetailsScreen extends StatefulWidget {
  const AddDetailsScreen({Key? key}) : super(key: key);

  @override
  State<AddDetailsScreen> createState() => _AddDetailsScreenState();
}

class _AddDetailsScreenState extends State<AddDetailsScreen> {
  bool isExpense = true;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController amountController = TextEditingController();

  final List<Map<String, dynamic>> expenseCategories = [
    {"name": "Food", "icon": Icons.fastfood},
    {"name": "Entertainment", "icon": Icons.movie},
    {"name": "Telephone", "icon": Icons.phone},
    {"name": "Shopping", "icon": Icons.shopping_cart},
    {"name": "Education", "icon": Icons.school},
    {"name": "Beauty", "icon": Icons.brush},
    {"name": "Sport", "icon": Icons.sports_soccer},
    {"name": "Social", "icon": Icons.people},
    {"name": "Transport", "icon": Icons.directions_bus},
    {"name": "Clothing", "icon": Icons.checkroom},
    {"name": "Car", "icon": Icons.directions_car},
    {"name": "Health", "icon": Icons.local_hospital},
    {"name": "Pet", "icon": Icons.pets},
    {"name": "Repair", "icon": Icons.build},
    {"name": "Home", "icon": Icons.home},
    {"name": "Gift", "icon": Icons.card_giftcard},
    {"name": "Snacks", "icon": Icons.local_pizza},
    {"name": "Travel", "icon": Icons.flight},
    {"name": "Others", "icon": Icons.category},
  ];

  void _showAmountDialog(String category) {
    amountController.clear();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add $category"),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Enter amount"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (amountController.text.isEmpty) return;

              double amount = double.parse(amountController.text);
              User user = _auth.currentUser!;

              await _firestore
                  .collection('users')
                  .doc(user.uid)
                  .collection('transactions')
                  .add({
                    "title": category,
                    "category": category,
                    "amount": amount,
                    "type": isExpense ? "expense" : "income",
                    "timestamp": FieldValue.serverTimestamp(),
                  });

              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _addIncome() {
    _showAmountDialog("Income");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Edit"),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: Text("Cancel")),
          ),
        ],
      ),
      body: Column(
        children: [
          // EXPENSE / INCOME TOGGLE
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              height: 45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: Colors.grey.shade300,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => isExpense = true),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isExpense ? Colors.black : Colors.transparent,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          "Expenses",
                          style: TextStyle(
                            color: isExpense ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => isExpense = false),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: !isExpense ? Colors.black : Colors.transparent,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          "Income",
                          style: TextStyle(
                            color: !isExpense ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // BODY
          Expanded(
            child: isExpense
                ? GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                    itemCount: expenseCategories.length,
                    itemBuilder: (context, index) {
                      final item = expenseCategories[index];
                      return GestureDetector(
                        onTap: () => _showAmountDialog(item['name']),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: Colors.grey.shade200,
                              child: Icon(item['icon'], color: Colors.black),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item['name'],
                              style: const TextStyle(fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : Center(
                    child: ElevatedButton(
                      onPressed: _addIncome,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 14,
                        ),
                        backgroundColor: Colors.green,
                      ),
                      child: const Text(
                        "Add Monthly Income",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
