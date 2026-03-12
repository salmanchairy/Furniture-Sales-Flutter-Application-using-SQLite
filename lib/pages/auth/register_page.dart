import 'package:flutter/material.dart';
import '../../services/database_helper.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _user = TextEditingController();
  final _pass = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register User"), backgroundColor: Color(0xFF1A1C2E), foregroundColor: Colors.white),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _user, decoration: InputDecoration(labelText: "Create Username")),
            TextField(controller: _pass, obscureText: true, decoration: InputDecoration(labelText: "Create Password")),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                await DatabaseHelper.instance.register(_user.text, _pass.text, 'user');
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigoAccent, minimumSize: Size(double.infinity, 50)),
              child: Text("REGISTER", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}