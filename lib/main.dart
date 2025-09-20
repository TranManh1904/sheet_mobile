import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý công việc',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TaskScreen(),
    );
  }
}

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final String apiUrl =
      "https://script.google.com/macros/s/AKfycbyOOvKb9zcY3e-b0MXZxRgvwLq10iSCj9mXXfjkevDucg0CFY0sxY6nXhXLGqtQ9yJ7/exec";

  List<dynamic> tasks = [];
  bool isLoading = false;
  String statusMessage = "Nhấn nút để lấy dữ liệu...";

  // GET dữ liệu từ Google Sheet
  Future<void> fetchTasks() async {
    setState(() {
      isLoading = true;
      statusMessage = "Đang tải dữ liệu...";
    });

    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        setState(() {
          tasks = json.decode(res.body);
          statusMessage = "Đã tải ${tasks.length} công việc";
        });
      } else {
        setState(() {
          statusMessage = "Lỗi server: ${res.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        statusMessage = "Lỗi khi tải dữ liệu: $e";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  // POST thêm task
  Future<void> addTask(Map<String, String> body) async {
    try {
      final res = await http.post(Uri.parse(apiUrl), body: body);
      if (res.statusCode == 200) {
        fetchTasks(); // load lại sau khi thêm
      }
    } catch (e) {
      debugPrint("Post error: $e");
    }
  }

  // Dialog thêm task mới
  void _showAddTaskDialog() {
    final tenCtrl = TextEditingController();
    final chucVuCtrl = TextEditingController();
    final noiDungCtrl = TextEditingController();
    final ngayGiaoCtrl = TextEditingController();
    final ngayKetThucCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Thêm công việc"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: tenCtrl, decoration: const InputDecoration(labelText: "Tên")),
              TextField(controller: chucVuCtrl, decoration: const InputDecoration(labelText: "Chức vụ")),
              TextField(controller: noiDungCtrl, decoration: const InputDecoration(labelText: "Nội dung")),
              TextField(controller: ngayGiaoCtrl, decoration: const InputDecoration(labelText: "Ngày giao (yyyy-MM-dd)")),
              TextField(controller: ngayKetThucCtrl, decoration: const InputDecoration(labelText: "Ngày kết thúc (yyyy-MM-dd)")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () {
              addTask({
                "ten": tenCtrl.text,
                "chucVu": chucVuCtrl.text,
                "noiDung": noiDungCtrl.text,
                "ngayGiaoViec": ngayGiaoCtrl.text,
                "ngayKetThuc": ngayKetThucCtrl.text,
                "hoanThanh": "false"
              });
              Navigator.pop(context);
            },
            child: const Text("Thêm"),
          )
        ],
      ),
    );
  }

  Widget _buildTaskItem(Map<String, dynamic> task, int index) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("👤 ${task['ten'] ?? ''} - ${task['chucVu'] ?? ''}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text("📌 Nội dung: ${task['noiDung'] ?? ''}"),
            Text("📅 Ngày giao: ${task['ngayGiaoViec'] ?? ''}"),
            Text("⏳ Ngày kết thúc: ${task['ngayKetThuc'] ?? ''}"),
            Row(
              children: [
                const Text("✅ Hoàn thành: "),
                Icon(
                  (task['hoanThanh'] == true || task['hoanThanh'] == "true")
                      ? Icons.check_circle
                      : Icons.pending,
                  color: (task['hoanThanh'] == true || task['hoanThanh'] == "true")
                      ? Colors.green
                      : Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text("Mục #${index + 1}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quản lý công việc")),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: isLoading ? null : fetchTasks,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("📥 LẤY DỮ LIỆU", style: TextStyle(fontSize: 16)),
            ),
          ),
          Text(statusMessage, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 10),
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text("Chưa có dữ liệu"))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index] as Map<String, dynamic>;
                      return _buildTaskItem(task, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
