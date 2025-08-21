import 'package:flutter/material.dart';
import 'package:my_data_manager/models/data_entry.dart';
import 'package:my_data_manager/services/firebase_database_service.dart';
import 'package:my_data_manager/services/local_storage_service.dart';
import 'package:my_data_manager/widgets/entry_dialogs.dart'; // We'll create this

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseDatabaseService _firebaseService = FirebaseDatabaseService();
  List<DataEntry> _dataEntries = [];
  List<DataEntry> _filteredEntries = [];
  bool _isLoading = true;
  String? _userEmail;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeUserAndFetchData();
    _searchController.addListener(_filterEntries);
  }

  Future<void> _initializeUserAndFetchData() async {
    await _firebaseService.initializeUserKey();
    _userEmail = await LocalStorageService.getUserEmail();
    _firebaseService.getEntriesStream().listen((entries) {
      setState(() {
        _dataEntries = entries;
        _filterEntries(); // Apply filter after data updates
        _isLoading = false;
      });
    }, onError: (error) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('Failed to load data: $error');
    });
  }

  void _filterEntries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredEntries = _dataEntries.where((entry) {
        return entry.title.toLowerCase().contains(query) ||
            entry.description.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _addEntry() async {
    final newEntry = await showAddEntryDialog(context);
    if (newEntry != null) {
      try {
        await _firebaseService.addEntry(newEntry);
        // Data will automatically update via stream
      } catch (e) {
        _showErrorDialog('Failed to add entry: $e');
      }
    }
  }

  Future<void> _editEntry(DataEntry entry) async {
    final updatedEntry = await showEditEntryDialog(context, entry);
    if (updatedEntry != null) {
      try {
        await _firebaseService.updateEntry(updatedEntry);
        // Data will automatically update via stream
      } catch (e) {
        _showErrorDialog('Failed to update entry: $e');
      }
    }
  }

  Future<void> _deleteEntry(String entryId) async {
    final confirm = await showConfirmationDialog(context,
        title: 'Delete Entry',
        content: 'Are you sure you want to delete this entry?');
    if (confirm == true) {
      try {
        await _firebaseService.deleteEntry(entryId);
        // Data will automatically update via stream
      } catch (e) {
        _showErrorDialog('Failed to delete entry: $e');
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            child: const Text('Okay'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Data Manager'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search entries...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${_userEmail ?? 'Guest'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _userEmail ?? 'No email available',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                // Navigate to settings screen
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await LocalStorageService.clearUserData();
                // Optionally navigate to a login screen or restart the app
                Navigator.of(context).pushReplacementNamed('/login'); // Assuming you have a login route
              },
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredEntries.isEmpty && _searchController.text.isEmpty
          ? const Center(child: Text('No data entries yet. Add one!'))
          : _filteredEntries.isEmpty && _searchController.text.isNotEmpty
          ? const Center(child: Text('No matching entries found.'))
          : ListView.builder(
        itemCount: _filteredEntries.length,
        itemBuilder: (context, index) {
          final entry = _filteredEntries[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            elevation: 4,
            child: ListTile(
              title: Text(entry.title),
              subtitle: Text(entry.description, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _editEntry(entry),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteEntry(entry.id!),
                  ),
                ],
              ),
              onTap: () {
                _showEntryDetails(entry);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEntry,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showEntryDetails(DataEntry entry) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(entry.title),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text('Description: ${entry.description}'),
              const SizedBox(height: 8),
              Text('Created At: ${entry.timestamp.toLocal().toString().split('.')[0]}'),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Close'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          )
        ],
      ),
    );
  }
}