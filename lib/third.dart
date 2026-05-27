import 'package:flutter/material.dart';
import 'package:p4/first.dart';
import 'package:p4/main.dart';
import 'package:p4/second.dart';

class third extends StatefulWidget {
  const third({super.key});

  @override
  State<third> createState() => _thirdState();
}

class _thirdState extends State<third> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Third  screen")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text("Third Screen"),
          OutlinedButton(
            onPressed: () {
              Navigator.popUntil(
                context,
                ModalRoute.withName('/'),
              ); // going to home screen or first screen of that which one i see at first run  time
            },
            child: Text("Got To First Screen"),
          ),
        ],
      ),
    );
  }
}
