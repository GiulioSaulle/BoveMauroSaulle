import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:swe2/models/university.dart';
import '../../decorators/drawers/student_drawer.dart';
import '../../models/internship.dart';
import '../../models/student.dart';
import '../../services/notification_services/notification.dart';
import '../internship/internship_student/internship_status_student.dart';

//page for student to view the notifications
class StudentNotificationPage extends StatefulWidget {
  final Student student;

  const StudentNotificationPage({super.key, required this.student});

  @override
  _StudentNotificationPageState createState() =>
      _StudentNotificationPageState();
}

class _StudentNotificationPageState extends State<StudentNotificationPage> {
  final User? user = FirebaseAuth.instance.currentUser;
  final NotificationService _notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Student Notifications'),
          centerTitle: true,
          actions: [
            //to delete messages
            IconButton(
              key: Key("delete all"),
              icon: const Icon(Icons.delete),
              onPressed: _clearMessages,
              tooltip: 'Clear Messages',
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.message), text: 'Messages'),
              Tab(icon: Icon(Icons.work), text: 'Matches'),
            ],
          ),
        ),
        drawer: customDrawer(context, widget.student),
        body: TabBarView(
          children: [
            //messages
            _buildMessagesTab(),
            //matches
            _buildMatchesTab(),
          ],
        ),
      ),
    );
  }

  //build the messages tab
  Widget _buildMessagesTab() {
    //get the stream of messages for this student
    return StreamBuilder<QuerySnapshot>(
      stream: widget.student.getMessagesStream(widget.student.uid),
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

        //define messages
        final messages = snapshot.data!.docs;

        //widget builder of list of messages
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

            //tile constructor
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
                //when tapped, the message is rendered opaque
                widget.student.markMessageAsRead(messages[index].id);
                _showMessageDetails(context, message, messages[index].id);
              },
            );
          },
        );
      },
    );
  }

  //build the matches tab
  Widget _buildMatchesTab() {
    //fetch matched internships for the student
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _notificationService.fetchMatchedInternships(widget.student.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'No matches found for you.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        //define internships
        final internships = snapshot.data!;

        //widget builder of list of matches
        return ListView.builder(
          itemCount: internships.length,
          itemBuilder: (context, index) {
            final internship = internships[index];
            final internshipTitle = internship['title'] ?? 'No Title';
            final internshipDescription =
                internship['description'] ?? 'No Description';

            return ListTile(
              leading: const Icon(Icons.work),
              title: Text(internshipTitle),
              subtitle: Text(internshipDescription),
              onTap: () => _showInternshipDetails(context, internship),
            );
          },
        );
      },
    );
  }

  //show details about internship
  Future<void> _showInternshipDetails(
      BuildContext context, Map<String, dynamic> internship) async {
    print("id of internship");
    print(internship["id"]);
    Internship internshipObj = await Internship.getById(internship['id']);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(internship['title'] ?? 'No Title'),
        content: Text(internship['description'] ?? 'No Description'),
        actions: [
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => InternshipDetailPage(
                  internship: internshipObj,
                  studentId: widget.student.uid,
                ),
              ),
            ),
            child: const Text('More details'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  //accept the position and start the internship
  Future<void> _acceptPosition(Map<String, dynamic> message, String messageId) async {
    //existing logic remains unchanged
    try {
      NotificationService notificationService = NotificationService();
      String internshipId = message['internshipId'];
      String companyId = message['companyId'];

      //update the internship status to 'Ongoing'
      Internship internship = await Internship.getById(internshipId);
      await internship.update({
        'status': 'Ongoing',
        'employee': widget.student.uid,
      });

      //notify the company of acceptance
      await notificationService.sendNotificationToCompany(
        message:
            '${widget.student.name} ${widget.student.surname} has accepted the position for internship ${message['title']}.',
        collection: 'application',
        companyId: companyId,
        title: 'Position Accepted',
        sender: "${widget.student.name} ${widget.student.surname}",
      );

      //get university id
      University university =
          await University.getUniversityByName(widget.student.university);

      //notify university of acceptance
      await notificationService.sendNotificationToUniversity(
        message:
            '${widget.student.name} ${widget.student.surname} has accepted the position for internship ${message['title']}.',
        collection: 'application',
        universityId: university.uid,
        title: 'One of your student has been hired',
        sender: "${widget.student.name} ${widget.student.surname}",
      );

      //delete the message after accepting
      await _deleteMessage(messageId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have accepted the position.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error accepting the position.')),
      );
    }
  }

  //reject the position and notify the company
  Future<void> _rejectPosition(Map<String, dynamic> message, String messageId) async {
    try {
      NotificationService notificationService = NotificationService();
      String companyId = message['companyId'];

      //remove from applications of internship
      await FirebaseFirestore.instance
          .collection('internships')
          .doc(message['internshipId'])
          .update({
        'applications': FieldValue.arrayRemove([widget.student.uid]),
      });

      //in this case i don't need to modify the status
      //notify the company of rejection
      await notificationService.sendNotificationToCompany(
        message:
            '${widget.student.name} ${widget.student.surname} has rejected the position for internship ${message['title']}.',
        collection: 'application',
        companyId: companyId,
        title: 'Position Rejected',
        sender: widget.student.uid,
      );

      // Delete the message after accepting
      await _deleteMessage(messageId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have rejected the position.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error rejecting the position.')),
      );
    }
  }

  //show details about message
  void _showMessageDetails(BuildContext context, Map<String, dynamic> message, String messageId) {
    bool isAcceptance = message['title']?.contains('Acceptation') ?? false;
    bool isInvitation = message['title']?.contains('Invitation') ?? false;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(message['title'] ?? ''),
        content: Text(message['message'] ?? ''),
        actions: [
          //if the message is of acceptance type
          //propose a choice
          if (isAcceptance) ...[
            //accept
            TextButton(
              onPressed: () {
                _acceptPosition(message, messageId);
                Navigator.pop(context);
              },
              child:
                  const Text('Accept', style: TextStyle(color: Colors.green)),
            ),
            //reject
            TextButton(
              onPressed: () {
                _rejectPosition(message, messageId);
                Navigator.pop(context);
              },
              child: const Text('Reject', style: TextStyle(color: Colors.red)),
            ),
          ],
          if (isInvitation) ...[
            TextButton(
              onPressed: () async {
                try {
                  //fetch the internship using the ID
                  String internshipId = message['internshipId'];
                  Internship? internship =
                      await Internship.getById(internshipId);

                  //check if internship exists
                  if (internship == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Internship not found!')),
                    );
                    return;
                  }

                  //navigate to the details page AFTER fetching the object
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InternshipDetailPage(
                        internship: internship,
                        studentId: widget.student.uid,
                      ),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('See internship'),
            ),
            //apply button
            TextButton(
              onPressed: () async {
                String internshipId = message['internshipId'];
                Internship? internship = await Internship.getById(internshipId);
                try {
                  //call the model method
                  await internship.apply(widget.student.uid);

                  //notify the application to the company
                  await _notificationService.notifyApplication(
                    internshipId: internshipId,
                    studentId: widget.student.uid,
                    internshipTitle: internship.title,
                  );

                  //delete the message after accepting
                  await _deleteMessage(messageId);

                  //scaffold message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Applied successfully')),
                  );


                } catch (e) {
                  print("Error applying: $e");
                }
                Navigator.pop(context);
              },
              child: const Text('Apply'),
            ),
          ],
          //close button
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
          .doc(widget.student.uid)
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
