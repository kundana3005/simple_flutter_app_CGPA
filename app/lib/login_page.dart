import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'signup_page.dart';
import 'home_page.dart';
import 'services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _roll = TextEditingController();
  final _pass = TextEditingController();
  String err='';

  Future<void> _login() async {
    final resp = await http.post(
      Uri.parse('http://localhost:5000/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'rollNumber': _roll.text.trim(), 'password': _pass.text}),
    );
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      final token = data['token'];
      await AuthService.saveToken(token);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(studentData: data,token: token)));
    } else {
      setState(()=> err = resp.body);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextField(controller: _roll, decoration: const InputDecoration(labelText: 'Roll Number')),
          TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _login, child: const Text('Login')),
          TextButton(onPressed: ()=> Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignupPage())), child: const Text('New user? Signup')),
          const SizedBox(height: 10),
          Text(err, style: const TextStyle(color: Colors.red)),
        ]),
      ),
    );
  }
}