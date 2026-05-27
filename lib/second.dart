import 'package:flutter/material.dart';
import 'package:p4/third.dart';

class second extends StatefulWidget {
  const second({super.key});

  @override
  State<second> createState() => _secondState();
}

class _secondState extends State<second> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Second screen")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text("This is Second screen"),

          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return third();
                  },
                ),
              );
            },
            child: Text("Got to Third screen"),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.popUntil(context, ModalRoute.withName('/'));
            },
            child: Text("Go to main Screen "),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => third()),
                (route) => false, // removes all previous routes
              );
            },
            child: Text(
              "Example of push and remove untill Navigate to the third Screen.",
            ),
          ),
        ],
      ),
    );
  }
}
