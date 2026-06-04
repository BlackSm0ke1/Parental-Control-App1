import 'package:app/Functions.dart';
import 'package:flutter/material.dart';

class CApps extends StatefulWidget {
  const CApps({super.key});

  @override
  State<CApps> createState() => _CAppsState();
}

class _CAppsState extends State<CApps> {
  @override
  Widget build(BuildContext context) {
    String childId = ModalRoute.of(context)?.settings.arguments as String;
    getTime(childId);
    return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          iconTheme: IconThemeData(color: Colors.white),
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Remaining Time',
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
          ),
          TimerScreen(childId: childId)
        ]));
  }
}
