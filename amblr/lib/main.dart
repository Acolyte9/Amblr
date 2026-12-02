import 'package:flutter/material.dart';

import 'pages/frontpage.dart';
import 'pages/frontpage_b.dart';

// we can change to true for running the B version of the frontpage, for A/B testing
// or we can change to false for running the A version of the frontpage, which should be the original one
const useVersionB = true;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // I searched and I found this interesting because makes easier to switch between the two versions of the frontpage for A/B testing, by using a conditional operator to choose which version of the frontpage to show.
    // Dart conditional operator documentation reference:
    // https://dart.dev/language/operators#conditional-expressions
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      // eliminates the red banner debug
      home: useVersionB ? FrontpageB() : Frontpage(),
    );
  }
}
