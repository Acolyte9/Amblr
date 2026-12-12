
import 'package:flutter/material.dart';
import 'package:amblr/pages/walkingmap.dart';
import 'package:amblr/pages/timerCountdownScreen_a.dart';
class WalkingPageA extends StatelessWidget {
  const WalkingPageA({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[900],
        centerTitle: true,
        title: const Text(
          'New Brainstorming',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child: WalkingMap(),
          ),
          Expanded(
            flex: 1,
            child: TimerCountDownScreenA(),
          ),
        ],
      ),
    );
  }
}
