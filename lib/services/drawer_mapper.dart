import 'package:flutter/material.dart';
import '../signin.dart';
import '../HomePage.dart';


Widget getPageByIndex(int index) {
  switch (index) {
    case 0:
      return HomePage(); // Replace with your HomePage widget
    default:
      return const SignIn();
  }
}

void _onDrawerItemTapped(int index, BuildContext context) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => getPageByIndex(index)),
  );
}

Widget customDrawer(BuildContext context){
  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        const DrawerHeader(
          decoration: BoxDecoration(
            image: DecorationImage(image: AssetImage("images/Sumo.png")),
            color: Colors.black,
          ),
          child: Text(
            '',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.home),
          title: const Text('Home'),
          onTap: () => _onDrawerItemTapped(0,context),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () => _onDrawerItemTapped(-1, context),
        ),
      ],
    ),
  );
}