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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                decoration: const BoxDecoration(
                  color: Color.fromARGB(190, 242, 229, 190),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                              fontSize: 20,
                              color: Color.fromARGB(255, 48, 74, 1),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Refresh brainstorms',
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
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (snapshot.hasError) {
                            return const Text('Could not load notes.');
                          }

                          final notes = snapshot.data ?? <Note>[];
                          if (notes.isEmpty) {
                            return const Text('No saved brainstorms yet.');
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
              padding: EdgeInsets.only(
                top: 12,
                bottom: 12 + MediaQuery.of(context).padding.bottom,
              ),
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
