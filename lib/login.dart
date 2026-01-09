import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'signup.dart';
import 'dart:convert' as convert;
import 'home.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  @override
  void initState() {
    super.initState();
    checkSaved();
  }

  // This check is fine, but needs to handle context carefully after an async gap.
  void checkSaved() {
    _encryptedData.getString('mykey').then((String mykey) {
      if (mykey.isNotEmpty && mounted) {
        Navigator.of(context)
            .pushReplacement(
            MaterialPageRoute(builder: (context) => const Home()));
      }
    });
  }

  final _formkey = GlobalKey<FormState>();
  final EncryptedSharedPreferences _encryptedData = EncryptedSharedPreferences();
  final _emailcontroller = TextEditingController();
  final _pwdcontroller = TextEditingController();
  String _text = "";
  bool _loading = false;
  bool _obsecure = true;

  @override
  void dispose() {
    _emailcontroller.dispose();
    _pwdcontroller.dispose();
    super.dispose();
  }

  void checkUser() async {
    // Check if mounted before proceeding
    if (!mounted) return;
    setState(() {
      _loading = true;
      _text = "";
    });

    try {
      final url = Uri.parse('http://mazabouzeid.atwebpages.com/public/checkuser.php');
      final response = await http
          .post(url,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: convert.jsonEncode(<String, String>{
            'email': _emailcontroller.text,
            'password': _pwdcontroller.text,
          }))
          .timeout(const Duration(seconds: 15));

      // Check if mounted after async gap before using context
      if (!mounted) return;

      if (response.body == 'done') {
        await _encryptedData.setString('mykey', _emailcontroller.text);
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const Home()));
      } else {
        setState(() {
          _loading = false;
          _text = "Wrong email or password";
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _text = "Connection Error";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery
        .of(context)
        .size
        .width;

    // The Scaffold will now correctly use the theme from main.dart
    return Scaffold(
      appBar: AppBar(
        // The title color is handled by the theme
        title:
        const Text(
            "Memories For You", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Form(
            key: _formkey,
            child: Column(
              children: [
                const SizedBox(height: 40),
                // This text color will be handled by the theme
                const Text("Log In",
                    style:
                    TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  width: width * 0.8,
                  child: TextFormField(
                    controller: _emailcontroller,
                    decoration: InputDecoration(
                      // FIXED: Removed all hardcoded colors and borders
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
                      // FIXED: Removed all hardcoded colors and borders
                      hintText: "Enter your password",
                      // Icon color will be handled by the theme
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obsecure ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _obsecure = !_obsecure;
                          });
                        },
                      ),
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
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    if (_formkey.currentState!.validate()) {
                      checkUser();
                    }
                  },
                  // FIXED: Style is now fully controlled by the theme
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 12),
                  ),
                  // FIXED: Removed hardcoded text color
                  child: const Text("Go",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(
                  height: 30,
                ),
                SizedBox(
                  height: 150,
                  width: 150,
                  child: _loading
                  // The CircularProgressIndicator color is now controlled by the theme
                      ? const Center(child: CircularProgressIndicator())
                  // FIXED: Error text now uses the theme's error color
                      : Text(_text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Theme
                              .of(context)
                              .colorScheme
                              .error,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(
                  height: 20,
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Signup()),
                    );
                  },
                  child: Text(
                    "Don't have an account? Sign up",
                    style: TextStyle(
                      // FIXED: Use the theme's primary color for links
                      color: Theme
                          .of(context)
                          .colorScheme
                          .primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}