import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../screens/bug_report.dart';
import '../../screens/internship/internship_company/internship_creation.dart';
import '../../screens/authentication/signin.dart';
import '../../screens/home/company_homepage.dart';
import '../../screens/info/company_info.dart';
import '../../screens/notification/company_notification.dart';
import '../../models/company.dart';

//definition of the custom drawer for the company user
//this fetch the messages from the db
//the time complexity is O(n), where n is the number of matching documents.
Widget customDrawer(BuildContext context, Company company) {
  return Drawer(
    child: StreamBuilder<QuerySnapshot>(
      //call the stream fetch from model file
      stream: company.getUnreadMessagesStream(company.uid),
      builder: (context, snapshot) {
        //check if there are unread messages
        bool hasUnreadMessages =
            snapshot.hasData && snapshot.data!.docs.isNotEmpty;

        return ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            //header of the drawer
            //image can be implemented for user
            SizedBox(
              height: 250, // Total header height
              child: DrawerHeader(
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // logo Row (Top Section)
                    Expanded(
                      flex: 3, // takes 75% of available space
                      child: Image.asset(
                        "images/company_logo.jpg",
                        fit: BoxFit.contain,
                      ),
                    ),

                    // Company Name Row (Bottom Section)
                    Expanded(
                      flex: 1, // Takes 25% of available space
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Text(
                          company.name.isNotEmpty
                              ? company.name
                              : 'Company Name',
                          style: const TextStyle(
                            color: Color(0xFF040C37),
                            fontSize: 20, // Larger font size
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            //homepage
            // now it begins the list of all the possible options of the company from the drawer
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pushReplacement(  // on tap push another page into the navigation stack
                context,
                MaterialPageRoute( //Material page route redirect to the correct page
                  builder: (context) => CompanyHomePage(company: company),
                ),
              ),
            ),
            //notification page
            ListTile(
              leading: Stack(
                children: [
                  const Icon(Icons.notifications),
                  if (hasUnreadMessages)
                    // if the user has new messages the app will tell you that from the drawer
                    const Positioned(
                      right: 0,
                      child: CircleAvatar(
                        radius: 5,
                        backgroundColor: Colors.red,
                      ),
                    ),
                ],
              ),
              title: const Text('Notifications'),
              onTap: () => Navigator.pushReplacement( // on tap push another page into the navigation stack
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      CompanyNotificationPage(company: company),
                ),
              ),
            ),
            //company info page
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('Company Info'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => CompanyInfo(company: company)),
                );
              },
            ),
            //internship creation page
            ListTile(
              leading: const Icon(Icons.work),
              title: const Text('Create Internship'),
              onTap: () {
                Navigator.push( 
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          CreateInternshipPage(company: company)),
                );
              },
            ),
            //logout
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => SignIn()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: const Text('Report a Bug'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BugReportPage(),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
