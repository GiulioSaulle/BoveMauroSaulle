import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:swe2/models/internship.dart';
import '../../decorators/drawers/company_drawer.dart';
import '../../models/company.dart';
import '../../models/student.dart';
import '../../services/notification_services/notification.dart';
import '../details/student_details.dart';

//this page permits to see the notifications to the company
class CompanyNotificationPage extends StatefulWidget {
  final Company company;

  const CompanyNotificationPage({super.key, required this.company});

  @override
  _CompanyNotificationPageState createState() =>
      _CompanyNotificationPageState();
}

class _CompanyNotificationPageState extends State<CompanyNotificationPage> {
  final User? user = FirebaseAuth.instance.currentUser;
  final NotificationService _notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Company Notifications'),
          centerTitle: true,
          actions: [
            //to delete messages
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _clearMessages,
              tooltip: 'Clear Messages',
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: const [
              Tab(icon: Icon(Icons.message), text: 'Messages'),
              Tab(icon: Icon(Icons.people), text: 'Matches'),
            ],
          ),
        ),
        drawer: customDrawer(context, widget.company),
        body: TabBarView(
          children: [
            //Messages
            _buildMessagesTab(),
            //Matches
            _buildMatchesTab(),
          ],
        ),
      ),
    );
  }

  //Messages
  Widget _buildMessagesTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: widget.company.getMessagesStream(widget.company.uid),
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
                    'from: ' + message['sender'] ?? '',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  //date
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
                widget.company.markMessageAsRead(messages[index].id);
                _showMessageDetails(context, message);
              },
            );
          },
        );
      },
    );
  }

  //matches
  Widget _buildMatchesTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _notificationService
          .fetchCompanyInternshipsMatched(widget.company.uid),
      builder: (context, snapshot) {
        //check connection error
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        //check error on data
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'No matches found for your internships.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        final internships = snapshot.data!;

        return ListView.builder(
          itemCount: internships.length,
          itemBuilder: (context, index) {
            final internship = internships[index];
            final internshipId = internship['id'];
            final internshipTitle = internship['title'];

            return ListTile(
              key: Key('matchedInternship'),
              title: Text('Match found for internship: $internshipTitle'),
              subtitle: const Text('Tap to view matched students'),
              onTap: () => _showMatchedStudentsDialog(context, internshipId),
            );
          },
        );
      },
    );
  }

  //show matched student dialog window
  Future<void> _showMatchedStudentsDialog(
      BuildContext context, String internshipId) async {
    try {
      //list of students
      List<Student> students =
          await _notificationService.fetchStudentsForInternship(internshipId);

      if (students.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('No students found for internship ID: $internshipId')),
        );
        return;
      }

      //show list
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Matched Students for Internship'),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: students.length,
                itemBuilder: (context, index) {
                  final student = students[index];
                  return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text('${student.name} ${student.surname}'),
                      subtitle: Text(student.email),
                      onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StudentDetailPage(
                                studentId: student.uid,
                                source: '',
                                companyId: widget.company.uid,
                              ),
                            ),
                          ));
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      print('Error showing matched students: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load students.')),
      );
    }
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

  Future<void> _deleteMessage(String messageId) async {
    try {
      await FirebaseFirestore.instance
          .collection('messages')
          .doc(widget.company.uid)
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


  //clear all messages of the user
  //COMPREHENDING the job offers and matches
  void _clearMessages() async {
    try {
      NotificationService notificationService = NotificationService();
      await notificationService.clearMessages(
        userId: user?.uid ?? '',
        collection: 'application',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All messages cleared')),
      );
    } catch (e) {
      print('Error clearing messages: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to clear messages')),
      );
    }
  }
}
