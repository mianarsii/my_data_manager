import 'package:firebase_database/firebase_database.dart';
import 'package:my_data_manager/models/data_entry.dart';
import 'package:my_data_manager/services/local_storage_service.dart';

class FirebaseDatabaseService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  String? _userEmailKey;

  // Initializes the user key from local storage.
  Future<void> initializeUserKey() async {
    final email = await LocalStorageService.getUserEmail();
    if (email != null) {
      _userEmailKey = email.replaceAll('.', '_').replaceAll('@', '_');
    } else {
      // Handle the case where the user email is not available.
      print('User email not found in local storage.');
    }
  }

  // Returns the reference to the current user's data node.
  DatabaseReference getUserDataRef() {
    if (_userEmailKey == null) {
      throw Exception('User email key not initialized. Call initializeUserKey first.');
    }
    return _database.child('users').child(_userEmailKey!);
  }

  // Returns the reference to the 'data_entries' node for the user.
  DatabaseReference getUserEntriesRef() {
    return getUserDataRef().child('data_entries');
  }

  // Returns the reference to the 'profile' node for the user.
  DatabaseReference getUserProfileRef() {
    return getUserDataRef().child('profile');
  }

  // Adds a new entry to the database.
  Future<void> addEntry(DataEntry entry) async {
    final newEntryRef = getUserEntriesRef().push();
    await newEntryRef.set(entry.toJson());
  }

  // Updates an existing entry in the database.
  Future<void> updateEntry(DataEntry entry) async {
    if (entry.id == null) {
      throw Exception('Entry ID is required for updating.');
    }
    await getUserEntriesRef().child(entry.id!).update(entry.toJson());
  }

  // Deletes an entry from the database using its ID.
  Future<void> deleteEntry(String entryId) async {
    await getUserEntriesRef().child(entryId).remove();
  }

  // Provides a real-time stream of data entries.
  Stream<List<DataEntry>> getEntriesStream() {
    return getUserEntriesRef().onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        return [];
      }
      final List<DataEntry> entries = [];
      data.forEach((key, value) {
        // Use the DataEntry.fromSnapshot factory constructor
        entries.add(DataEntry.fromSnapshot(event.snapshot.child(key)));
      });
      return entries;
    });
  }
}