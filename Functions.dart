import 'dart:async';
import 'package:app/HomePage.dart';
import 'package:app/Users.dart';
import 'package:app/global.dart';
import 'package:circular_countdown_timer/circular_countdown_timer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_apps/device_apps.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_screen_lock/flutter_screen_lock.dart';


Image editedImage(String imageName) {
  return Image.asset(
    imageName,
    fit: BoxFit.fitHeight,
    width: 200,
    height: 200,
  );
}

TextField editedTextField1(String text, IconData icon, bool isPassword,
    TextEditingController controller) {
  return TextField(
    controller: controller,
    obscureText: isPassword,
    enableSuggestions: !isPassword,
    autocorrect: !isPassword,
    cursorColor: Colors.white,
    style: TextStyle(
      color: Colors.white,
    ),
    decoration: InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white),
      labelText: text,
      filled: true,
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
      floatingLabelBehavior: FloatingLabelBehavior.never,
      fillColor:Colors.transparent,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide:
            BorderSide(width: 2, style: BorderStyle.solid, color:Colors.white),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide:
            BorderSide(style: BorderStyle.solid, width: 1, color: Colors.white),
      ),
    ),
    keyboardType:
        isPassword ? TextInputType.visiblePassword : TextInputType.emailAddress,
  );
}

TextField editedTextField(String text, IconData icon, bool isPassword,
    TextEditingController controller) {
  return TextField(
    controller: controller,
    obscureText: isPassword,
    enableSuggestions: !isPassword,
    autocorrect: !isPassword,
    cursorColor: Colors.white,
    style: TextStyle(
      color: Colors.white,
    ),
    decoration: InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white),
      labelText: text,
      filled: true,
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.9)),
      floatingLabelBehavior: FloatingLabelBehavior.never,
      fillColor: Color.fromARGB(255, 37, 158, 152).withOpacity(0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(
          width: 0,
          style: BorderStyle.none,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(
          style: BorderStyle.solid,
          width: 2,
          color: Colors.white,
        ),
      ),
    ),
    keyboardType:
        isPassword ? TextInputType.visiblePassword : TextInputType.emailAddress,
  );
}

Container editedContainer(BuildContext context, bool isLogin, Function onTap) {
  return Container(
      width: MediaQuery.of(context).size.width - 165,
      height: 50,
      margin: EdgeInsets.fromLTRB(0, 10, 0, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(90),
      ),
      child: ElevatedButton(
        onPressed: () {
          onTap();
        },
        child: Text(
          isLogin ? 'Sign in' : 'Sign up',
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.pressed)) return Colors.black26;
            return Colors.greenAccent;
          }),
          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
        ),
      ));
}

Future<void> createParentUser(
    TextEditingController name,
    TextEditingController pass,
    TextEditingController email,
    TextEditingController check,
    BuildContext context) async {
  DocumentReference parentRef =
      await FirebaseFirestore.instance.collection('Parent').add({
    'Name': name.text,
    'Password': pass.text,
    'Parent-Email': email.text,
  });
  doc = parentRef;
  name.clear();
  pass.clear();
  email.clear();
  check.clear();
}

Future<void> createChildUser(
  TextEditingController childName,
  TextEditingController childPass,
  TextEditingController childEmail,
  TextEditingController childCheck,
  DocumentReference parentRef,
  BuildContext context,
) async {
  String childNameValue = childName.text;
  String childPassValue = childPass.text;
  String childEmailValue = childEmail.text;
  CollectionReference childCollection =
      FirebaseFirestore.instance.collection('Childs');

  try {
    DocumentReference childDocRef = await childCollection.add({
      'Name': childNameValue,
      'Password': childPassValue,
      'Email': childEmailValue,
      'ParentRef': parentRef,
    });
    await childDocRef.update({'childId': childDocRef.id});
    print('Child document added with ID: ${childDocRef.id}');

    UserHelper.childUsers
        .add({'childName': childNameValue, 'childId': childDocRef.id});
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => Users(childUsers: UserHelper.childUsers)),
    );

    childName.clear();
    childPass.clear();
    childEmail.clear();
    childCheck.clear();
  } catch (error) {
    print('Error adding child document: $error');
  }
}

class UserHelper {
  static List<Map<String, String>> childUsers = [];
  static List<Map<String, dynamic>> childApps = [];
}

Future<void> requestPermission(DocumentSnapshot? child) async {
  PermissionStatus status = await Permission.storage.request();

  if (status.isGranted && child != null) {
    List<Application> apps = await DeviceApps.getInstalledApplications();
    var childID = child.id;
    var childrenCollection = FirebaseFirestore.instance.collection('Childs');

    List<Map<String, dynamic>> appList = apps
        .map((app) => {
              'appName': app.appName,
              'packageName': app.packageName,
            })
        .toList();

    await childrenCollection.doc(childID).update({
      'installedApps': appList,
    });
  } else {
    if (status.isDenied || status.isPermanentlyDenied) {
      print('Storage permission denied by the user');
    }
  }
}

void setOverallTime(
    Duration? selectedTime, String childId, BuildContext context) async {
  if (selectedTime != null) {
    try {
      await FirebaseFirestore.instance
          .collection('Childs')
          .doc(childId)
          .update({
        'overallTime': selectedTime.inMinutes,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Overall time updated successfully.'),
        ),
      );
    } catch (e) {
      print('Error updating overall time: $e');
    }
  }
}

String time = '';

Future<void> getTime(String childId) async {
  try {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Childs')
        .where('childId', isEqualTo: childId)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      DocumentSnapshot childDocument = querySnapshot.docs.first;
      if (childDocument.data() != null) {
        time = childDocument['overallTime'].toString();
      } else {
        time = 'N/A';
      }
    }
  } catch (e) {
    print('Error getting time: $e');
    time = 'N/A';
  }
}

String getTime1() {
  return time;
}

class TimerScreen extends StatefulWidget {
  final String childId;

  const TimerScreen({Key? key, required this.childId}) : super(key: key);

  @override
  _TimerScreenState createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int overallTimeInMinutes = 0;
  int remainingTimeInSeconds = 0;
  late Timer countdownTimer;

  @override
  void initState() {
    super.initState();
    getRemainingTime();
  }

  Future<void> getRemainingTime() async {
    try {
      DocumentSnapshot childDocument = await FirebaseFirestore.instance
          .collection('Childs')
          .doc(widget.childId)
          .get();

      overallTimeInMinutes = childDocument['overallTime'] ?? 0;

      DateTime currentTime = DateTime.now();
      int currentTimeInMinutes = currentTime.hour * 60 + currentTime.minute;

      int differenceInMinutes = overallTimeInMinutes - currentTimeInMinutes;
      remainingTimeInSeconds = differenceInMinutes * 60;

      if (remainingTimeInSeconds > 0) {
        countdownTimer = Timer(Duration(seconds: remainingTimeInSeconds), () {
          // Trigger lock screen when the timer expires
          screenLock(context);
        });
      }

      setState(() {});
    } catch (e) {
      print('Error getting remaining time: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: overallTimeInMinutes == 0
          ? CircularProgressIndicator()
          : CircularCountDownTimer(
  duration: remainingTimeInSeconds,
  width: MediaQuery.of(context).size.width / 2,
  height: MediaQuery.of(context).size.width / 2,
  ringColor: Colors.blue,
  strokeWidth: 10.0,
  fillColor: Colors.white,
  textStyle: TextStyle(
    fontSize: 22.0,
    color: Colors.black,
    fontWeight: FontWeight.bold,
  ),
  isReverse: true,
  isReverseAnimation: true,
  onComplete: () {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return screenLock(context);
      },
    );
  },
),

    );
  }

  @override
  void dispose() {
    
    countdownTimer.cancel();
    super.dispose();
  }
}
ScreenLock screenLock(BuildContext context) {
  return ScreenLock(
    correctString: '1234',
    onCancelled: () {
      
    },
    onUnlocked: () {
     Navigator.push(context, MaterialPageRoute(builder: (context)=>H()));
    },
  );
}