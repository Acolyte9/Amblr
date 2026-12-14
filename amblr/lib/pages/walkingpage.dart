import 'dart:async';

import 'package:amblr/pages/walkingpage_a.dart';
import 'package:amblr/timerCountdownScreen.dart';
// import 'dart:nativewrappers/_internal/vm/lib/ffi_allocation_patch.dart';
import 'package:amblr/objects/speechhandler.dart';
import 'package:amblr/pages/finishwalkpage.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'package:amblr/objects/accelerationcheck.dart';
import 'package:amblr/objects/note.dart';
import 'package:amblr/widgets/pausedisplay.dart';
import 'package:amblr/pages/walkingmap.dart';

class Walkingpage extends StatefulWidget {
  const Walkingpage({super.key});

  @override
  State<Walkingpage> createState() => _WalkingpageState();
}

class _WalkingpageState extends State<Walkingpage> {
  StringBuffer spokenWords = StringBuffer();
  String partialWords = '';
  final SpeechRecognition sr = SpeechRecognition();
  final Accelcheck accelcheck = Accelcheck();

  List<AccelerometerEvent> _accelerometerValues = [];
  late Timer _timer;

  bool pauseup = false;
  //String _document = '';
  late final AmblrPauseDisplay _pausedisplay;

  // save the route of this page
  MaterialPageRoute<void>? _pauseRoute;

  late StreamSubscription<AccelerometerEvent> _accelerometerSubscription;

  @override
  void initState() {
    super.initState();

    sr.addSubscriber(onSpeechRecognized);
    sr.startListening();
    _pausedisplay = AmblrPauseDisplay(
      // document: Note(title: '', body: spokenWords.toString()),
      text: spokenWords.toString(),
    );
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

  void onSpeechRecognized() {
    if (!mounted) return;

    final finalText = sr.getLastRecognizedText();
    final partialText = sr.getLastPartialText();

    setState(() {
      if (finalText.isNotEmpty) {
        if (spokenWords.isNotEmpty) {
          spokenWords.write(' ');
        }
        spokenWords.write(finalText);
        partialWords = '';
      } else {
        partialWords = partialText;
      }
    });
  }

  void _checkAccel() {
    if (_accelerometerValues.isEmpty) return;

    final event = _accelerometerValues.last;
    accelcheck.accelUpdate(event.x, event.y, event.z);

    if (accelcheck.isStill()) {
      if (!pauseup) {
        pauseup = true;
        sr.pauseListening();
        Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (context) {
              return _pausedisplay;
            },
          ),
        ).whenComplete(() {
          pauseup = false;
          accelcheck.reset();
        });
      }
    } else {
      if (pauseup) {
        sr.startListening();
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
    bool useVersionB = true;

    if (useVersionB == false) {
      return const WalkingPageA();
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[900],
        centerTitle: true,
        title: const Text(
          'New Brainstorming',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 30,
            color: Colors.white,
          ),
        ),
      ),
      // it displays the walking map above the countdown timer.
      // Expanded gives more space to the map while keeping
      // the timer visible at the bottom of the walking page.

      body: Column(
        children: [
          // Map and countdown share the same area.
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                const Positioned.fill(child: WalkingMap()),

                // Compact timer floating over the map.
                const Positioned(
                  top: 12,
                  left: 12,
                  child: TimerCountDownScreen(),
                ),
              ],
            ),
          ),

          // Brainstorm editor area.
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Brainstorm',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          spokenWords.isEmpty && partialWords.isEmpty
                              ? 'Your spoken ideas will appear here as you walk...'
                              : '${spokenWords.toString()} ${partialWords}'.trim(),
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: spokenWords.isEmpty && partialWords.isEmpty
                                ? Colors.grey
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
//most people preferred 2nd version
// be able to edit the timer instead of the dropdown.
//maybe be able to scroll minutes and select like the default clock app in device
// add line below the countdown timer
//fix the layout and color (goadrich)
