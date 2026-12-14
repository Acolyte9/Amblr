// import 'dart:async';
import 'package:amblr/objects/note.dart';
import 'package:amblr/objects/storagehandler.dart';
import 'package:amblr/pages/finishwalkpage.dart';
import 'package:flutter/material.dart';

// import 'package:amblr/objects/accelerationcheck.dart';

class AmblrPauseDisplay extends StatefulWidget {
  // final Note document;
  final String text;
  const AmblrPauseDisplay({
    super.key,
    // required this.accelcheck,
    // required this.document,
    required this.text,
  });

  // final Accelcheck? accelcheck;
  // bool awaitunpause = false;

  // void unpause() {
  //   awaitunpause = true;
  // }

  @override
  State<StatefulWidget> createState() => PauseDisplayState();
}

class PauseDisplayState extends State<AmblrPauseDisplay> {
  // late Timer _timer;

  Future<Note> saveDocument() async {
    // try
    // {
    StorageHandler storage = StorageHandler();
    // await

    Note newNote = Note(
        body: widget.text,
        // id: widget.document.id,
        id: 0,
        // title: widget.document.title,
        title: '',
        created: DateTime.now(),
        modified: DateTime.now(),
      );

    int id_ = await storage.insert(newNote);
    newNote.setId(id_);

    return newNote;

    // if (!mounted) return;

    // titleController.text = title;

    // ScaffoldMessenger.of(context).showSnackBar(
    //   const SnackBar(content: Text('Document saved!')),
    // );
    // } catch (error) {
    //   if (!mounted) return;

    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(content: Text('Could not save document: $error')),
    //   );
    // } finally {
    //   if (mounted) {
    //     setState(() {
    //       isSaving = false;
    //     });
    //   }
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Paused'),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Resume'),
            ),

            const SizedBox(height: 12),
            ElevatedButton(
              key: const Key("HomepageButton"),
              style: ElevatedButton.styleFrom(
                textStyle: TextStyle(fontSize: 20),
                backgroundColor: Colors.green,
              ),
              onPressed: () async {
                Note document = await saveDocument();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => Finishwalkpage(
                      // id: widget.document.id
                      document: document
                      ),
                  ),
                  ModalRoute.withName('/'),
                );
              },
              child: const Text('Finish'),
            ),
          ],
        ),
      ),
    );
  }

  // void unpause() {
  //   Navigator.pop(context);
  // }

  // @override
  // void initState() {
  //   super.initState();
  //   _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
  //     setState(() {
  //       if (this.awaitunpause) {

  //       }
  //     });
  //   });
  // }
}
