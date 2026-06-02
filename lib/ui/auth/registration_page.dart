import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ricoins/app_navigation.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  File? _image;
  bool _isLoading = false;
  double _uploadProgress = 0;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Photo selected"),
          backgroundColor: Color(0xFFE94560),
        ),
      );
    }
  }

  Future<void> _registerUser() async {
    final String nickname = _nicknameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    if (nickname.isEmpty || email.isEmpty || password.isEmpty || _image == null) {
      _showToast("Please fill all fields and select an avatar");
      return;
    }

    if (password != _confirmPasswordController.text) {
      _showToast("Passwords do not match");
      return;
    }

    if (password.length < 6) {
      _showToast("Password must be at least 6 characters");
      return;
    }

    setState(() => _isLoading = true);
    try {
      print("Step 1: Creating user account...");
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      String uid = userCredential.user!.uid;
      print("Step 2: User created with UID: $uid");

      print("Step 3: Uploading avatar...");
      Reference storageRef = FirebaseStorage.instance.ref().child(
        'user_persons/$uid/avatar.png',
      );
      UploadTask uploadTask = storageRef.putFile(_image!);

      uploadTask.snapshotEvents.listen((event) {
        setState(() {
          _uploadProgress = event.bytesTransferred / event.totalBytes;
        });
      });

      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      print("Step 4: Avatar uploaded: $downloadUrl");

      print("Step 5: Saving user data to Firestore...");
      try {
        await FirebaseFirestore.instance.collection('user_persons').doc(uid).set({
          'nickname': nickname,
          'email': email,
          'avatar': downloadUrl,
          'coins': 0,
          'buying': 0,
          'sales': 0,
          'message': 'Hi',
        });
        print("Step 6: Registration complete!");
      } catch (firestoreError) {
        print("Firestore save error: $firestoreError");
        throw Exception("Failed to save user data: $firestoreError");
      }

      _showToast("Регистрация успешна! Добро пожаловать!");
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppNavigation.home,
          (route) => false,
        );
      }
    } catch (e) {
      print("Registration error: $e");
      String errorMessage = e.toString();

      // Более понятные сообщения об ошибках
      if (errorMessage.contains('email-already-in-use')) {
        errorMessage = "This email is already registered";
      } else if (errorMessage.contains('invalid-email')) {
        errorMessage = "Invalid email format";
      } else if (errorMessage.contains('weak-password')) {
        errorMessage = "Password is too weak";
      } else if (errorMessage.contains('network')) {
        errorMessage = "Network error. Check your internet connection";
      } else if (errorMessage.contains('permission')) {
        errorMessage = "Permission denied. Check Firebase rules";
      }

      _showToast("Error: $errorMessage");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Color(0xFFE94560),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              children: [
                SizedBox(height: 20),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      Color(0xFFE94560),
                      Color(0xFFFF6B9D),
                      Color(0xFFFFA07A),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Join RiCoins today",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                SizedBox(height: 40),
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _image == null
                          ? LinearGradient(
                              colors: [
                                Color(0xFFE94560),
                                Color(0xFFFF6B9D),
                              ],
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFE94560).withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                      image: _image != null
                          ? DecorationImage(
                              image: FileImage(_image!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _image == null
                        ? Icon(
                            Icons.add_a_photo_rounded,
                            color: Colors.white,
                            size: 40,
                          )
                        : null,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Tap to select avatar",
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),
                SizedBox(height: 30),
                _buildTextField(
                  controller: _nicknameController,
                  hint: "Nickname",
                  icon: Icons.person_outline,
                ),
                SizedBox(height: 16),
                _buildTextField(
                  controller: _emailController,
                  hint: "Email",
                  icon: Icons.email_outlined,
                ),
                SizedBox(height: 16),
                _buildTextField(
                  controller: _passwordController,
                  hint: "Password",
                  icon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.white60,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                SizedBox(height: 16),
                _buildTextField(
                  controller: _confirmPasswordController,
                  hint: "Confirm Password",
                  icon: Icons.lock_outline,
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.white60,
                    ),
                    onPressed: () {
                      setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                    },
                  ),
                ),
                if (_isLoading) ...[
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        LinearProgressIndicator(
                          value: _uploadProgress,
                          backgroundColor: Color(0xFF16213E),
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE94560)),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "${(_uploadProgress * 100).toInt()}%",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFE94560),
                        Color(0xFFFF6B9D),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFE94560).withOpacity(0.5),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      "Register",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    "Already have an account? Login",
                    style: TextStyle(
                      color: Color(0xFFE94560),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF16213E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(0xFFE94560).withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE94560).withOpacity(0.2),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white60),
          prefixIcon: Icon(icon, color: Color(0xFFE94560)),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }
}