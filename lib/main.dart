import 'package:flutter/material.dart';
import 'package:p4/first.dart';
import 'package:p4/fraction_percentage_app.dart';
import 'math_quiz_screen.dart';
import 'tables_quiz_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _index = 0;
  List<Widget> _selectedScreen = [
    MathQuizApp(),
    TablesQuizApp(),
    FractionPercentageApp(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(" Home Screen")),
      body: _selectedScreen[_index],
      // Column(
      //   mainAxisAlignment: MainAxisAlignment.center,
      //   crossAxisAlignment: CrossAxisAlignment.center,
      //   children: [
      //     ElevatedButton(
      //       onPressed: () {
      //         Navigator.push(
      //           context,
      //           MaterialPageRoute(
      //             builder: (context) {
      //               return MathQuizApp();
      //             },
      //           ),
      //         );
      //       },
      //       child: Text("For Square Root "),
      //     ),
      //   ],
      // ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.black26,
        currentIndex: _index,
        onTap: (value) {
          setState(() {
            _index = value;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Square Root"),
          BottomNavigationBarItem(icon: Icon(Icons.circle), label: "Tables"),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check_outlined),
            label: "Percentage",
          ),
        ],
      ),
    );
  }
}
