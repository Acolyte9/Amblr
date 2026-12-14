import 'package:flutter/cupertino.dart';

import 'dart:async';

import 'package:flutter/material.dart';

class TimerCountDownScreen extends StatefulWidget {
  final ValueChanged<bool>? onRunningChanged;

  const TimerCountDownScreen({super.key, this.onRunningChanged});

  @override
  State<TimerCountDownScreen> createState() => _TimerCountDownScreenState();
}

class _TimerCountDownScreenState extends State<TimerCountDownScreen> {
  int selectedDurationSeconds = 300;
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
    widget.onRunningChanged?.call(true);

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

      if (remainingSeconds == 0) {
        widget.onRunningChanged?.call(false);
      }
    });
  }

  void pauseCountdown() {
    timer?.cancel();

    setState(() {
      isRunning = false;
    });
    widget.onRunningChanged?.call(false);
  }

  void resetCountdown() {
    timer?.cancel();

    setState(() {
      remainingSeconds = selectedDurationSeconds;
      isRunning = false;
      hasStarted = false;
    });
    widget.onRunningChanged?.call(false);
  }

  Future<void> showCustomDurationPicker() async {
    if (isRunning) return;

    Duration chosenDuration = Duration(seconds: remainingSeconds);

    final result = await showModalBottomSheet<Duration>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: 300,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Custom Walking Duration',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: CupertinoTimerPicker(
                    mode: CupertinoTimerPickerMode.ms,
                    initialTimerDuration: chosenDuration,
                    onTimerDurationChanged: (duration) {
                      chosenDuration = duration;
                    },
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF245C46),
                  ),
                  onPressed: () {
                    Navigator.pop(sheetContext, chosenDuration);
                  },
                  child: const Text('Set Duration'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || result == null) return;

    timer?.cancel();

    setState(() {
      selectedDurationSeconds = result.inSeconds;
      remainingSeconds = result.inSeconds;
      isRunning = false;
      hasStarted = false;
    });
    widget.onRunningChanged?.call(false);
  }

  Future<void> editTimeManually() async {
    if (isRunning) return;

    final controller = TextEditingController(text: formatTime());

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        String? errorMessage;

        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Enter Walking Duration'),
              content: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.datetime,
                decoration: InputDecoration(
                  labelText: 'Minutes:Seconds',
                  hintText: '05:00',
                  helperText: 'Example: 12:30',
                  errorText: errorMessage,
                  border: const OutlineInputBorder(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    final parts = controller.text.trim().split(':');

                    final minutes = parts.length == 2
                        ? int.tryParse(parts[0])
                        : null;
                    final seconds = parts.length == 2
                        ? int.tryParse(parts[1])
                        : null;

                    if (minutes == null ||
                        seconds == null ||
                        minutes < 0 ||
                        minutes > 59 ||
                        seconds < 0 ||
                        seconds > 59 ||
                        (minutes == 0 && seconds == 0)) {
                      updateDialog(() {
                        errorMessage = 'Enter a valid time, like 12:30';
                      });
                      return;
                    }

                    Navigator.pop(dialogContext, minutes * 60 + seconds);
                  },
                  child: const Text('Set Duration'),
                ),
              ],
            );
          },
        );
      },
    );

    // Dispose after the dialog finishes closing.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });

    if (!mounted || result == null) return;

    timer?.cancel();

    setState(() {
      selectedDurationSeconds = result;
      remainingSeconds = result;
      isRunning = false;
      hasStarted = false;
    });
    widget.onRunningChanged?.call(false);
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                InkWell(
                  onTap: isRunning ? null : editTimeManually,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Text(
                      formatTime(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF245C46),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Set custom time',
                  icon: const Icon(Icons.access_time, size: 20),
                  onPressed: isRunning ? null : showCustomDurationPicker,
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF245C46),
                  ),
                  onPressed: isRunning
                      ? pauseCountdown
                      : (remainingSeconds > 0 ? startCountdown : null),
                  child: Text(
                    isRunning
                        ? 'Pause'
                        : hasStarted
                        ? 'Resume'
                        : 'Start',
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF245C46),
                  ),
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
