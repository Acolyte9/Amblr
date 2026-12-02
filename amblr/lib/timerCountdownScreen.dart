
import 'dart:async';
import 'package:flutter/material.dart';

class TimerCountDownScreen extends StatefulWidget {
  const TimerCountDownScreen({super.key});

  @override
  State<TimerCountDownScreen> createState() =>
      _TimerCountDownScreenState();
}

class _TimerCountDownScreenState extends State<TimerCountDownScreen> {
  int selectedMinutes = 5;
  int remainingSeconds = 300;
  bool isRunning = false;
  bool hasStarted = false;
  Timer? timer;

  String formatTime() {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void startCountdown() {
    if (isRunning || remainingSeconds == 0) return;

    timer?.cancel();

    setState(() {
      isRunning = true;
      hasStarted = true;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      setState(() {
        if (remainingSeconds > 0) {
          remainingSeconds--;
        }

        if (remainingSeconds == 0) {
          isRunning = false;
          timer.cancel();
        }
      });
    });
  }

  void pauseCountdown() {
    timer?.cancel();

    setState(() {
      isRunning = false;
    });
  }

  void resetCountdown() {
    timer?.cancel();

    setState(() {
      remainingSeconds = selectedMinutes * 60;
      isRunning = false;
      hasStarted = false;
    });
  }

  void changeDuration(int minutes) {
    timer?.cancel();

    setState(() {
      selectedMinutes = minutes;
      remainingSeconds = minutes * 60;
      isRunning = false;
      hasStarted = false;
    });
  }

  Future<void> showDurationPicker() async {
    int chosenMinutes = selectedMinutes;

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Set walking duration'),
          content: StatefulBuilder(
            builder: (context, updateDialog) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Choose your brainstorming time'),
                  const SizedBox(height: 16),
                  DropdownButton<int>(
                    value: chosenMinutes,
                    isExpanded: true,
                    items: List.generate(60, (index) => index + 1)
                        .map(
                          (minutes) => DropdownMenuItem(
                            value: minutes,
                            child: Text('$minutes minutes'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        updateDialog(() {
                          chosenMinutes = value;
                        });
                      }
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, chosenMinutes),
              child: const Text('Set Duration'),
            ),
          ],
        );
      },
    );

    if (!mounted || result == null) return;
    changeDuration(result);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.timer_outlined,
                  size: 18,
                  color: Color(0xFF245C46),
                ),
                const SizedBox(width: 6),
                Text(
                  formatTime(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  tooltip: 'Custom duration',
                  icon: const Icon(Icons.tune, size: 20),
                  onPressed: showDurationPicker,
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: isRunning
                      ? pauseCountdown
                      : (remainingSeconds > 0
                          ? startCountdown
                          : null),
                  child: Text(isRunning
                      ? 'Pause'
                      : hasStarted
                          ? 'Resume'
                          : 'Start'),
                ),
                TextButton(
                  onPressed: resetCountdown,
                  child: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
