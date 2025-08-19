import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final students = FirebaseFirestore.instance.collection('students');

    return Scaffold(
      backgroundColor: Colors.blue,
      appBar: AppBar(
          centerTitle:true,
          backgroundColor:Colors.white,
          title: Text("Manage Attendance",
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold
            ),
          ),
      ),
      body: StreamBuilder(
        stream: students.snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.docs;

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              var student = data[index];
              var studentData = student.data() as Map<String, dynamic>;


              bool present = studentData.containsKey('present')
                  ? (studentData['present'] ?? false)
                  : false;


              String rollNumber = '';
              if (studentData.containsKey('roll')) {
                rollNumber = studentData['roll'].toString();
              } else {
                rollNumber = 'No Roll';
              }

              return Padding(
                padding: const EdgeInsets.all(0),
                child: Card(
                  child: ListTile(
                  
                    title: Text(studentData['name'] ?? 'No Name'),
                    subtitle: Text("Roll No: $rollNumber"),
                    trailing: Switch(
                      value: present,
                      onChanged: (value) {
                        students.doc(student.id).update({'present': value});
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
