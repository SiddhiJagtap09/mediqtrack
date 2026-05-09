import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final dobController = TextEditingController();

  bool isPasswordVisible = false;
  bool isLoading = false;

  bool firstNameValid = true;
  bool lastNameValid = true;
  bool emailValid = true;
  bool phoneValid = true;
  bool passwordValid = true;

  String? firstNameError;
  String? lastNameError;
  String? emailError;
  String? phoneError;
  String? passwordError;

  @override
  void initState() {
    super.initState();

    firstNameController.addListener(
      validateFirstName,
    );

    lastNameController.addListener(
      validateLastName,
    );

    emailController.addListener(
      validateEmail,
    );

    phoneController.addListener(
      validatePhone,
    );

    passwordController.addListener(
      validatePassword,
    );
  }

  void validateFirstName() {
    final text = firstNameController.text.trim();

    if (text.isEmpty) {
      setState(() {
        firstNameValid = true;
        firstNameError = null;
      });
      return;
    }

    if (!RegExp(
      r'^[a-zA-Z]+$',
    ).hasMatch(text)) {
      setState(() {
        firstNameValid = false;
        firstNameError = "Only alphabets allowed";
      });
    } else {
      setState(() {
        firstNameValid = true;
        firstNameError = null;
      });
    }
  }

  void validateLastName() {
    final text = lastNameController.text.trim();

    if (text.isEmpty) {
      setState(() {
        lastNameValid = true;
        lastNameError = null;
      });
      return;
    }

    if (!RegExp(
      r'^[a-zA-Z]+$',
    ).hasMatch(text)) {
      setState(() {
        lastNameValid = false;
        lastNameError = "Only alphabets allowed";
      });
    } else {
      setState(() {
        lastNameValid = true;
        lastNameError = null;
      });
    }
  }

  void validateEmail() {
    final text = emailController.text.trim();

    if (text.isEmpty) {
      setState(() {
        emailValid = true;
        emailError = null;
      });
      return;
    }

    if (!RegExp(
      r'^[^@]+@[^@]+\.[^@]+$',
    ).hasMatch(text)) {
      setState(() {
        emailValid = false;
        emailError = "Enter valid email";
      });
    } else {
      setState(() {
        emailValid = true;
        emailError = null;
      });
    }
  }

  void validatePhone() {
    final text = phoneController.text.trim();

    if (text.isEmpty) {
      setState(() {
        phoneValid = true;
        phoneError = null;
      });
      return;
    }

    if (!RegExp(
      r'^[0-9]{10}$',
    ).hasMatch(text)) {
      setState(() {
        phoneValid = false;
        phoneError = "Enter 10 digit number";
      });
    } else {
      setState(() {
        phoneValid = true;
        phoneError = null;
      });
    }
  }

  void validatePassword() {
    final text = passwordController.text;

    if (text.isEmpty) {
      setState(() {
        passwordValid = true;
        passwordError = null;
      });
      return;
    }

    bool valid = text.length >= 6 &&
        text.contains(
          RegExp(r'[A-Z]'),
        ) &&
        text.contains(
          RegExp(r'[0-9]'),
        );

    if (!valid) {
      setState(() {
        passwordValid = false;
        passwordError = "Min 6 char, 1 capital & number";
      });
    } else {
      setState(() {
        passwordValid = true;
        passwordError = null;
      });
    }
  }

  Future<void> pickDOB() async {
    DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      dobController.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  void clearForm() {
    firstNameController.clear();
    lastNameController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    dobController.clear();
  }

  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      await userCredential.user!.updateDisplayName(
        "${firstNameController.text.trim()} ${lastNameController.text.trim()}",
      );
      await FirebaseFirestore.instance
          .collection('users')
          .doc(
            userCredential.user!.uid,
          )
          .set({
        'firstName': firstNameController.text.trim(),
        'lastName': lastNameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'dob': dobController.text.trim(),
        'role': 'user',
        'createdAt': Timestamp.now(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Account Created Successfully",
          ),
        ),
      );

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message ?? "Registration failed",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  InputDecoration buildDecoration({
    required String hint,
    required IconData icon,
    required bool isValid,
    String? errorText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      errorText: errorText,
      prefixIcon: Icon(
        icon,
        color: isValid ? Colors.deepPurple : Colors.red,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: isValid ? Colors.grey.shade300 : Colors.red,
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: isValid ? Colors.green : Colors.red,
          width: 2,
        ),
      ),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    dobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f4fb),
      appBar: AppBar(
        backgroundColor: const Color(0xfff6f4fb),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Create Account",
          style: TextStyle(
            color: Colors.black,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Container(
                padding: const EdgeInsets.all(
                  24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    28,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(
                        0.05,
                      ),
                      blurRadius: 18,
                      offset: const Offset(
                        0,
                        6,
                      ),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: firstNameController,
                      decoration: buildDecoration(
                        hint: "First Name",
                        icon: Icons.person,
                        isValid: firstNameValid,
                        errorText: firstNameError,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: lastNameController,
                      decoration: buildDecoration(
                        hint: "Last Name",
                        icon: Icons.badge,
                        isValid: lastNameValid,
                        errorText: lastNameError,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: emailController,
                      decoration: buildDecoration(
                        hint: "Email",
                        icon: Icons.email,
                        isValid: emailValid,
                        errorText: emailError,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.number,
                      decoration: buildDecoration(
                        hint: "Phone",
                        icon: Icons.phone,
                        isValid: phoneValid,
                        errorText: phoneError,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: dobController,
                      readOnly: true,
                      onTap: pickDOB,
                      decoration: buildDecoration(
                        hint: "Date of Birth",
                        icon: Icons.calendar_today,
                        isValid: true,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: passwordController,
                      obscureText: !isPasswordVisible,
                      decoration: buildDecoration(
                        hint: "Password",
                        icon: Icons.lock,
                        isValid: passwordValid,
                        errorText: passwordError,
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              18,
                            ),
                          ),
                        ),
                        onPressed: isLoading ? null : registerUser,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Register",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: clearForm,
                      child: const Text(
                        "Clear Form",
                        style: TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
