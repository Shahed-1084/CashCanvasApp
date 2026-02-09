import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'otp_screen.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({Key? key}) : super(key: key);

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isLoading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }

    setState(() => isLoading = true);

    String phoneNumber = "+880${phoneController.text.trim()}";

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (_) {},
      verificationFailed: (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message ?? "Failed")));
      },
      codeSent: (verificationId, _) async {
        final PhoneAuthCredential? credential =
            await Navigator.push<PhoneAuthCredential>(
              context,
              MaterialPageRoute(
                builder: (_) => OtpScreen(verificationId: verificationId),
              ),
            );

        if (credential == null) {
          setState(() => isLoading = false);
          return;
        }

        try {
          // 🔹 CREATE EMAIL ACCOUNT
          UserCredential userCredential = await _auth
              .createUserWithEmailAndPassword(
                email: emailController.text.trim(),
                password: passwordController.text.trim(),
              );

          // 🔹 LINK PHONE CREDENTIAL
          await userCredential.user!.linkWithCredential(credential);

          // 🔹 SAVE USER DATA
          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set({
                'fullName': fullNameController.text.trim(),
                'email': emailController.text.trim(),
                'phone': phoneNumber,
                'createdAt': FieldValue.serverTimestamp(),
              });

          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
        } on FirebaseAuthException catch (e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.message ?? "Error")));
        }
      },
      codeAutoRetrievalTimeout: (_) {},
    );

    setState(() => isLoading = false);
  }

  // 🔹 UI UNCHANGED BELOW
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                Center(
                  child: Column(
                    children: const [
                      Icon(
                        Icons.account_balance_wallet,
                        size: 60,
                        color: Colors.teal,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Create Account",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Start your financial journey today",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                _buildTextField("Full Name", fullNameController, Icons.person),
                _buildTextField("Email Address", emailController, Icons.email),
                _buildPhoneField(),
                _buildTextField(
                  "Password",
                  passwordController,
                  Icons.lock,
                  isPassword: true,
                ),
                _buildTextField(
                  "Confirm Password",
                  confirmPasswordController,
                  Icons.lock,
                  isPassword: true,
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: isLoading ? null : _sendOtp,
                  child: Container(
                    height: 55,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Colors.teal, Colors.purple],
                      ),
                    ),
                    child: Center(
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Sign Up",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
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
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        validator: (v) => v!.isEmpty ? "This field is required" : null,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: phoneController,
        keyboardType: TextInputType.phone,
        validator: (v) => v!.length < 8 ? "Enter valid phone number" : null,
        decoration: InputDecoration(
          prefixIcon: const Padding(
            padding: EdgeInsets.all(12),
            child: Text("+880"),
          ),
          labelText: "Phone Number",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
