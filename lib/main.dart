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

  Future<http.Response> sendRequestWithRedirect(
    http.Client client,
    Uri url,
  ) async {
    Uri currentUrl = url;
    int redirectCount = 0;

    while (redirectCount < 10) {
      final request = http.Request("POST", currentUrl)
        ..bodyFields = {
          "employee": employeeController.text.trim(),
          "action": "timein", // will be replaced below
        }
        ..followRedirects = false; // IMPORTANT: we handle redirects manually

      final streamed = await client.send(request);
      final response = await http.Response.fromStream(streamed);

      // If not redirect → return final response
      if (response.statusCode != 302 &&
          response.statusCode != 301 &&
          response.statusCode != 303 &&
          response.statusCode != 307 &&
          response.statusCode != 308) {
        return response;
      }

      final location = response.headers['location'];

      if (location == null) {
        throw Exception("Redirect without location header");
      }

      currentUrl = Uri.parse(location);
      redirectCount++;
    }

    throw Exception("Too many redirects");
  }

  Future<void> sendAttendance(String action) async {
    try {
      final name = employeeController.text.trim();

      if (name.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Enter employee name")));
        return;
      }

      final request = http.Request("POST", Uri.parse(scriptUrl))
        ..bodyFields = {"employee": name, "action": action};

      final streamed = await client.send(request);
      final response = await http.Response.fromStream(streamed);

      print("STATUS: ${response.statusCode}");
      print("RAW RESPONSE: ${response.body}");

      if (response.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("HTTP Error: ${response.statusCode}")),
        );
        return;
      }

      final raw = response.body.trim();

      // Safe JSON parsing
      try {
        final data = jsonDecode(raw);

        if (data is Map && data["success"] == true) {
          final actionResult = data["action"];

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                actionResult == "TIMEIN"
                    ? "Time In Saved"
                    : actionResult == "TIMEOUT"
                    ? "Time Out Saved"
                    : "Success",
              ),
            ),
          );
          return;
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Server Error: $raw")));
      } catch (_) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Invalid Response: $raw")));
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
