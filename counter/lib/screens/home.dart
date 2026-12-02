

import 'package:flutter/material.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey,
      appBar: AppBar(
        title: const Text('App Bar'),
        backgroundColor: Colors.black87,
        elevation: 0.0,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment : MainAxisAlignment.center,
          children: [
          Text(
            'Clicks',
            style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '20',
            style: TextStyle(
              color: Colors.blue,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w300,
              fontSize: 20,
            ),
            ),
          Text('Texto 3'),
        ]
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          print('Presionando el boton');
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.blue,
        tooltip: "Add",
      ),
    );
  }

}