import 'package:flutter/material.dart';
import 'package:p4/second.dart';

class first extends StatefulWidget {
  const first({super.key});

  @override
  State<first> createState() => _firstState();
}

class _firstState extends State<first> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("First screen")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text("First Screen"),
          SizedBox(height: 10),
          Text("Click Below to Going a second screen "),
          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return second();
                  },
                ),
              );
            },
            child: Text("Got to Second screen"),
          ),
        ],
      ),
    );
  }
}
