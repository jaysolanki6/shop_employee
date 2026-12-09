import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_employee/dashboard.dart';

class Signin extends StatefulWidget {
  const Signin({super.key});

  @override
  State<Signin> createState() => _SignupState();
}

class _SignupState extends State<Signin> {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  var e, p;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Signin"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                  controller: email,
                  decoration: const InputDecoration(hintText: "Enter Email")),
              TextFormField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(hintText: "Enter Pass")),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () {
                    e = email.text.toString();
                    p = password.text.toString();
                    signindata(e, p);
                  },
                  child: const Text("Signin")),
            ],
          ),
        ),
      ),
    );
  }

  void signindata(e, p) async {
    var url = "https://shivaay.us.cc/Project2/user_login.php";
    var url2 = Uri.parse(url);
    var resp = await http.post(url2, body: {
      "email": e,
      "password": p,
    });

    var data = json.decode(resp.body);
    if (data == 0) {
      print("Login Fail");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login Failed. Please check credentials.")),
      );
    } else {
      print("Login Success");
      
      // Store credentials in SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('email', e);
      await prefs.setString('password', p);

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const dashboard()));
    }
  }
}
