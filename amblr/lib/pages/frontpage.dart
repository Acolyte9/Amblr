// this should be the main version of the frontpage os far
// this is the A version of the frontpage
//

import 'package:amblr/objects/note.dart';
import 'package:amblr/objects/storagehandler.dart';
import 'package:amblr/pages/editpage.dart';
import 'package:flutter/material.dart';

import 'walkingpage.dart';

class Frontpage extends StatefulWidget {
  const Frontpage({super.key});

  @override
  State<Frontpage> createState() => FrontClassExtension();
}

class FrontClassExtension extends State<Frontpage> {
  final storage = StorageHandler();
  late Future<List<Note>> notesFuture = storage.getNotes();

  void _keeptrackofdocumentchanges(int id) {
    setState(() {
      notesFuture = storage.getNotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/FirstPicExample.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          // added a stack, so that the button can be placed at the bottom of the screen
          // and the list can scroll right above it
          children: [
            Column(
              children: [
                const SizedBox(height: 150),
                const Text(
                  'Amblr',
                  style: TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
                const SizedBox(height: 24),
                // button to start a new brainstorming session under the title
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(280, 60),
                    shape: const StadiumBorder(),
                    backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                    foregroundColor: const Color.fromARGB(255, 48, 74, 1),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const Walkingpage()),
                    );
                  },
                  child: const Text(
                    'Start Walking Brainstorming',
                    style: TextStyle(
                      fontSize: 22,
                      color: Color.fromARGB(255, 82, 126, 2),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    decoration: const BoxDecoration(
                      color: Color.fromARGB(189, 231, 221, 190),
                      borderRadius: BorderRadius.all(Radius.circular(28)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Center(
                                child: Text(
                                  'Recent Brainstorms',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Color.fromARGB(255, 48, 74, 1),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              onPressed: () {
                                setState(() {
                                  notesFuture = storage.getNotes();
                                });
                              },
                            ),
                          ],
                        ),
                        Expanded(
                          child: FutureBuilder<List<Note>>(
                            // this is the future that will be used to get the list of notes from the storage handler
                            future: notesFuture,
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                // if there is any kind of error, display a message to the user
                                return const Text('Could not load notes.');
                                // return Text(snapshot.error as String);
                              }

                              if (!snapshot.hasData) {
                                return const Center(child: CircularProgressIndicator());
                                }
                              final notes = snapshot.data ?? <Note>[];
                              // it checks and
                              // if the list of notes is empty, display a message to the user

                              // Shows a notebook icon and a message when there are no saved notes.
                              if (notes.isEmpty) {
                                return const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.list_alt_outlined,
                                        size: 60,
                                        color: Color.fromARGB(255, 41, 61, 2),
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'No Brainstorms Yet',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Color.fromARGB(255, 41, 61, 2),
                                        ),
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        'Your ideas will appear here.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Color.fromARGB(255, 48, 74, 1),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              // this will display this most 3 recent notes in the front page
                              // we pick 3 to avoid having a lot of notes in the front page
                              final recentNotes = notes.take(3).toList();

                              return Column(
                                children: [
                                  Expanded(
                                    child: ListView.builder(
                                      padding: const EdgeInsets.only(top: 8),
                                      itemCount: recentNotes.length,
                                      itemBuilder: (context, index) {
                                        final note = recentNotes[index];

                                        return Card(
                                          color: const Color.fromARGB(
                                            255,
                                            255,
                                            252,
                                            246,
                                          ),
                                          child: ListTile(
                                            title: Text(
                                              note.title ??
                                                  'Untitled brainstorm',
                                              textAlign: TextAlign.center,
                                              // if there is no title in the note, display "Untitled brainstorm"
                                              // otherwise, display the title of the note
                                            ),
                                            onTap: () {
                                              Navigator.push<void>(
                                                context,
                                                MaterialPageRoute<void>(
                                                  builder: (context) {
                                                    return DocumentEditorScreen(
                                                      document: note, 
                                                      onReturn: _keeptrackofdocumentchanges,
                                                      );
                                                    // _keeptrackofdocumentchanges();
                                                  },
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  // opens the full list in a kind of  panel at the bottom of the screen, when the user has more than 3
                                  TextButton(
                                    onPressed: () {
                                      showModalBottomSheet(
                                        context: context,
                                        builder: (sheetContext) {
                                          return Column(
                                            children: [
                                              const Padding(
                                                padding: EdgeInsets.all(16),
                                                child: Text(
                                                  'Click here to view all brainstorms',
                                                  style: TextStyle(
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: ListView.builder(
                                                  itemCount: notes.length,
                                                  itemBuilder: (context, index) {
                                                    final note = notes[index];

                                                    return ListTile(
                                                      leading: const Icon(
                                                        Icons.list_alt_outlined,
                                                      ),
                                                      title: Text(
                                                        note.title ?? 'Untitled brainstorm',
                                                      ),
                                                      onTap: () {
                                                        Navigator.push<void>(
                                                          context,
                                                          MaterialPageRoute<void>(
                                                            builder: (context) {
                                                              return DocumentEditorScreen(
                                                                document: note, 
                                                                onReturn: _keeptrackofdocumentchanges,
                                                                );
                                                              // _keeptrackofdocumentchanges();
                                                            },
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    child: const Text('All Your Brainstorms'),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // this places the About button right in the top-right corner
            SafeArea(
              // safearea  to make sure the button is not covered by other stuff
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Align(
                  alignment: Alignment.topRight,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color.fromARGB(200, 32, 48, 20),
                      foregroundColor: const Color.fromARGB(255, 255, 255, 255),
                    ),
                    icon: const Icon(Icons.info_outline, size: 20),
                    label: const Text('About'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: const Text(
                              'What is Amblr?',
                              textAlign: TextAlign.center,
                            ),
                            content: const Text(
                              'Amblr helps you capture ideas while you walk.\n\n'
                              'Built by Hendrix College computer science students\n'
                              'for the Hendrix College Writing Center.',
                              textAlign: TextAlign.center,
                            ),
                            actionsAlignment: MainAxisAlignment.center,
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                },
                                child: const Text(
                                  'Close',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
