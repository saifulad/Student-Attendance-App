import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final students = FirebaseFirestore.instance.collection('students');

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.blue,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.white,
          title: Text(
            "Students List",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: students.snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data!.docs;

            if (data.isEmpty) {
              return Center(child: Text("No students found"));
            }

            return ListView.builder(
              itemCount: data.length,
              itemBuilder: (context, index) {
                var student = data[index];
                var studentData = student.data() as Map<String, dynamic>;
                String currentName = studentData['name'] ?? '';
                int roll = studentData['roll'] ?? 0;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text("$currentName (Roll: $roll)"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Edit button
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.orange),
                            onPressed: () async {
                              TextEditingController nameController =
                              TextEditingController(text: currentName);
                              TextEditingController rollController =
                              TextEditingController(text: roll.toString());

                              Map<String, dynamic>? result =
                              await showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text("Update Student"),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextField(
                                        controller: nameController,
                                        decoration: InputDecoration(
                                          hintText: "Edit name",
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      TextField(
                                        controller: rollController,
                                        decoration: InputDecoration(
                                          hintText: "Edit roll",
                                        ),
                                        keyboardType: TextInputType.number,
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, null),
                                        child: Text("Cancel")),
                                    TextButton(
                                        onPressed: () {
                                          Navigator.pop(context, {
                                            'name': nameController.text,
                                            'roll': int.tryParse(
                                                rollController.text) ??
                                                roll,
                                          });
                                        },
                                        child: Text("Update")),
                                  ],
                                ),
                              );

                              if (result != null) {
                                await students.doc(student.id).update({
                                  'name': result['name'].trim(),
                                  'roll': result['roll'],
                                });

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          "Student updated ✅")),
                                );
                              }
                            },
                          ),
                          // Delete button
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text("Confirm Delete"),
                                  content: Text(
                                      "Do you want to delete this student?"),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        child: Text("Cancel")),
                                    TextButton(
                                        onPressed: () async {
                                          await students.doc(student.id).delete();
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(SnackBar(
                                              content: Text(
                                                  "Student deleted ✅")));
                                        },
                                        child: Text("Delete")),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
