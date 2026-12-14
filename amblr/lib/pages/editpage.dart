import 'package:flutter/material.dart';
import 'package:amblr/objects/note.dart';
import 'package:amblr/objects/storagehandler.dart';

typedef AmblrEditedCallback = Function(int id);

class DocumentEditorScreen extends StatefulWidget {
  // final String documentId;
  Note document;
  final StorageHandler storage = StorageHandler();
  final AmblrEditedCallback onReturn;
  

  DocumentEditorScreen({
    super.key,
    // required this.documentId,
    required this.document,
    // required this.storage,
    required this.onReturn,
  });

  @override
  State<DocumentEditorScreen> createState() {
    return _DocumentEditorScreenState();
  }
}

class _DocumentEditorScreenState extends State<DocumentEditorScreen> {
  // final DocumentStorage storage = DocumentStorage();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController textController = TextEditingController();

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    titleController.text = (widget.document.title).toString();
    textController.text = (widget.document.body).toString();
  }

  @override
  void dispose() {
    // setState(() {
    //   widget.onReturn(widget.document.id);
    // });
    textController.dispose();
    super.dispose();
  }

  Future<void> saveDocument() async {
    setState(() {
      isSaving = true;
    });

    final title = titleController.text.trim().isEmpty
        ? 'Untitled Document'
        : titleController.text.trim();
    titleController.text = title;

    Note newnote = Note(
      body: textController.text, 
      id: widget.document.id, 
      title: title, 
      created: widget.document.created,
      modified: DateTime.now(),
    );

    try {
      await widget.storage.update(newnote);

      if (!mounted) return;

      titleController.text = title;
      widget.document = newnote;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document saved!')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save document: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
          widget.onReturn(widget.document.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 200, 255, 200),
        title: TextField(
          controller: titleController,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          decoration: const InputDecoration(
            hintText: 'Untitled Document',
            border: InputBorder.none,
          ),
        ),
        actions: [
          IconButton(
            onPressed: (isSaving ? null : saveDocument),
            icon: const Icon(Icons.save),
            tooltip: 'Save document',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: textController,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          decoration: const InputDecoration(
            hintText: 'Start writing your document...',
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}
