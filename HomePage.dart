import 'package:app/ChildsApps.dart';
import 'package:app/global.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'Functions.dart';
import 'package:flutter/material.dart';
import 'ParentPage.dart';
import 'Users.dart';

class H extends StatefulWidget {
  const H({super.key});
  @override
  State<H> createState() => _LoginPage();
}

class _LoginPage extends State<H> {
  TextEditingController _email = TextEditingController();
  TextEditingController _pass = TextEditingController();
  final GlobalKey<ScaffoldState> _Scaffold = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        key: _Scaffold,
        body: Stack(children: [
          Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/wallpaper1.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.of(context).size.height * 0.15, 20, 0),
              child: Column(
                children: <Widget>[
                  SizedBox(
                    height: 30,
                  ),
                  editedImage('images/logo1.png'),
                  SizedBox(
                    height: 30,
                  ),
                  editedTextField(
                      'Enter your email', Icons.email, false, _email),
                  SizedBox(
                    height: 12,
                  ),
                  editedTextField(
                      'Enter your Password', Icons.password, true, _pass),
                  SizedBox(
                    height: 20,
                  ),
                  editedContainer(context, true, () {
                    if (_email.text.isNotEmpty && _pass.text.length >= 6) {
                      FirebaseAuth.instance
                          .signInWithEmailAndPassword(
                              email: _email.text, password: _pass.text)
                          .then((userCredential) async {
                        User? user = userCredential.user;
                        print("Signed in as ${user?.email}");
                        QuerySnapshot querySnapshot = await FirebaseFirestore
                            .instance
                            .collection('Parent')
                            .where('Parent-Email', isEqualTo: _email.text)
                            .get();
                        QuerySnapshot childSnapshot = await FirebaseFirestore
                            .instance
                            .collection('Childs')
                            .where('Email', isEqualTo: _email.text)
                            .get();
                        if (childSnapshot.docs.isNotEmpty) {
                          DocumentSnapshot childDocument =
                              childSnapshot.docs.first;
                          String childId = childDocument['childId'];
                          await requestPermission(childDocument);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              settings: RouteSettings(arguments: childId),
                              builder: (context) => CApps(),
                            ),
                          );
                        } else if (querySnapshot.docs.isNotEmpty) {
                          DocumentSnapshot parentDocument =
                              querySnapshot.docs.first;
                          doc = parentDocument.reference;
                          print('Parent document reference stored: ${doc?.id}');
                          QuerySnapshot childrenSnapshot =
                              await FirebaseFirestore.instance
                                  .collection('Childs')
                                  .where('ParentRef', isEqualTo: doc)
                                  .get();
                          for (DocumentSnapshot childDocument
                              in childrenSnapshot.docs) {
                            Map<String, String> childData = {
                              'childName': childDocument['Name'] ?? '',
                              'childId': childDocument['childId'] ?? ''
                            };
                            UserHelper.childUsers.add(childData);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    Users(childUsers: UserHelper.childUsers),
                              ),
                            );
                          }
                        }
                      }).catchError((error) {
                        print("Sign-in error: $error");
                        if (error is FirebaseAuthException) {
                          if (error.code == 'user-not-found' ||
                              error.code == 'wrong-password') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                duration: Duration(seconds: 1),
                                backgroundColor: Colors.transparent,
                                content: Container(
                                  width: 100,
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: EdgeInsets.all(16),
                                  child: Center(
                                    child: Text(
                                      'Invalid email or password',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                                behavior: SnackBarBehavior.floating,
                                elevation: 0,
                              ),
                            );
                          }
                        }
                      });
                    }
                  }),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have account?",
                        style: TextStyle(color: Colors.black87),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) => P()));
                        },
                        child: Text(
                          'Sign Up',
                          style: TextStyle(
                              color: Colors.blue, fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ]));
  }
}
