import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BorrowHistoryPage extends StatefulWidget {
  @override
  _BorrowHistoryPageState createState() => _BorrowHistoryPageState();
}

class _BorrowHistoryPageState extends State<BorrowHistoryPage> {
  Future<List<dynamic>> fetchMyBorrow() async {
    // สมมติ user_id เป็น 1 เหมือนตอนยืมครับ
    final String url = 'http://localhost/library_api/get_borrowed_books.php?user_id=1';
    
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('โหลดข้อมูลไม่สำเร็จ');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("ประวัติการยืมของฉัน")),
      body: FutureBuilder<List<dynamic>>(
        future: fetchMyBorrow(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("คุณยังไม่มีรายการยืมหนังสือ"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              var item = snapshot.data![index];
              return ListTile(
                leading: Icon(Icons.bookmark, color: Colors.blue),
                title: Text(item['title']),
                subtitle: Text("วันที่ยืม: ${item['borrow_date']}"),
              );
            },
          );
        },
      ),
    );
  }
}