import 'package:flutter/material.dart';
import 'package:my_data_manager/models/data_entry.dart';

Future<DataEntry?> showAddEntryDialog(BuildContext context) async {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  return showDialog<DataEntry>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Add New Entry'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          TextField(
            controller: descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 3,
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
        ElevatedButton(
          child: const Text('Add'),
          onPressed: () {
            // Validate that both fields are not empty before creating the entry.
            if (titleController.text.isNotEmpty && descriptionController.text.isNotEmpty) {
              Navigator.of(ctx).pop(DataEntry(
                title: titleController.text,
                description: descriptionController.text,
                timestamp: DateTime.now(),
              ));
            } else {
              // Optionally provide user feedback for incomplete fields.
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please fill in all fields.')),
              );
            }
          },
        ),
      ],
    ),
  );
}

//---

/// Shows a dialog to edit an existing data entry.
///
/// Returns the updated [DataEntry] object if the user taps 'Update',
/// otherwise returns null.
Future<DataEntry?> showEditEntryDialog(BuildContext context, DataEntry entry) async {
  final TextEditingController titleController = TextEditingController(text: entry.title);
  final TextEditingController descriptionController = TextEditingController(text: entry.description);

  return showDialog<DataEntry>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Edit Entry'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          TextField(
            controller: descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 3,
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
        ElevatedButton(
          child: const Text('Update'),
          onPressed: () {
            if (titleController.text.isNotEmpty && descriptionController.text.isNotEmpty) {
              Navigator.of(ctx).pop(DataEntry(
                id: entry.id, // Keep the original ID
                title: titleController.text,
                description: descriptionController.text,
                timestamp: entry.timestamp, // Preserve the original creation timestamp
              ));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please fill in all fields.')),
              );
            }
          },
        ),
      ],
    ),
  );
}

//---

/// Shows a generic confirmation dialog with customizable title and content.
///
/// Returns `true` if the user confirms, and `false` if they cancel.
Future<bool?> showConfirmationDialog(BuildContext context, {required String title, required String content}) async {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.of(ctx).pop(false);
          },
        ),
        TextButton(
          child: const Text('Confirm'),
          onPressed: () {
            Navigator.of(ctx).pop(true);
          },
        ),
      ],
    ),
  );
}