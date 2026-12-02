import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FirestoreSearchPage extends StatefulWidget {
  const FirestoreSearchPage({super.key});

  @override
  State<FirestoreSearchPage> createState() => _FirestoreSearchPageState();
}

class _FirestoreSearchPageState extends State<FirestoreSearchPage> {
  List<Map<String, dynamic>> _allItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  // 1. Fetch data once from Firestore
  Future<void> _fetchItems() async {
    final snapshot = await FirebaseFirestore.instance.collection('recipes').get();
    final items = snapshot.docs.map((doc) => doc.data()).toList();

    setState(() {
      _allItems = items;
      _filteredItems = items;
      _isLoading = false;
    });
  }

  // 2. Filter locally in Dart (case-insensitive)
  void _runFilter(String enteredKeyword) {
    List<Map<String, dynamic>> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allItems;
    } else {
      results = _allItems
          .where((item) => item['title']
              .toString()
              .toLowerCase()
              .contains(enteredKeyword.toLowerCase()))
          .toList();
    }

    setState(() {
      _filteredItems = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firestore Search')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              onChanged: (value) => _runFilter(value),
              decoration: const InputDecoration(
                labelText: 'Search',
                suffixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(_filteredItems[index]['title'] ?? ''),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
