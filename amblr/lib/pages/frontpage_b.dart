//this class is for the A/B testing
// this is the B version of the fronpage, the layout is a little different.

import 'package:amblr/objects/note.dart';
import 'package:amblr/objects/storagehandler.dart';
import 'package:flutter/material.dart';

import 'walkingpage.dart';

class FrontpageB extends StatefulWidget {
  const FrontpageB({super.key});

  @override
  State<FrontpageB> createState() => FrontpageBState();
}

class FrontpageBState extends State<FrontpageB> {
  final storage = StorageHandler();
  late Future<List<Note>> notesFuture = storage.getNotes();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(170, 32, 48, 20),
        elevation: 0,
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: const Color.fromARGB(255, 255, 255, 255),
            ),
            icon: const Icon(Icons.info_outline, size: 18),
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
                      'Built by Hendrix College computer science students '
                      'for the Hendrix College Writing Center.',
                    ),
                    actionsAlignment: MainAxisAlignment.center,
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        child: const Text('Close'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/FirstPicExample.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 150),
            // amblr in the left and not in the middle like frontpage A, to test if it makes a difference in the user experience
            const Padding(
              padding: EdgeInsets.only(left: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Amblr',
                  style: TextStyle(
                    fontSize: 54,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color.fromARGB(190, 242, 229, 190),
                  borderRadius: BorderRadius.all(Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Recent Brainstorms',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 48, 74, 1),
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
                        future: notesFuture,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const Text('Could not load notes.');
                          }

                          final notes = snapshot.data ?? <Note>[];

                          if (notes.isEmpty) {
                            return const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.list_alt_outlined,
                                    size: 44,
                                    color: Color.fromARGB(255, 48, 74, 1),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'No Brainstorms Yet',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color.fromARGB(255, 48, 74, 1),
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Your ideas will appear here.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color.fromARGB(255, 48, 74, 1),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.only(top: 8, bottom: 16),
                            itemCount: notes.length,
                            itemBuilder: (context, index) {
                              return Card(
                                color: const Color.fromARGB(255, 255, 252, 246),
                                child: ListTile(
                                  title: Text(
                                    notes[index].title ?? 'Untitled brainstorm',
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // in the B version, the Scaffold has the button at the bottom of the front page, instead of below the title
            Padding(
              padding: const EdgeInsets.all(12),
              child: ElevatedButton(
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
                child: const Text('Start Walking Brainstorming'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
