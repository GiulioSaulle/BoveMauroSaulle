import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../decorators/drawers/student_drawer_mapper.dart';
import '../../models/student.dart';

class StudentNotificationPage extends StatefulWidget {
  final Student student;

  const StudentNotificationPage({Key? key, required this.student}) : super(key: key);

  @override
  _StudentNotificationPageState createState() => _StudentNotificationPageState();
}

class _StudentNotificationPageState extends State<StudentNotificationPage> {
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications'),
        centerTitle: true,
      ),
      drawer: customDrawer(context, widget.student),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('messages')
            .doc(user?.uid)
            .collection('studentMessages')
            .orderBy('title', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'You have no messages',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final messages = snapshot.data!.docs;

          return ListView.builder(
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final message = messages[index].data() as Map<String, dynamic>;
              final isRead = message['isRead'] ?? false;

              return ListTile(
                title: Text(
                  message['title'] ?? '',
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                    color: isRead ? Colors.grey : Colors.black,
                  ),
                ),
                subtitle: Text(
                  message['message'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  message['sender'] ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                onTap: () {
                  _markAsRead(messages[index].id);
                  _showMessageDetails(context, message);
                },
              );
            },
          );
        },
      ),
    );
  }

  void _markAsRead(String messageId) async {
    await FirebaseFirestore.instance
        .collection('messages')
        .doc(user?.uid)
        .collection('userMessages')
        .doc(messageId)
        .update({'isRead': true});
  }

  void _showMessageDetails(BuildContext context, Map<String, dynamic> message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(message['title'] ?? ''),
        content: Text(message['message'] ?? ''),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
