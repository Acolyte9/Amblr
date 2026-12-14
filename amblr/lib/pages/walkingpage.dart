import 'dart:async';

import 'package:amblr/pages/walkingpage_a.dart';
import 'package:amblr/timerCountdownScreen.dart';
// import 'dart:nativewrappers/_internal/vm/lib/ffi_allocation_patch.dart';
import 'package:amblr/objects/speechhandler.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'package:amblr/objects/accelerationcheck.dart';
import 'package:amblr/pages/walkingmap.dart';

class Walkingpage extends StatefulWidget {
  const Walkingpage({super.key});

  @override
  State<Walkingpage> createState() => _WalkingpageState();
}

class _WalkingpageState extends State<Walkingpage> {
  final TextEditingController brainstormController = TextEditingController();
  String partialWords = '';
  String speechError = '';
  bool timerRunning = false;
  bool recordingRequested = false;
  final SpeechRecognition sr = SpeechRecognition();
  final Accelcheck accelcheck = Accelcheck();

  List<AccelerometerEvent> _accelerometerValues = [];
  late Timer _timer;

  //String _document = '';

  // save the route of this page

  late StreamSubscription<AccelerometerEvent> _accelerometerSubscription;
  void _updateRecording() {
    final shouldRecord = timerRunning && !accelcheck.isStill();

    if (shouldRecord == recordingRequested) return;

    recordingRequested = shouldRecord;

    if (shouldRecord) {
      sr.startListening();
    } else {
      sr.pauseListening();
      if (mounted) {
        setState(() {
          partialWords = '';
          speechError = '';
        });
      }
    }
  }

  void onTimerRunningChanged(bool running) {
    if (!mounted) return;

    setState(() {
      timerRunning = running;
      speechError = '';
    });

    _updateRecording();
  }

  @override
  void initState() {
    super.initState();

    sr.addSubscriber(onSpeechRecognized);
    // TODO: pass the current transcribed document here instead of the empty string.
    // The speech-to-text should pause while the walking page is paused, so this only
    // needs a snapshot of the content recorded so far.

    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      _accelerometerValues = [event];
    });
    // Subscribe to accelerometer events

    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _checkAccel();
    });
  }

  void onSpeechRecognized() {
    if (!mounted) return;

    final finalText = sr.getLastRecognizedText();
    final partialText = sr.getLastPartialText();
    final error = sr.getLastError();

    if (!recordingRequested) return;

    setState(() {
      if (error.isNotEmpty) {
        speechError = error;
      }

      if (finalText.isNotEmpty) {
        final currentText = brainstormController.text.trimRight();

        brainstormController.text = currentText.isEmpty
            ? finalText
            : '$currentText $finalText';

        partialWords = '';
      } else {
        partialWords = partialText;
      }
    });
  }

  void _checkAccel() {
    if (_accelerometerValues.isEmpty || !mounted) return;

    final event = _accelerometerValues.last;

    accelcheck.accelUpdate(event.x, event.y, event.z);

    _updateRecording();
  }

  @override
  void dispose() {
    _timer.cancel();
    _accelerometerSubscription.cancel();
    sr.discarting();
    brainstormController.dispose();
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
                Positioned(
                  top: 12,
                  left: 12,
                  child: TimerCountDownScreen(
                    onRunningChanged: onTimerRunningChanged,
                  ),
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
                  if (recordingRequested && speechError.isNotEmpty)
                    Text(
                      'Microphone error: $speechError',
                      style: const TextStyle(color: Colors.red),
                    ),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: brainstormController,
                              readOnly: recordingRequested,
                              maxLines: null,
                              expands: true,
                              textAlignVertical: TextAlignVertical.top,
                              decoration: InputDecoration(
                                hintText: 'Your spoken ideas will appear here as you walk...',
                                border: InputBorder.none,
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          if (recordingRequested && partialWords.isNotEmpty)
                            Text(
                              partialWords,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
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
