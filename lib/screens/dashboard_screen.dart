import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'add_details_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';
// import 'screens/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int currentIndex = 0;

  DateTime selectedDate = DateTime.now();

  // 🔹 Pick Month & Year
  Future<void> _pickMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: "Select Month & Year",
      fieldLabelText: "Month/Year",
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked != null) {
      setState(() {
        selectedDate = DateTime(picked.year, picked.month);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    User? user = _auth.currentUser;
    if (user == null) {
      return const Center(child: Text("User not logged in"));
    }

    CollectionReference transactionsRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('transactions');

    DateTime startOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    DateTime endOfMonth = DateTime(
      selectedDate.year,
      selectedDate.month + 1,
      0,
      23,
      59,
      59,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// 🔹 TOP CARD
              StreamBuilder<QuerySnapshot>(
                stream: transactionsRef
                    .where(
                      'timestamp',
                      isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth),
                    )
                    .where(
                      'timestamp',
                      isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth),
                    )
                    .snapshots(),
                builder: (context, snapshot) {
                  double income = 0;
                  double expenses = 0;

                  if (snapshot.hasData) {
                    for (var doc in snapshot.data!.docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      final amount = (data['amount'] ?? 0).toDouble();
                      final type = data['type'];

                      if (type == 'income') {
                        income += amount;
                      } else {
                        expenses += amount;
                      }
                    }
                  }

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff00c6ff), Color(0xff0072ff)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Money Canvas",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            /// MONTH PICKER
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Current Month",
                                  style: TextStyle(color: Colors.white70),
                                ),
                                GestureDetector(
                                  onTap: () => _pickMonth(context),
                                  child: Text(
                                    "${selectedDate.month}/${selectedDate.year}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            /// TOTALS
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "Income\n৳${income.toStringAsFixed(0)}",
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Expenses\n৳${expenses.toStringAsFixed(0)}",
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              /// 🔹 TRANSACTIONS HEADER
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Recent Transactions",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 10),

              /// 🔹 TRANSACTIONS LIST
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: transactionsRef
                      .where(
                        'timestamp',
                        isGreaterThanOrEqualTo: Timestamp.fromDate(
                          startOfMonth,
                        ),
                      )
                      .where(
                        'timestamp',
                        isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth),
                      )
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Center(child: Text("No transactions found"));
                    }

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data() as Map<String, dynamic>;

                        final title = data['title'];
                        final amount = (data['amount'] ?? 0).toDouble();
                        final type = data['type'];
                        final timestamp = (data['timestamp'] as Timestamp)
                            .toDate();

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            onLongPress: () => _showEditDelete(context, doc),
                            leading: const CircleAvatar(
                              backgroundColor: Colors.grey,
                              child: Text(
                                "৳",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(title),
                            subtitle: Text(
                              "${timestamp.day}/${timestamp.month}/${timestamp.year}",
                            ),
                            trailing: Text(
                              "${type == 'income' ? '' : '-'}৳${amount.toStringAsFixed(0)}",
                              style: TextStyle(
                                color: type == 'income'
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      /// 🔹 BOTTOM NAV
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.home, color: Colors.blue),
                onPressed: () {},
              ),
              IconButton(icon: const Icon(Icons.bar_chart), onPressed: () {}),
              const SizedBox(width: 40),
              IconButton(
                icon: const Icon(Icons.description),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ReportScreen()),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.person),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      /// 🔹 FAB
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddDetailsScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  /// 🔹 EDIT / DELETE SHEET
  void _showEditDelete(BuildContext context, QueryDocumentSnapshot doc) {
    final controller = TextEditingController(text: doc['amount'].toString());

    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Edit Amount"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                await doc.reference.update({
                  'amount': double.parse(controller.text),
                });
                Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
            TextButton(
              onPressed: () async {
                await doc.reference.delete();
                Navigator.pop(context);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}
