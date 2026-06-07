import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'login_page.dart';
import 'services/auth_service.dart';

class HomePage extends StatefulWidget {
  final Map<String, dynamic> studentData;
  final String token;

  const HomePage({super.key, required this.studentData, required this.token});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late List<dynamic> sgpas;
  late String rollNumber;

  @override
  void initState() {
    super.initState();
    fetchStudentData();
    sgpas = List<dynamic>.from(widget.studentData['sgpas'] ?? []);
    rollNumber = widget.studentData['rollNumber'];
  }

  Future<void> fetchStudentData() async {
    try {
      final resp = await http.get(
        Uri.parse('http://localhost:5000/student/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        setState(() {
          rollNumber = data['rollNumber'];
          sgpas = List<dynamic>.from(data['sgpas'] ?? []);
        });
      } else {
        print('Error fetching student: ${resp.body}');
      }
    } catch (e) {
      print('Fetch student error: $e');
    }
  }

  double get cgpa =>
      sgpas.isEmpty ? 0.0 : sgpas.fold(0.0, (a, b) => a + (b as num)) / sgpas.length;

  Future<void> updateSgpas() async {
    final resp = await http.post(
      Uri.parse('http://localhost:5000/update'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${widget.token}',
      },
      body: json.encode({
        'rollNumber': rollNumber,
        'sgpas': sgpas,
      }),
    );
    if (resp.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sgpas updated successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${resp.body}')),
      );
    }
  }

  void showCgpa() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Your CGPA'),
        content: Text(cgpa.toStringAsFixed(2)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }

  void addSgpa() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add SGPA'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'SGPA'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null) {
                setState(() => sgpas.add(val));
                updateSgpas();
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void editSgpa(int index) {
    final controller = TextEditingController(text: sgpas[index].toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit SGPA (Semester ${index + 1})'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Enter new SGPA'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null) {
                setState(() => sgpas[index] = val);
                updateSgpas();
              }
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void deleteSgpa(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete SGPA'),
        content: Text('Remove Semester ${index + 1}?'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => sgpas.removeAt(index));
              updateSgpas();
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void logout() async {
    await AuthService.removeToken();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome $rollNumber'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: addSgpa,
            tooltip: 'Add SGPA',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Your SGPAs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: sgpas.isEmpty
                  ? const Center(child: Text('No SGPA data available'))
                  : ListView.builder(
                      itemCount: sgpas.length,
                      itemBuilder: (context, i) => Card(
                        child: ListTile(
                          title: Text('Semester ${i + 1}'),
                          subtitle: Text('SGPA: ${sgpas[i]}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => editSgpa(i),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteSgpa(i),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
            ElevatedButton(
              onPressed: showCgpa,
              child: const Text('Calculate CGPA'),
            ),
          ],
        ),
      ),
    );
  }
}
