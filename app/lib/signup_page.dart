import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'login_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _roll = TextEditingController();
  final _pass = TextEditingController();
  String msg='';

  Future<void> _signup() async {
    final resp = await http.post(
      Uri.parse('http://localhost:5000/signup'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'rollNumber': _roll.text.trim(), 'password': _pass.text}),
    );
    if (resp.statusCode == 200) {
      setState(()=>msg='Signup successful. Redirecting to login...');
      await Future.delayed(const Duration(milliseconds:700));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
    } else {
      setState(()=>msg=resp.body);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signup')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextField(controller: _roll, decoration: const InputDecoration(labelText: 'Roll Number')),
          TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _signup, child: const Text('Signup')),
          const SizedBox(height: 10),
          Text(msg, style: const TextStyle(color: Colors.green)),
          TextButton(onPressed: ()=> Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())), child: const Text('Already have account? Login')),
        ]),
      ),
    );
  }
}