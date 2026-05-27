import 'dart:convert';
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
      "https://script.google.com/macros/s/AKfycbzFibQbWawi19CzmmMoYuj774D-K1VBWAroXjU9ixCMR0NtdV6pg_EZkLqFE00b9iBHmg/exec";

  final http.Client client = http.Client();

  Future<void> sendAttendance(String action) async {
    try {
      if (employeeController.text.trim().isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Enter employee name")));
        return;
      }

      final response = await client.post(
        Uri.parse(scriptUrl),
        body: {"employee": employeeController.text.trim(), "action": action},
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      // 🔥 FORCE SUCCESS ONLY AFTER FINAL RESPONSE
      if (response.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("HTTP Error: ${response.statusCode}")),
        );
        return;
      }

      // Try JSON first (recommended backend)
      try {
        final data = jsonDecode(response.body);

        if (data["success"] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                data["action"] == "TIMEIN" ? "Time In Saved" : "Time Out Saved",
              ),
            ),
          );
          return;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: ${data["message"] ?? "Unknown"}")),
          );
          return;
        }
      } catch (_) {
        // fallback if not JSON
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Response: ${response.body}")));
      }
    } catch (e) {
      print("ERROR: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Request failed: $e")));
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
