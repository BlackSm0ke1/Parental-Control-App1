import 'package:app/global.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'Functions.dart';
import 'package:flutter/material.dart';

class C extends StatefulWidget {
  const C({super.key});
  @override
  State<C> createState() => _CState();
}

class _CState extends State<C> {
  TextEditingController _email = TextEditingController();
  TextEditingController _pass = TextEditingController();
  TextEditingController _checkpass = TextEditingController();
  TextEditingController _name = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          iconTheme: IconThemeData(color: Colors.white),
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Sign Up',
            style: TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        body: Stack(children: [
          Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/wallpaper.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 120, 20, 0),
                child: Column(
                  children: <Widget>[
                    editedTextField1(
                        'Enter your email', Icons.email, false, _email),
                    const SizedBox(
                      height: 12,
                    ),
                    editedTextField1(
                        'Enter your full name', Icons.person, false, _name),
                    const SizedBox(
                      height: 12,
                    ),
                    editedTextField1(
                        'Enter your password', Icons.password, true, _pass),
                    const SizedBox(
                      height: 12,
                    ),
                    editedTextField1('Re-type your password', Icons.password,
                        true, _checkpass),
                    const SizedBox(
                      height: 12,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        editedContainer(context, false, () {
                          if (_pass.text == _checkpass.text) {
                            if (_email.text.isNotEmpty &&
                                _pass.text.length >= 6 &&
                                _name.text.isNotEmpty) {
                              FirebaseAuth.instance
                                  .createUserWithEmailAndPassword(
                                      email: _email.text, password: _pass.text)
                                  .then((userCredential) async {
                                print(
                                    "Signed up as ${userCredential.user?.email}");
                                createChildUser(_name, _pass, _email,
                                    _checkpass, doc!, context);                               
                              }).catchError((error) {
                                print("Sign-up error: $error");
                                if (error is FirebaseAuthException) {
                                  if (error.code == 'email-already-in-use') {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        duration: Duration(seconds: 1),
                                        backgroundColor: Colors.transparent,
                                        content: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius:
                                                BorderRadius.circular(30),
                                          ),
                                          padding: EdgeInsets.all(16),
                                          child: Center(
                                              child: Text(
                                            'Email is already in use',
                                            style:
                                                TextStyle(color: Colors.white),
                                          )),
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        elevation: 0,
                                      ),
                                    );
                                  }
                                }
                              });
                            } else {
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
                                          'Email is empty or the password is invalid',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      )),
                                  behavior: SnackBarBehavior.floating,
                                  elevation: 0,
                                ),
                              );
                            }
                          } else {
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
                                        'Check the Re-type password if its correct!',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    )),
                                behavior: SnackBarBehavior.floating,
                                elevation: 0,
                              ),
                            );
                          }
                        }),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ]));
  }
}
