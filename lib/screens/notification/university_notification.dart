import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../decorators/drawers/university_drawer.dart';
import '../../models/university.dart';

class UniversityNotificationPage extends StatefulWidget {
  final University university;

  const UniversityNotificationPage({super.key, required this.university});

  @override
  _UniversityNotificationPageState createState() => _UniversityNotificationPageState();
}

class _UniversityNotificationPageState extends State<UniversityNotificationPage> {
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _clearMessages,
            tooltip: 'Clear Messages',
          ),
        ],

      ),
      drawer: customDrawer(context, widget.university),
      body: StreamBuilder<QuerySnapshot>(
        stream: widget.university.getMessagesStream(widget.university.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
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
              final timestamp = message['timestamp'] != null
                  ? (message['timestamp'] as Timestamp).toDate()
                  : null;
              final formattedDate = timestamp != null
                  ? DateFormat('dd/MM/yyyy HH:mm').format(timestamp)
                  : 'Unknown Date';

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
                    Text(
                      message['message'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'from:\n' + message['sender'] ?? '',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      'Date: $formattedDate',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                //delete single message
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.grey),
                  tooltip: 'Delete Message',
                  onPressed: () {
                    _deleteMessage(messages[index].id);
                  },
                ),
                onTap: () {
                  widget.university.markMessageAsRead(messages[index].id);
                  _showMessageDetails(context, message);
                },
              );
            },
          );
        },
      ),
    );
  }

  //show details of the message by popping a box
  void _showMessageDetails(BuildContext context, Map<String, dynamic> message) {
    bool isAcceptance = message['title']?.contains('Acceptation') ?? false;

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

  Future<void> _deleteMessage(String messageId) async {
    try {
      await FirebaseFirestore.instance
          .collection('messages')
          .doc(widget.university.uid)
          .collection('application')
          .doc(messageId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message deleted successfully')),
      );
    } catch (e) {
      print('Error deleting message: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete message: $e')),
      );
    }
  }


  //clear ALL messages of the user
  //COMPREHENDING the job offers
  void _clearMessages() async {
    final messages = await FirebaseFirestore.instance
        .collection('messages')
        .doc(user?.uid)
        .collection('application')
        .get();

    for (var doc in messages.docs) {
      await doc.reference.delete();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All messages cleared')),
    );
  }

}
