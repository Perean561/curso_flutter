import 'package:flutter/material.dart';

class CounterPage extends StatefulWidget{
  final int initialValue;

  CounterPage({
    required this.initialValue
    });
  @override
  State<StatefulWidget> createState() {
    return CounterPageState();
  }

}

class CounterPageState extends State<CounterPage> {
  late int counter;
  @override
  void initState() {
    super.initState();
    counter = widget.initialValue;
  }
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Contador',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
      ),
      body: Center(
        child:Text(
          '$counter',
          style: const TextStyle(fontSize: 40),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FloatingActionButton(
            backgroundColor: Colors.indigo,
            child: const Icon(Icons.exposure_plus_1_rounded, color: Colors.white),
            onPressed: () {
              counter++;
              setState(() {
              });
            }
          ),
          SizedBox(width: 20, height:20),
          FloatingActionButton(
            backgroundColor: Colors.indigo,
            child: const Icon(Icons.exposure_minus_1_rounded, color: Colors.white),
            onPressed: () {
              counter--;
              setState(() {
              });
            }
          ),
        ],
      ),
    );
  }

}