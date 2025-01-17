import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../decorators/drawers/company_drawer.dart';
import '../../models/company.dart';

//this page permits to see the notifications to the company
class CompanyNotificationPage extends StatefulWidget {
  final Company company;

  const CompanyNotificationPage({super.key, required this.company});

  @override
  _CompanyNotificationPageState createState() => _CompanyNotificationPageState();
}

class _CompanyNotificationPageState extends State<CompanyNotificationPage> {
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Notifications'),
        centerTitle: true,
      ),
      drawer: customDrawer(context, widget.company),
      //list of messages
      body: StreamBuilder<QuerySnapshot>(
        stream: widget.company.getMessagesStream(widget.company.uid),
        builder: (context, snapshot) {
          //check on connection
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          //check on snapshot data
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'You have no messages',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          //assign messages
          final messages = snapshot.data!.docs;

          //build list of messages
          return ListView.builder(
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final message = messages[index].data() as Map<String, dynamic>;
              final isRead = message['isRead'] ?? false;
              final timestamp = message['timestamp'] != null
                  ? (message['timestamp'] as Timestamp).toDate()
                  : null;
              final formattedDate = timestamp != null
                  ? DateFormat('dd/MM/yyyy HH:mm').format(timestamp)
                  : 'Unknown Date';

              //build single message
              return ListTile(
                title: Text(
                  message['title'] ?? '',
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                    color: isRead ? Colors.grey : Colors.black,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //message
                    Text(
                      message['message'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    //date
                    Text(
                      'Date: $formattedDate',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                //sender
                trailing: Text(
                  'from:\n' + message['sender'] ?? '',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                onTap: () {
                  //change isRead value
                  widget.company.markMessageAsRead(messages[index].id);
                  //details of message
                  _showMessageDetails(context, message);
                },
              );
            },
          );
        },
      ),
    );
  }

  //can be modified to show what is needed
  //this method shows the message details of the current message tapped
  void _showMessageDetails(BuildContext context, Map<String, dynamic> message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(message['title'] ?? ''),
        content: Text(message['message'] ?? ''),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
