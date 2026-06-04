import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:app/AppsPage.dart';
import 'package:app/ChildPage.dart';
import 'package:app/Functions.dart';
import 'package:app/HomePage.dart';

class Users extends StatefulWidget {
  final List<Map<String, String>> childUsers;

  const Users({Key? key, required this.childUsers}) : super(key: key);

  @override
  State<Users> createState() => _UsersState();
}

class _UsersState extends State<Users> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            UserHelper.childUsers.clear();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const H()),
            );
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Childs',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/wallpaper.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: ListView.builder(
          itemCount: widget.childUsers.length,
          itemBuilder: (context, index) {
            String childUserName = widget.childUsers[index]['childName'] ?? '';
            String childId = widget.childUsers[index]['childId'] ?? '';

            return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    child: ElevatedButton(
                      onPressed: () async {
                        QuerySnapshot snapshot = await FirebaseFirestore
                            .instance
                            .collection('Childs')
                            .where('childId',
                                isEqualTo: UserHelper.childUsers[index]
                                    ['childId'])
                            .get();

                        print(
                            'ChildUsers: ${UserHelper.childUsers[index]['childId']}');
                        print('snapshot: ${snapshot.docs.length}');

                        if (snapshot.docs.isNotEmpty) {
                          for (DocumentSnapshot childDocument
                              in snapshot.docs) {
                            List<Map<String, String>> appsList = [];

                            if (childDocument['installedApps'] != null) {
                              List<dynamic> installedApps =
                                  childDocument['installedApps'];

                              for (var app in installedApps) {
                                if (app != null &&
                                    app is Map<String, dynamic>) {
                                  String appName = app['appName'] ?? '';
                                  String appPackage = app['appPackage'] ?? '';

                                  Map<String, String> appData = {
                                    'appName': appName,
                                    'appPackage': appPackage,
                                    'childId': childId
                                  };

                                  appsList.add(appData);
                                }
                              }
                            }

                            UserHelper.childApps.add({'childApps': appsList});
                          }
                          print(UserHelper.childApps);
                        }

                        setState(() {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                settings: RouteSettings(
                                  arguments: UserHelper.childApps[index]
                                      ['childApps'],
                                ),
                                builder: (context) => Apps(),
                              ));
                        });
                      },
                      child: Text(
                        "$childUserName",
                        style: TextStyle(
                            color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                      style: ButtonStyle(
                        backgroundColor:
                            MaterialStateProperty.resolveWith((states) {
                          if (states.contains(MaterialState.pressed))
                            return Colors.black26;
                          return Color.fromARGB(255, 255, 255, 255);
                        }),
                      ),
                    ),
                    width: 200,
                    margin: EdgeInsets.fromLTRB(10, 0, 10, 10),
                    height: 40,
                  ),
                  IconButton(
                      onPressed: () async {
                        FirebaseFirestore.instance.collection('Childs')
                            .doc(widget.childUsers[index]['childId'] as String)
                            .delete();
                        setState(() {
                          UserHelper.childUsers.removeAt(index);
                        });
                      },
                      icon: Icon(
                        Icons.remove_circle_outline,
                        color: Colors.red,
                      ))
                ]);
          },
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const C()),
              );
            },
            child: Icon(
              Icons.add,
              color: Colors.white,
            ),
            backgroundColor: Colors.greenAccent),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
