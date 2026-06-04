import 'package:flutter/material.dart';


Duration? _selectedTime;

class TimeSetter extends StatefulWidget {
  final Function(Duration?) onTimeSelected;

  const TimeSetter({Key? key, required this.onTimeSelected}) : super(key: key);

  @override
  State<TimeSetter> createState() => _TimeSetterState();
}

class _TimeSetterState extends State<TimeSetter> {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.timer,),
      onPressed: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: const TimeOfDay(hour: 0, minute: 0),
        );
        if (time != null) {
          _selectedTime = Duration(hours: time.hour, minutes: time.minute);
          widget.onTimeSelected(_selectedTime);
        }
      },
    );
  }
}

