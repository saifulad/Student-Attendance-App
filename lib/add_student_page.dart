import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddStudentPage extends StatefulWidget {
  const AddStudentPage({super.key});

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  final nameController = TextEditingController();
  final rollController = TextEditingController();

  // Local offline storage
  final List<Map<String, dynamic>> _localStudents = [];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.blue,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.white,
          title: const Text(
            "Add a New Student",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Student Name",
                  labelStyle: TextStyle(color: Colors.grey), // Label color
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),

                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: rollController,
                decoration: InputDecoration(
                  labelText: "Roll Number",
                  labelStyle: TextStyle(color: Colors.grey),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _addStudent,
                  child: const Text(
                    "Add",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold,color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Students List:",
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _localStudents.length,
                  itemBuilder: (context, index) {
                    final student = _localStudents[index];
                    return ListTile(
                      title: Text(student['name']),
                      subtitle: Text("Roll: ${student['roll']}"),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addStudent() async {
    final name = nameController.text.trim();
    final roll = rollController.text.trim();

    if (name.isEmpty || roll.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid data")),
      );
      return;
    }

    // Add to offline list
    setState(() {
      _localStudents.add({'name': name, 'roll': roll});
    });

    // Clear TextFields immediately
    nameController.clear();
    rollController.clear();

    // Add to Firebase (online)
    try {
      await FirebaseFirestore.instance.collection('students').add({
        'name': name,
        'roll': int.tryParse(roll) ?? 0,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Successfully Student Added ")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(" Error: $e")),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    rollController.dispose();
    super.dispose();
  }
}
