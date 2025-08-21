import 'package:firebase_database/firebase_database.dart';

class DataEntry {
  String? id;
  String title;
  String description;
  DateTime timestamp; // This is the new field

  DataEntry({
    this.id,
    required this.title,
    required this.description,
    required this.timestamp,
  });

  // Factory constructor to create a DataEntry from a Firebase DataSnapshot
  factory DataEntry.fromSnapshot(DataSnapshot snapshot) {
    // Cast the snapshot value to a Map for easy access
    final Map<String, dynamic> data =
    Map<String, dynamic>.from(snapshot.value as Map);
    return DataEntry(
      id: snapshot.key, // Use snapshot.key for the entry ID
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      // Convert the timestamp from a numerical value (milliseconds) to a DateTime object
      timestamp: DateTime.fromMillisecondsSinceEpoch(data['timestamp']),
    );
  }

  // Method to convert the DataEntry object to a JSON-compatible map for Firebase
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      // Convert the DateTime object to a numerical value (milliseconds)
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}