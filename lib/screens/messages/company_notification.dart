import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CompanyNotificationPage extends StatefulWidget {
  @override
  _CompanyNotificationPageState createState() => _CompanyNotificationPageState();
}

class _CompanyNotificationPageState extends State<CompanyNotificationPage> {
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Company Notifications'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('companyMessages')
            .doc(user?.uid)
            .collection('notifications') // Assuming sub-collection structure
            .orderBy('title', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'You have no notifications',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final notifications = snapshot.data!.docs;

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index].data() as Map<String, dynamic>;
              final isRead = notification['isRead'] ?? false;

              return ListTile(
                title: Text(
                  notification['title'] ?? '',
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                    color: isRead ? Colors.grey : Colors.black,
                  ),
                ),
                subtitle: Text(
                  notification['message'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  notification['sender'] ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                onTap: () {
                  _markAsRead(notifications[index].id);
                  _showNotificationDetails(context, notification);
                },
              );
            },
          );
        },
      ),
    );
  }

  void _markAsRead(String notificationId) async {
    await FirebaseFirestore.instance
        .collection('companyMessages')
        .doc(user?.uid)
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  void _showNotificationDetails(BuildContext context, Map<String, dynamic> notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification['title'] ?? ''),
        content: Text(notification['message'] ?? ''),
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
