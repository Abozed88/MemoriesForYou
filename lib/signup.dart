import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'dart:convert' as convert;
import 'package:notes_for_you/home.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final GlobalKey<FormState> _formkey = GlobalKey();
  final _emailcontroller = TextEditingController();
  final _pwdcontroller = TextEditingController();
  final _namecontroller = TextEditingController();

  @override
  void dispose() {
    _emailcontroller.dispose();
    _pwdcontroller.dispose();
    _namecontroller.dispose();
    super.dispose();
  }

  String _text = "";
  bool _loading = false;
  bool _obsecure = true;

  void adduser() async {
    // Check for mounted widget before async gap
    if (!mounted) return;
    setState(() {
      _loading = true;
      _text = ""; // Clear previous error messages
    });

    String email = _emailcontroller.text;
    String pwd = _pwdcontroller.text;
    String name = _namecontroller.text;
    final EncryptedSharedPreferences encryptedData = EncryptedSharedPreferences();

    try {
      final url = Uri.parse('http://mazabouzeid.atwebpages.com/public/adduser.php');
      final response = await http.post(
          url,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: convert.jsonEncode(
              <String, String>{'email': email, 'password': pwd, 'uname': name}))
          .timeout(const Duration(seconds: 15));

      // Use `mounted` check before using context after async gap
      if (!mounted) return;

      // FIXED: Use curly braces to group statements
      if (response.body == 'done') {
        await encryptedData.setString('mykey', _emailcontroller.text);
        // FIXED: Use pushAndRemoveUntil to clear navigation stack
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const Home()),
                (Route<dynamic> route) => false);
      } else {
        // Handle other responses from the server, e.g., 'email already exists'
        setState(() {
          _text = response.body; // Show the actual error from the server
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _text = "Something went wrong! Check your connection.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery
        .of(context)
        .size
        .width;
    // FIXED: Removed the MaterialApp wrapper
    return Scaffold(
      appBar: AppBar(
        title:
        const Text(
            "Memories For You", style: TextStyle(fontWeight: FontWeight.bold)),
        // The leading icon color will be handled by the theme
        leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back_sharp)),
      ),
      body: SingleChildScrollView(
        child: Center(
            child: Form(
                key: _formkey,
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    const Text("Sign up",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        )),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 50,
                      width: width * 0.8,
                      child: TextFormField(
                        controller: _emailcontroller,
                        decoration: InputDecoration(
                          // FIXED: Removed hardcoded colors and borders
                          hintText: "Enter your email",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "*required*";
                          }
                          if (!value.contains("@") || !value.contains(".com")) {
                            return "should look like '*******@***.com'";
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 50,
                      width: width * 0.8,
                      child: TextFormField(
                        controller: _pwdcontroller,
                        obscureText: _obsecure,
                        decoration: InputDecoration(
                          hintText: "Enter your password",
                          // The icon color will be handled by the theme
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obsecure ? Icons.visibility_off : Icons
                                  .visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _obsecure = !_obsecure; // toggle state
                              });
                            },
                          ),
                          // FIXED: Removed hardcoded colors and borders
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "*required*";
                          }
                          if (value.length > 30) {
                            return "should be less than or equal 30 chars";
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 50,
                      width: width * 0.8,
                      child: TextFormField(
                        controller: _namecontroller,
                        decoration: InputDecoration(
                          // FIXED: Removed hardcoded colors and borders
                          hintText: "Enter your name",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "*required*";
                          }
                          return null; // A validator must always return null on success
                        },
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () {
                        if (_formkey.currentState!.validate()) {
                          adduser();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 12),
                        // FIXED: Removed hardcoded border side
                      ),
                      child: const Text("Sign up",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                    SizedBox(
                      height: 150,
                      width: 150,
                      child: _loading
                          ? const Center(child: CircularProgressIndicator())
                          : Text(_text,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              // Use the theme's error color for error messages
                              color: Theme
                                  .of(context)
                                  .colorScheme
                                  .error)),
                    ),
                  ],
                ))),
      ),
    );
  }
}