import 'dart:async';

import 'package:amblr/objects/note.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class StorageHandler {
  final Future<Database> DB;
  static Future<Database> initDatabase({String? path}) async {
    final dbPath = path ?? join(await getDatabasesPath(), 'storage.db');

    return openDatabase(dbPath, onCreate: createSchema, version: 1);
  }

  static Future<void> createSchema(Database db, int version) async {
    await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            created STRING NOT NULL,
            modified STRING NOT NULL
          )
          ''');
  }

  ///database parameter can be left null, exists to allow database injecting for testing purposes
  StorageHandler({Future<Database>? database})
    : DB = database ?? initDatabase();

  ///Inserts a Note object into database
  ///
  ///Returns an integer - the primary key id of that note
  ///Automatically assigns the note with its new id

  Future<int> insert(Note note) async {
    var db = await DB;
    int res = await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    note.id = res;

    return res;
  }

  ///Returns a list of all Note objects inside the database
  ///
  ///TODO:
  ///Add way to sort (either through SQLite syntax or other means)
  ///Add pagination & lazy loading
  Future<List<Note>> getNotes() async {
    var db = await DB;
    final List<Map<String, Object?>> notes = await db.query('notes');
    return [
      // for (final {
      //       'id': id as int,
      //       'title': title as String,
      //       'body': body as String,
      //       'created': created as String,
      //       'modified': modified as String,
      //     }
      //     in notes)
      //   Note(
      //     id: id,
      //     title: title,
      //     body: body,
      //     created: DateTime.parse(created),
      //     modified: DateTime.parse(modified),
      //   ),
          for ( final note in notes)
        Note(
          id: note['id'] as int,
          title: note['title'] as String,
          body: note['body'] as String,
          created: note['created'] != null ? DateTime.tryParse(note['created'] as String) : null,
          // created: note['created'] as DateTime,
          modified: note['modified'] != null ? DateTime.tryParse(note['modified'] as String) : null,
          // modified: note['modified'] as DateTime,
        ),
    ];
  }
  Future<Note> getNote(int id) async {
    var db = await DB;
    final Map<String, Object?> note = (await db.query('notes', where: 'id = ?', whereArgs: [id]))[0];
    return Note(
            id: (note['id'] as int),
            title: note['title'] as String,
            body: note['body'] as String,
            created: note['created'] != null ? DateTime.parse(note['created'] as String) : null,
            // created: note['created'] as DateTime,
            modified: note['modified'] != null ? DateTime.parse(note['modified'] as String) : null,
            // modified: note['modified'] as DateTime,
            );
  }

  ///Updates an existing Note object inside the database
  ///
  ///Returns an int for number of changes made (should only be 1)
  Future<int> update(Note note) async {
    if (note.id == null) {
      throw ArgumentError.notNull();
    }
    var db = await DB;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  ///Deletes an existing Note object inside the database
  ///
  ///Returns an int for number of changes made (should only be 1)
  Future<int> delete(Note note) async {
    if (note.id == null) {
      throw ArgumentError.notNull();
    }
    var db = await DB;
    return await db.delete('notes', where: 'id = ?', whereArgs: [note.id]);
  }

  ///Deletes an object by id
  ///returns -1 for invalid id
  ///be very careful with what ids get sent in, this is only temporary until we decide how to handle deletecheck
  Future<int> delete_by_id(int id) async {
    if(id == 0)
      return -1;
    
    
    var db = await DB;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  ///Closes the database
  ///
  ///Only really needed for testing purposes
  Future<void> close() async {
    var db = await DB;
    db.close();
  }
}
