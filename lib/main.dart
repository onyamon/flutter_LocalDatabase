import 'package:flutter/material.dart';
import 'services/database_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: NotesScreen(),
    );
  }
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {

  List<Map<String, dynamic>> notes = [];
  List<Map<String, dynamic>> tags = [];
  List<int> selectedTags = [];
  Map<int, List<Map<String, dynamic>>> noteTags = {};

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotes();
    loadTags();
  }

  // ---------------- LOAD NOTES ----------------

  Future loadNotes() async {

    final data = await DatabaseHelper.instance.getNotes();

    notes = data;

    for (var note in data) {
      await loadNoteTags(note["id"]);
    }

    setState(() {
      isLoading = false;
    });

  }

  // ---------------- LOAD TAGS ----------------

  Future loadTags() async {

    final data = await DatabaseHelper.instance.getTags();

    setState(() {
      tags = data;
    });

  }

  // ---------------- LOAD TAGS OF NOTE ----------------

  Future loadNoteTags(int noteId) async {

    final data = await DatabaseHelper.instance.getTagsByNote(noteId);

    noteTags[noteId] = data;

  }

  // ---------------- DELETE NOTE ----------------

  Future deleteNote(int id) async {

    await DatabaseHelper.instance.deleteNote(id);

    loadNotes();

  }

  // ---------------- ADD NOTE DIALOG ----------------

  void showAddNoteDialog() {

    selectedTags.clear(); // reset tags

    final titleController = TextEditingController();
    final contentController = TextEditingController();

    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(

          title: const Text("Add Note"),

          content: SingleChildScrollView(
            child: Column(
              children: [

                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: "Title",
                  ),
                ),

                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    labelText: "Content",
                  ),
                ),

                const SizedBox(height: 10),

                TextButton(
                  onPressed: () async {

                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );

                    if (date != null) {
                      selectedDate = date;
                    }

                  },
                  child: const Text("Select Deadline"),
                ),

                const SizedBox(height: 10),

                const Text("Tags"),

                Column(
                  children: tags.map((tag) {

                    return CheckboxListTile(

                      title: Text(tag["name"]),

                      value: selectedTags.contains(tag["id"]),

                      onChanged: (value) {

                        setState(() {

                          if (value == true) {
                            selectedTags.add(tag["id"]);
                          } else {
                            selectedTags.remove(tag["id"]);
                          }

                        });

                      },

                    );

                  }).toList(),
                ),

              ],
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {

                int noteId = await DatabaseHelper.instance.insertNote({
                  "title": titleController.text,
                  "content": contentController.text,
                  "created_at": DateTime.now().toString(),
                  "deadline": selectedDate?.toString() ?? ""
                });

                for (int tagId in selectedTags) {
                  await DatabaseHelper.instance.addTagToNote(noteId, tagId);
                }

                Navigator.pop(context);

                loadNotes();

              },
              child: const Text("Save"),
            ),

          ],

        );

      },
    );

  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Notes App"),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
          ? const Center(child: Text("No Notes"))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {

                final note = notes[index];

                return Card(
                  child: ListTile(

                    title: Text(note["title"]),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(note["content"]),

                        if (note["deadline"] != null &&
                            note["deadline"] != "")
                          Text(
                            "Deadline: ${note["deadline"]}",
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),

                        if (noteTags[note["id"]] != null)
                          Wrap(
                            children: noteTags[note["id"]]!
                                .map((tag) => Container(
                                      margin: const EdgeInsets.only(
                                          right: 5, top: 5),
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade100,
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        tag["name"],
                                        style: const TextStyle(
                                            fontSize: 12),
                                      ),
                                    ))
                                .toList(),
                          ),

                      ],
                    ),

                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        deleteNote(note["id"]);
                      },
                    ),

                  ),
                );

              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showAddNoteDialog();
        },
        child: const Icon(Icons.add),
      ),

    );

  }

}