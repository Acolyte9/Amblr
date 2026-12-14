import 'package:amblr/objects/note.dart';
import 'package:amblr/objects/storagehandler.dart';
import 'package:amblr/pages/frontpage.dart';
import 'package:flutter/material.dart';

import 'editpage.dart';

import 'package:amblr/pages/walkingpage.dart';

class Finishwalkpage extends StatefulWidget {
  Note document;
  final StorageHandler storage = StorageHandler();

  Finishwalkpage({
    super.key,
    required this.document,
    // required this.storage,
  });

    @override
  State<Finishwalkpage> createState() => _FinishwalkpageState();
}
class _FinishwalkpageState extends State<Finishwalkpage> {
  // Note document;
  // final StorageHandler storage = StorageHandler();

  // Finishwalkpage({
  //   super.key,
  //   required this.document,
  //   // required this.storage,
  // });

  Future<void> _keeptrackofdocumentchanges(int id) async {
    Note documentupdate = await widget.storage.getNote(id); 
    setState(() {
      widget.document = documentupdate;
    });
  }
  // StorageHandler storage = StorageHandler();
  // storage.update(
  //   Note(
  //     body: document.body,
  //     id: document.id,
  //     title: document.title,
  //     created: DateTime.now(),
  //     modified: DateTime.now(),
  //   ));

  // });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 200, 255, 200),
        title: const Text('Finished!'),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsetsGeometry.fromLTRB(20, 20, 20, 200), 
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 10,
            children: [
              const Text(
                'Brainstorming Complete',
                style: TextStyle(fontSize: 15),
                ),
              ElevatedButton(
                key: const Key("HomepageButton"),
                style: ElevatedButton.styleFrom(
                  textStyle: TextStyle(fontSize: 20),
                  backgroundColor: Colors.green,
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) {
                        return Frontpage();
                      },
                    ),
                  );
                  // Navigator.popUntil(
                  //   context,
                  //   ModalRoute.withName('/frontpage')
                  //   );
                },
                child: const Text('Home'),
              ),
              ElevatedButton(
                key: const Key("EditpageButton"),
                style: ElevatedButton.styleFrom(
                  textStyle: TextStyle(fontSize: 20),
                  backgroundColor: Colors.grey,
                ),
                onPressed: () {
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) {
                        return DocumentEditorScreen(
                          document: widget.document, 
                          onReturn: _keeptrackofdocumentchanges,
                          );
                        // _keeptrackofdocumentchanges();
                      },
                    ),
                  );
                  _keeptrackofdocumentchanges(widget.document.id);
                },
                child: const Text('Edit'),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    (widget.document.body as String).isEmpty
                        ? 'This brainstorming session appears to have been pleasingly quiet...'
                        : widget.document.body as String,
                        // : document.created as String,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: (widget.document.body as String).isEmpty
                          ? Colors.grey
                          : Colors.black87,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
