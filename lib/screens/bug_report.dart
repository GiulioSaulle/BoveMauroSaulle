import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class BugReportPage extends StatefulWidget {
  const BugReportPage({super.key});

  @override
  _BugReportPageState createState() => _BugReportPageState();
}

class _BugReportPageState extends State<BugReportPage> {
  final TextEditingController _bugController = TextEditingController();
  String email = "studentandcompanies@gmail.com";

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double imageRadius = screenWidth * 0.13;

    return Scaffold(
      appBar: AppBar(title: const Text("Report a Bug"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            //team images
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _bugTypeIcon("images/AlloyMan.jpg", imageRadius),
                _bugTypeIcon("images/Allnighter.jpg", imageRadius),
                _bugTypeIcon("images/Areosol.jpg", imageRadius),
              ],
            ),
            const SizedBox(height: 10),

            const Text(
              "Thank you by the team!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            //bug description input field
            TextField(
              controller: _bugController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Describe the bug",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            //send
            ElevatedButton(
              onPressed: () async {
                String bugMessage = _bugController.text.trim();
                if (bugMessage.isNotEmpty) {
                  await _sendBugReportEmail(email, bugMessage);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Bug Report Sent Successfully!")),
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please describe the bug before sending.")),
                  );
                }
              },
              child: const Text("Send Report"),
            ),
          ],
        ),
      ),
    );
  }

  //bug type icon widget
  Widget _bugTypeIcon(String assetPath, double radius) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(assetPath),
      ),
    );
  }

  //function for email
  Future<void> _sendBugReportEmail(String email, String bugMessage) async {
    final Uri params = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Bug Report&body=$bugMessage',
    );

    if (await canLaunchUrl(params)) {
      await launchUrl(params);
    } else {
      print("could not launch email app.");
    }
  }
}
