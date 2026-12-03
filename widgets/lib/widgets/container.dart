

import 'package:flutter/material.dart';

class MyContainer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: TextStyle(),
      child: Center (
        child: Container(
          alignment: Alignment.bottomLeft,
          child: Center(
            child: Text(
              'My Container',
              style: const TextStyle(color: Colors.indigo),),
          ),
          height: 300,
          width: 300,
          color: Colors.black,
        ),
      ),
    );
  }
}