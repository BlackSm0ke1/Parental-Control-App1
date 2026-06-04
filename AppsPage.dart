import 'package:app/Functions.dart';
import 'package:app/TimeSetter.dart';

import 'package:flutter/material.dart';

class Apps extends StatefulWidget {
  const Apps({Key? key}) : super(key: key);

  @override
  State<Apps> createState() => _AppsState();
}

class _AppsState extends State<Apps> {
  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> appInfoList =
        ModalRoute.of(context)?.settings.arguments as List<Map<String, String>>;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Apps',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TimeSetter(
            onTimeSelected: (selectedTime) {
              String childId = appInfoList[0]['childId'] ?? '';
              setOverallTime(selectedTime, childId, context);
            },
          ),
          Container(
              margin: EdgeInsets.fromLTRB(0, 0, 10, 0),
              child: Text(
                'Overall Time',
                style: TextStyle(color: Colors.white),
              ))
        ],
      ),
      body: Stack(
        children: [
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
          Container(
            margin: EdgeInsets.fromLTRB(10, 0, 0, 0),
            child: ListView.builder(
              itemCount: appInfoList.length,
              itemBuilder: (context, index) {
                String appName = appInfoList[index]['appName'] ?? '';

                return ListTile(
                  title: Text(appName,style: TextStyle(color: Colors.white),),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TimeSetter(
                        onTimeSelected: (selectedTime) {},
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
