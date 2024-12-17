import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../screens/internship_company/internship_creation.dart';
import '../../screens/authentication/signin.dart';
import '../../screens/home/company_homepage.dart';
import '../../screens/info/company_info.dart';
import '../../screens/messages/company_notification.dart';
import '../../models/company.dart';

Widget getPageByIndex(int index, Company company) {
  switch (index) {
    case 0:
      return CompanyHomePage(company: company);
    case 1:
      return CompanyNotificationPage(company: company); // Added Notifications Page
    default:
      return const SignIn();
  }
}

void _onDrawerItemTapped(int index, BuildContext context, Company company) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => getPageByIndex(index, company)),
  );
}

Widget customDrawer(BuildContext context, Company company) {
  return Drawer(
      child: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('messages')
          .doc(company.uid)
          .collection('application')
          .where('isRead', isEqualTo: false)
          .snapshots(),

          builder: (context, snapshot) {
          bool hasUnreadMessages = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
            return ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                DrawerHeader(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("images/default_company_icon.png"),
                      fit: BoxFit.cover,
                    ),
                    color: Colors.white,
                  ),
                  child: Text(
                    company.name.isNotEmpty ? company.name : 'Company Name',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text('Home'),
                  onTap: () => _onDrawerItemTapped(0, context, company),
                ),
                ListTile(
                  leading: Stack(
                    children: [
                      const Icon(Icons.notifications),
                      if (hasUnreadMessages)
                        Positioned(
                          right: 0,
                          child: CircleAvatar(
                            radius: 5,
                            backgroundColor: Colors.red,
                          ),
                        ),
                    ],
                  ),
                  title: const Text('Notifications'),
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CompanyNotificationPage(company: company),
                    ),
                  ),
                ),

                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('Company Info'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CompanyInfo(company: company)),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.work),
                  title: const Text('Create Internship'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CreateInternshipPage(companyId: company.uid)),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const SignIn()),
                    );
                  },
                ),
              ],
            );
            },
      ),
  );
}