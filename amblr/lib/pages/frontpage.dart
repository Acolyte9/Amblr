// this should be the main version of the frontpage os far
// this is the A version of the frontpage
//

import 'package:amblr/objects/note.dart';
import 'package:amblr/objects/storagehandler.dart';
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            textStyle: const TextStyle(fontSize: 18),
          ),
        ),
      ),
      home: Scaffold(
        backgroundColor: const Color(0xFFF8F8F2),
        appBar: AppBar(
          flexibleSpace: Image.asset(
            'assets/FirstPicExample.jpg',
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Amblr',
                       style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -2,
                        shadows: [
                          Shadow(
                          color: Colors.black54,
                          blurRadius: 12,
                          offset: Offset(0, 3),
                        ),
                      ],
                     ),
                    ),
                    // Short description of what the app helps users do.
                    const Text(
                    'Brainstorm while Walking',
                     style: TextStyle(
                     fontSize: 20,
                     fontWeight: FontWeight.w500,
                     color: Colors.white,
                     letterSpacing: 1,
                     shadows: [
                      Shadow(
                      color: Colors.black54,
                      blurRadius: 8,
                        ),
                       ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: Builder(
                        builder: (context) => SizedBox(
                        height: 70,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF245C46),
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          ),
                       ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const Walkingpage(),
                              ),
                            );
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Start Walking Brainstorming',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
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
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    child: const Text('All Yours Brainstorms'),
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
              ),
              Expanded(
                child: ColoredBox(
                    color: const Color(0xFFF0F4EE),
                    child: FutureBuilder<List<Note>>(
                    future: notesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Could not load notes.'),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final notes = snapshot.data!;
                      if (notes.isEmpty) {
                        return const Center(
                          child: Text('No saved brainstorms yet.'),
                        );
                      }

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
                              'Amblr helps you capture ideas while you walk',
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
