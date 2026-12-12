import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class TimerCountDownScreenA extends StatefulWidget {
  const TimerCountDownScreenA({super.key});

  @override
  State<TimerCountDownScreenA> createState() {
    return _TimerCountDownScreenAState();
  }
}

class _TimerCountDownScreenAState extends State<TimerCountDownScreenA> {
  int remainingSeconds = 300;
  bool isRunning = false;
  Timer? timer;
  bool hasStarted = false;
  Future<void> editDuration() async {
    if (isRunning) return;

    final initialDuration = Duration(seconds: remainingSeconds);

    final selectedDuration = await showModalBottomSheet<Duration>(
      context: context,
      builder: (context) {
        Duration newDuration = initialDuration;

        return SafeArea(
          child: SizedBox(
            height: 300,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Set Walking Duration',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: CupertinoTimerPicker(
                    mode: CupertinoTimerPickerMode.ms,
                    initialTimerDuration: initialDuration,
                    onTimerDurationChanged: (duration) {
                      newDuration = duration;
                    },
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, newDuration);
                  },
                  child: const Text('Set Duration'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selectedDuration == null) return;

    setState(() {
      remainingSeconds = selectedDuration.inSeconds;
      hasStarted = false;
    });
  }

  String formatTime() {
    int minutes = remainingSeconds ~/ 60;
    int seconds = remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void startCountdown() {
    if (isRunning || remainingSeconds == 0) {
      return;
    }

    setState(() {
      isRunning = true;
      hasStarted = true;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
        });
      }

      if (remainingSeconds == 0) {
        timer.cancel();

        setState(() {
          isRunning = false;
        });
      }
    });
  }

  void pauseCountdown() {
    timer?.cancel();

    setState(() {
      isRunning = false;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Column(
            children: [
              Icon(
                Icons.directions_walk_rounded,
                size: 42,
                color: Color(0xFF167D75),
              ),
              SizedBox(height: 10),
              Text(
                'Your Walking Session',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF167D75),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Set your pace, enjoy your walk.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: isRunning ? null : editDuration,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    formatTime(),
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF167D75),
                    ),
                  ),
                  if (!isRunning)
                    const Text(
                      'Tap to adjust duration',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: isRunning || remainingSeconds == 0
                    ? null
                    : startCountdown,
                child: Text(hasStarted ? 'Resume' : 'Start'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: isRunning ? pauseCountdown : null,
                child: const Text('Pause'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
