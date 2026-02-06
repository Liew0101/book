import 'package:flutter/material.dart';
import 'dart:convert'; // สำหรับแปลงข้อมูล JSON
import 'package:http/http.dart' as http; // สำหรับดึงข้อมูลจาก PHP API
import 'register_page.dart'; // ดึงหน้าสมัครสมาชิกมาใช้

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ระบบยืม-คืนหนังสือ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

// --- ส่วนที่ 2.2.5: หน้าจอเข้าสู่ระบบ ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  Future<void> login() async {
    final String url = 'http://localhost/library_api/login.php';
    try {
      final response = await http.post(Uri.parse(url), body: {
        'username': _userController.text,
        'password': _passController.text,
      });

      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BookListPage(title: 'รายการหนังสือในระบบ')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'ชื่อผู้ใช้หรือรหัสผ่านผิด')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาดในการเชื่อมต่อ: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("เข้าสู่ระบบ")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.library_books, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            TextField(
              controller: _userController,
              decoration: const InputDecoration(labelText: 'ชื่อผู้ใช้', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _passController,
              decoration: const InputDecoration(labelText: 'รหัสผ่าน', border: OutlineInputBorder()),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: login,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('เข้าสู่ระบบ'),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterPage()));
              },
              child: const Text('ยังไม่มีบัญชี? สมัครสมาชิกที่นี่'),
            )
          ],
        ),
      ),
    );
  }
}

// --- ส่วนที่ 2.2.6 & 2.2.8: หน้ารายการหนังสือและระบบยืม ---
class BookListPage extends StatefulWidget {
  const BookListPage({super.key, required this.title});
  final String title;

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  Future<List<dynamic>> fetchBooks() async {
    final String url = 'http://localhost/library_api/get_books.php';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('ไม่สามารถดึงข้อมูลได้');
      }
    } catch (e) {
      throw Exception('เกิดข้อผิดพลาด: $e');
    }
  }

  Future<void> borrowBook(String bookId, String title) async {
    final String url = 'http://localhost/library_api/borrow.php';
    try {
      final response = await http.post(Uri.parse(url), body: {
        'user_id': '1', // สมมติ ID เป็น 1 เพื่อทดสอบ
        'book_id': bookId,
      });
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ยืมหนังสือ "$title" สำเร็จแล้ว!')),
        );
        setState(() {}); // รีเฟรชสถานะหนังสือ
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const BorrowHistoryPage()),
            ).then((_) => setState(() {})), // เมื่อกลับมาหน้านี้ให้รีเฟรชข้อมูล
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
            ),
          )
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchBooks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("ข้อผิดพลาด: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("ไม่มีรายการหนังสือในขณะนี้"));
          }

          List books = snapshot.data!;
          return ListView.builder(
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              final bool isAvailable = book['status'] == 'available';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isAvailable ? Colors.green : Colors.red,
                    child: const Icon(Icons.book, color: Colors.white),
                  ),
                  title: Text(book['title'] ?? 'ไม่มีชื่อเรื่อง'),
                  subtitle: Text('ผู้แต่ง: ${book['author'] ?? 'ไม่ระบุ'}'),
                  trailing: Text(
                    isAvailable ? 'ว่าง' : 'ถูกยืมแล้ว',
                    style: TextStyle(color: isAvailable ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    if (isAvailable) {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('ยืนยันการยืม'),
                          content: Text('ยืมเรื่อง "${book['title']}" ใช่หรือไม่?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('ยกเลิก')),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                borrowBook(book['book_id'].toString(), book['title']);
                              },
                              child: const Text('ยืนยัน'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// --- ส่วนที่ 2.2.9 & 2.2.14: หน้าจอประวัติการยืมและการคืนหนังสือ ---
class BorrowHistoryPage extends StatefulWidget {
  const BorrowHistoryPage({super.key});

  @override
  State<BorrowHistoryPage> createState() => _BorrowHistoryPageState();
}

class _BorrowHistoryPageState extends State<BorrowHistoryPage> {
  Future<List<dynamic>> fetchMyBorrow() async {
    final String url = 'http://localhost/library_api/get_borrowed_books.php?user_id=1';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('โหลดข้อมูลไม่สำเร็จ');
    }
  }

  Future<void> returnBook(String borrowId, String bookId) async {
    final String url = 'http://localhost/library_api/return.php';
    try {
      final response = await http.post(Uri.parse(url), body: {
        'borrow_id': borrowId,
        'book_id': bookId,
      });

      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('คืนหนังสือสำเร็จแล้ว!')),
        );
        setState(() {}); // รีเฟรชรายการในหน้านี้
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ประวัติการยืมของฉัน")),
      body: FutureBuilder<List<dynamic>>(
        future: fetchMyBorrow(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("ยังไม่มีรายการยืม"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              var item = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.bookmark_added, color: Colors.blue),
                  title: Text(item['title']),
                  subtitle: Text("วันที่ยืม: ${item['borrow_date']}"),
                  trailing: ElevatedButton(
                    onPressed: () => returnBook(item['borrow_id'].toString(), item['book_id'].toString()),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50),
                    child: const Text("คืน", style: TextStyle(color: Colors.red)),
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