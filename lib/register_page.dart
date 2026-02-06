import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  Future<void> register() async {
    // เปลี่ยนเป็น localhost ถ้าเป็น Web หรือ IP เครื่องถ้าเป็น Emulator
    var url = Uri.parse('http://localhost/library_api/register.php'); 
    var response = await http.post(url, body: {
      'username': _userController.text,
      'password': _passController.text,
    });

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('สมัครสมาชิกสำเร็จแล้ว!')),
      );
      Navigator.pop(context); // กลับไปหน้าหลัก
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("สมัครสมาชิก ")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _userController, decoration: InputDecoration(labelText: 'ชื่อผู้ใช้')),
            TextField(controller: _passController, decoration: InputDecoration(labelText: 'รหัสผ่าน'), obscureText: true),
            SizedBox(height: 20),
            ElevatedButton(onPressed: register, child: Text('ลงทะเบียน'))
          ],
        ),
      ),
    );
  }
}