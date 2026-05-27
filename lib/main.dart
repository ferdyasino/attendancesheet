import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AttendancePage(),
    );
  }
}

class AttendancePage extends StatefulWidget {
  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final TextEditingController employeeController = TextEditingController();

  final String scriptUrl =
      "https://script.google.com/macros/s/AKfycbwY09PpYReMFw4K7bdpWNBfTj9AlzNmOAt8dIMzYmqn4J8LWUCxAiUZEhWcc0WVUMHVDg/exec";

  Future<void> sendAttendance(String action) async {
    try {
      final response = await http.post(
        Uri.parse(scriptUrl),
        body: {"employee": employeeController.text.trim(), "action": action},
      );

      final body = response.body.trim();

      print("STATUS: ${response.statusCode}");
      print("BODY: $body");

      if (body == "SUCCESS TIMEIN") {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Time In Saved")));
        return;
      }

      if (body == "SUCCESS TIMEOUT") {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Time Out Saved")));
        return;
      }

      if (body.contains("Moved Temporarily") ||
          body.contains("googleusercontent")) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Redirect detected (Apps Script issue)"),
          ),
        );
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Server: $body")));
    } catch (e) {
      print("ERROR: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance App")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: employeeController,
              decoration: const InputDecoration(
                labelText: "Employee Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => sendAttendance("timein"),
                child: const Text("TIME IN"),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => sendAttendance("timeout"),
                child: const Text("TIME OUT"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
