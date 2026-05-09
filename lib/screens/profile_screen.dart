// FILE: lib/screens/profile_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {
  final _formKey =
      GlobalKey<FormState>();

  final firstNameController =
      TextEditingController();

  final lastNameController =
      TextEditingController();

  final emailController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final dobController =
      TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  /// VALID STATES
  bool firstNameValid = true;
  bool lastNameValid = true;
  bool emailValid = true;
  bool phoneValid = true;

  /// ERROR TEXTS
  String? firstNameError;
  String? lastNameError;
  String? emailError;
  String? phoneError;

  @override
  void initState() {
    super.initState();

    loadUserData();

    firstNameController
        .addListener(
      validateFirstName,
    );

    lastNameController
        .addListener(
      validateLastName,
    );

    emailController.addListener(
      validateEmail,
    );

    phoneController.addListener(
      validatePhone,
    );
  }

  Future<void> loadUserData() async {
    try {
      final user =
          FirebaseAuth
              .instance.currentUser;

      if (user == null) return;

      final doc =
          await FirebaseFirestore
              .instance
              .collection(
                "users",
              )
              .doc(user.uid)
              .get();

      if (doc.exists) {
        final data =
            doc.data()!;

        firstNameController.text =
            data["firstName"] ??
                "";

        lastNameController.text =
            data["lastName"] ??
                "";

        emailController.text =
            data["email"] ??
                user.email ??
                "";

        phoneController.text =
            data["phone"] ??
                "";

        dobController.text =
            data["dob"] ?? "";
      } else {
        emailController.text =
            user.email ?? "";
      }
    } catch (e) {
      debugPrint(
        "Profile Load Error: $e",
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  /// =========================
  /// LIVE VALIDATIONS
  /// =========================

  void validateFirstName() {
    final text =
        firstNameController.text
            .trim();

    if (text.isEmpty) {
      setState(() {
        firstNameValid = false;
        firstNameError =
            "First name required";
      });
      return;
    }

    if (!RegExp(
      r'^[a-zA-Z ]+$',
    ).hasMatch(text)) {
      setState(() {
        firstNameValid = false;
        firstNameError =
            "Only alphabets allowed";
      });
    } else {
      setState(() {
        firstNameValid = true;
        firstNameError = null;
      });
    }
  }

  void validateLastName() {
    final text =
        lastNameController.text
            .trim();

    if (text.isEmpty) {
      setState(() {
        lastNameValid = false;
        lastNameError =
            "Last name required";
      });
      return;
    }

    if (!RegExp(
      r'^[a-zA-Z ]+$',
    ).hasMatch(text)) {
      setState(() {
        lastNameValid = false;
        lastNameError =
            "Only alphabets allowed";
      });
    } else {
      setState(() {
        lastNameValid = true;
        lastNameError = null;
      });
    }
  }

  void validateEmail() {
    final text =
        emailController.text
            .trim();

    if (text.isEmpty) {
      setState(() {
        emailValid = false;
        emailError =
            "Email required";
      });
      return;
    }

    if (!RegExp(
      r'^[^@]+@[^@]+\.[^@]+$',
    ).hasMatch(text)) {
      setState(() {
        emailValid = false;
        emailError =
            "Enter valid email";
      });
    } else {
      setState(() {
        emailValid = true;
        emailError = null;
      });
    }
  }

  void validatePhone() {
    final text =
        phoneController.text
            .trim();

    if (text.isEmpty) {
      setState(() {
        phoneValid = false;
        phoneError =
            "Phone required";
      });
      return;
    }

    if (!RegExp(
      r'^[0-9]{10}$',
    ).hasMatch(text)) {
      setState(() {
        phoneValid = false;
        phoneError =
            "Enter 10 digit number";
      });
    } else {
      setState(() {
        phoneValid = true;
        phoneError = null;
      });
    }
  }

  /// =========================
  /// DOB PICKER
  /// =========================

  Future<void> pickDOB() async {
    DateTime initialDate =
        DateTime(2000);

    try {
      if (dobController
          .text
          .isNotEmpty) {
        initialDate =
            DateFormat(
          "dd/MM/yyyy",
        ).parse(
          dobController.text,
        );
      }
    } catch (_) {}

    final picked =
        await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate:
          DateTime(1950),
      lastDate:
          DateTime.now(),
    );

    if (picked != null) {
      dobController.text =
          DateFormat(
        'dd/MM/yyyy',
      ).format(picked);

      setState(() {});
    }
  }

  /// =========================
  /// SAVE PROFILE
  /// =========================

  Future<void> saveProfile() async {
    validateFirstName();
    validateLastName();
    validateEmail();
    validatePhone();

    if (!firstNameValid ||
        !lastNameValid ||
        !emailValid ||
        !phoneValid) {
      return;
    }

    if (dobController.text
        .trim()
        .isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Please select DOB",
          ),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final user =
          FirebaseAuth
              .instance.currentUser;

      if (user == null) return;

      final fullName =
          "${firstNameController.text.trim()} ${lastNameController.text.trim()}";

      /// UPDATE AUTH
      await user.updateDisplayName(
        fullName,
      );

      /// UPDATE EMAIL
      if (emailController.text
              .trim() !=
          user.email) {
        await user.verifyBeforeUpdateEmail(
          emailController.text
              .trim(),
        );
      }

      /// UPDATE FIRESTORE
      await FirebaseFirestore
          .instance
          .collection(
            "users",
          )
          .doc(user.uid)
          .set({
        "firstName":
            firstNameController.text
                .trim(),

        "lastName":
            lastNameController.text
                .trim(),

        "email":
            emailController.text
                .trim(),

        "phone":
            phoneController.text
                .trim(),

        "dob":
            dobController.text
                .trim(),

        "updatedAt":
            Timestamp.now(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          backgroundColor:
              Colors.green,
          content: Text(
            "Profile Updated Successfully",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor:
              Colors.red,
          content: Text(
            "Error: $e",
          ),
        ),
      );
    }

    setState(() {
      isSaving = false;
    });
  }

  /// =========================
  /// CUSTOM INPUT FIELD
  /// =========================

  Widget inputField({
    required String title,
    required String hint,
    required IconData icon,
    required TextEditingController
        controller,
    required bool isValid,
    String? errorText,
    TextInputType keyboardType =
        TextInputType.text,
    List<TextInputFormatter>?
        inputFormatters,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight:
                FontWeight.bold,
          ),
        ),

        const SizedBox(
          height: 12,
        ),

        TextField(
          controller: controller,

          keyboardType:
              keyboardType,

          inputFormatters:
              inputFormatters,

          readOnly: readOnly,

          onTap: onTap,

          style: const TextStyle(
            fontSize: 17,
            fontWeight:
                FontWeight.w500,
          ),

          decoration: InputDecoration(
            hintText: hint,

            errorText: errorText,

            prefixIcon: Icon(
              icon,
              color:
                  isValid
                      ? Colors
                          .deepPurple
                      : Colors.red,
            ),

            filled: true,
            fillColor: Colors.white,

            contentPadding:
                const EdgeInsets.symmetric(
              vertical: 20,
            ),

            border:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(
                22,
              ),
              borderSide:
                  BorderSide.none,
            ),

            enabledBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(
                22,
              ),

              borderSide: BorderSide(
                color:
                    isValid
                        ? Colors
                            .grey
                            .shade300
                        : Colors.red,

                width: 1.5,
              ),
            ),

            focusedBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(
                22,
              ),

              borderSide: BorderSide(
                color:
                    isValid
                        ? Colors.green
                        : Colors.red,

                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final fullName =
        "${firstNameController.text} ${lastNameController.text}"
            .trim();

    return Scaffold(
      backgroundColor:
          const Color(0xfff6f4fb),

      appBar: AppBar(
        backgroundColor:
            const Color(
          0xfff6f4fb,
        ),

        elevation: 0,

        centerTitle: true,

        title: const Text(
          "My Profile",
          style: TextStyle(
            color: Colors.black,
            fontWeight:
                FontWeight.bold,
            fontSize: 28,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding:
                  const EdgeInsets.all(
                20,
              ),

              child: Column(
                children: [
                  /// PROFILE CARD
                  Container(
                    width:
                        double.infinity,

                    padding:
                        const EdgeInsets
                            .all(
                      30,
                    ),

                    decoration:
                        BoxDecoration(
                      gradient:
                          const LinearGradient(
                        colors: [
                          Color(
                            0xff673ab7,
                          ),
                          Color(
                            0xff8e67ff,
                          ),
                        ],
                      ),

                      borderRadius:
                          BorderRadius.circular(
                        36,
                      ),
                    ),

                    child: Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,

                          decoration:
                              BoxDecoration(
                            color: Colors
                                .white
                                .withValues(
                              alpha:
                                  0.16,
                            ),

                            shape:
                                BoxShape
                                    .circle,
                          ),

                          child:
                              const Icon(
                            Icons.person,
                            color: Colors
                                .white,
                            size: 68,
                          ),
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        Text(
                          fullName
                                  .isEmpty
                              ? "User"
                              : fullName,

                          textAlign:
                              TextAlign
                                  .center,

                          style:
                              const TextStyle(
                            color: Colors
                                .white,
                            fontSize:
                                28,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        Text(
                          emailController
                              .text,

                          style:
                              const TextStyle(
                            color: Colors
                                .white70,
                            fontSize:
                                16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  /// FIRST NAME
                  inputField(
                    title:
                        "First Name",

                    hint:
                        "Enter first name",

                    icon:
                        Icons.person,

                    controller:
                        firstNameController,

                    isValid:
                        firstNameValid,

                    errorText:
                        firstNameError,

                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(
                          r'[a-zA-Z ]',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  /// LAST NAME
                  inputField(
                    title:
                        "Last Name",

                    hint:
                        "Enter last name",

                    icon:
                        Icons.badge,

                    controller:
                        lastNameController,

                    isValid:
                        lastNameValid,

                    errorText:
                        lastNameError,

                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(
                          r'[a-zA-Z ]',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  /// EMAIL
                  inputField(
                    title:
                        "Email Address",

                    hint:
                        "Enter email",

                    icon:
                        Icons.email,

                    controller:
                        emailController,

                    isValid:
                        emailValid,

                    errorText:
                        emailError,

                    keyboardType:
                        TextInputType
                            .emailAddress,
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  /// PHONE
                  inputField(
                    title:
                        "Phone Number",

                    hint:
                        "Enter phone number",

                    icon:
                        Icons.phone,

                    controller:
                        phoneController,

                    isValid:
                        phoneValid,

                    errorText:
                        phoneError,

                    keyboardType:
                        TextInputType
                            .number,

                    inputFormatters: [
                      FilteringTextInputFormatter
                          .digitsOnly,

                      LengthLimitingTextInputFormatter(
                        10,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  /// DOB
                  inputField(
                    title:
                        "Date of Birth",

                    hint:
                        "Select DOB",

                    icon:
                        Icons.calendar_month,

                    controller:
                        dobController,

                    isValid: true,

                    readOnly: true,

                    onTap:
                        pickDOB,
                  ),

                  const SizedBox(
                    height: 40,
                  ),

                  /// SAVE BUTTON
                  SizedBox(
                    width:
                        double.infinity,

                    height: 60,

                    child:
                        ElevatedButton(
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors
                                .deepPurple,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),
                        ),
                      ),

                      onPressed:
                          isSaving
                              ? null
                              : saveProfile,

                      child:
                          isSaving
                              ? const CircularProgressIndicator(
                                  color:
                                      Colors.white,
                                )
                              : const Text(
                                  "Save Changes",
                                  style:
                                      TextStyle(
                                    color:
                                        Colors.white,
                                    fontSize:
                                        20,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                    ),
                  ),

                  const SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
    );
  }
}