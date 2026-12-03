import 'package:flutter/material.dart';

class MyText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            'Lorem Ipsum is simply dummy text'
            'of the mosrt important',
            overflow: TextOverflow.fade,
            maxLines: 4,
            style: TextStyle(
              fontSize: 30,
              decoration: TextDecoration.none,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          )
          )
          ,);
  }

}