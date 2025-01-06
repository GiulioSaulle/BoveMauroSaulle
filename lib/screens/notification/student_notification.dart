import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../decorators/drawers/student_drawer.dart';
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
        actions: [
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: _clearMessages,
            tooltip: 'Clear Messages',
          ),
        ],

      ),
      drawer: customDrawer(context, widget.student),
      body: StreamBuilder<QuerySnapshot>(
        stream: widget.student.getMessagesStream(widget.student.uid),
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
                    SizedBox(height: 4),
                    Text(
                      'Date: $formattedDate',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                trailing: Text(
                    'from:\n' + message['sender'] ?? '',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              onTap: () {
                  widget.student.markMessageAsRead(messages[index].id);
                  _showMessageDetails(context, message);
                  },
              );
            },
          );
        },
      ),
    );
  }


  Future<void> _acceptPosition(Map<String, dynamic> message) async {
    try {
      String internshipId = message['internshipId'];
      String companyId = message['companyId'];

      // Update the internship status to 'Ongoing'
      await FirebaseFirestore.instance
          .collection('internships')
          .doc(internshipId)
          .update({'status': 'Ongoing'});

      print(message['title']);
      // Notify the company of acceptance
      await FirebaseFirestore.instance
          .collection('messages')
          .doc(companyId)
          .collection('notifications')
          .add({
        'title': 'Position Accepted',
        'message': '${widget.student.name} ${widget.student.surname} has accepted the position for internship ${message['title']}.',
        'timestamp': Timestamp.now(),
        'isRead': false,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You have accepted the position.')),
      );
    } catch (e) {
      print('Error accepting position: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error accepting the position.')),
      );
    }
  }

  Future<void> _rejectPosition(Map<String, dynamic> message) async {
    try {
      String internshipId = message['internshipId'];
      String companyId = message['companyId'];

      // Notify the company of rejection
      await FirebaseFirestore.instance
          .collection('messages')
          .doc(companyId)
          .collection('notifications')
          .add({
        'title': 'Position Rejected',
        'message': '${widget.student.name} ${widget.student.surname} has rejected the position for internship ${message['title']}.',
        'timestamp': Timestamp.now(),
        'isRead': false,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You have rejected the position.')),
      );
    } catch (e) {
      print('Error rejecting position: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error rejecting the position.')),
      );
    }
  }

  void _showMessageDetails(BuildContext context, Map<String, dynamic> message) {
    bool isAcceptance = message['title']?.contains('Acceptation') ?? false;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(message['title'] ?? ''),
        content: Text(message['message'] ?? ''),
        actions: [
          if (isAcceptance) ...[
            TextButton(
              onPressed: () {
                _acceptPosition(message);
                Navigator.pop(context);
              },
              child: Text('Accept', style: TextStyle(color: Colors.green)),
            ),
            TextButton(
              onPressed: () {
                _rejectPosition(message);
                Navigator.pop(context);
              },
              child: Text('Reject', style: TextStyle(color: Colors.red)),
            ),
          ],
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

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
      SnackBar(content: Text('All messages cleared')),
    );
  }
}
