import 'package:flutter/material.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      appBar: AppBar(centerTitle:true,
          backgroundColor:Colors.white,
          title: Text("Settings",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),)),
      body: Center(
        child: Text("App settings"),
      ),
    );
  }
}
