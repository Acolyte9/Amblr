import 'dart:async';

// import 'dart:nativewrappers/_internal/vm/lib/ffi_allocation_patch.dart';
import 'package:amblr/pages/finishwalkpage.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'package:amblr/objects/accelerationcheck.dart';
import 'package:amblr/objects/note.dart';
import 'package:amblr/widgets/pausedisplay.dart';

class Walkingpage extends StatefulWidget {
  const Walkingpage({super.key});

  @override
  State<Walkingpage> createState() => _WalkingpageState();
}

class _WalkingpageState extends State<Walkingpage> {
  final Accelcheck accelcheck = Accelcheck();

  List<AccelerometerEvent> _accelerometerValues = [];
  late Timer _timer;

  bool pauseup = false;
  String _document = '';

  // save the route of this page
  MaterialPageRoute<void>? _pauseRoute;

  late StreamSubscription<AccelerometerEvent> _accelerometerSubscription;

  late final SpeechRecognition
  _speech; //save the speech to text and the pause rote
  MaterialPageRoute<void>? _pauseRoute;

  @override
  void initState() {
    super.initState();

    // TODO: pass the current transcribed document here instead of the empty string.
    // The speech-to-text should pause while the walking page is paused, so this only
    // needs a snapshot of the content recorded so far.

    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      _accelerometerValues = [event];
    });
    // Subscribe to accelerometer events

    _timer = Timer.periodic(const Duration(milliseconds: 10), (_) {
      _checkAccel();
    });
  }

  void _checkAccel() {
    if (_accelerometerValues.isEmpty) return;

    final event = _accelerometerValues.last;
    accelcheck.accelUpdate(event.x, event.y, event.z);

    if (accelcheck.isStill()) {
      if (!pauseup) {
        pauseup = true;
        Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (context) {
              return Pausedisplay();
            },
          ),
        ).whenComplete(() {
          pauseup = false;
        });
      }
    } else {
      if (pauseup) {
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _accelerometerSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[900],
        centerTitle: true,
        title: const Text(
          'New Brainstorming',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30),
        ),
      ),
    );
  }
}
