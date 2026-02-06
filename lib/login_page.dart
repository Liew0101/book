import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart'; // เพื่อไปหน้ารายการหนังสือ
import 'register_page.dart'; // เพื่อไปหน้าสมัครสมาชิก

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  Future<void> login() async {
    var url = Uri.parse('http://localhost/library_api/login.php');
    var response = await http.post(url, body: {
      'username': _userController.text,
      'password': _passController.text,
    });

    var data = json.decode(response.body);
    if (data['status'] == 'success') {
      // ถ้าสำเร็จ ให้เปลี่ยนหน้าไปที่ BookListPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => BookListPage(title: 'รายการหนังสือ')),
      );
    } else {
      // ถ้าไม่สำเร็จ แสดงข้อความเตือน
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("เข้าสู่ระบบ (2.2.5)")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 100, color: Colors.blue),
            TextField(controller: _userController, decoration: InputDecoration(labelText: 'ชื่อผู้ใช้')),
            TextField(controller: _passController, decoration: InputDecoration(labelText: 'รหัสผ่าน'), obscureText: true),
            SizedBox(height: 20),
            ElevatedButton(onPressed: login, child: Text('เข้าสู่ระบบ'), style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 50))),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterPage()));
              },
              child: Text('ยังไม่มีบัญชี? สมัครสมาชิกที่นี่'),
            )
          ],
        ),
      ),
    );
  }
}