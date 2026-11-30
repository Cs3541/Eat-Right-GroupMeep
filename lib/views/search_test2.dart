import 'package:flutter/material.dart';

class SearchAndSelectScreen extends StatefulWidget {
  const SearchAndSelectScreen({super.key});

  @override
  State<SearchAndSelectScreen> createState() => _SearchAndSelectScreenState();
}

class _SearchAndSelectScreenState extends State<SearchAndSelectScreen> {
  // 1. Source list of available items
  final List<String> _allItems = [
    'Apple',
    'Banana',
    'Cherry',
    'Date',
    'Elderberry',
    'Fig',
    'Grape',
    'Honeydew',
    'Kiwi',
    'Lemon',
  ];

  // 2. State lists for filtering and selection
  List<String> _filteredItems = [];
  final List<String> _selectedItems = [];

  // 3. Controllers to manage text and focus state
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchFocused = false;

  @override
  void initState() {
    super.initState();
    _filteredItems = List.from(_allItems);

    // Listen for focus changes to show/hide the search list
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchFocused = _searchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // Filter the source list based on search query
  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = List.from(_allItems);
      } else {
        _filteredItems = _allItems
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  // Add item to the selected list (preventing duplicates)
  void _selectItem(String item) {
    setState(() {
      if (!_selectedItems.contains(item)) {
        _selectedItems.add(item);
      }
      // Optional: Clear search and close dropdown after selection
      _searchController.clear();
      _filteredItems = List.from(_allItems);
      _searchFocusNode.unfocus();
    });
  }

  // Remove item from the selected list
  void _removeItem(String item) {
    setState(() {
      _selectedItems.remove(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tapping outside the search bar unfocuses it and hides the list
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Select Items')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _filterItems,
                decoration: InputDecoration(
                  hintText: 'Tap to search items...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isSearchFocused
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            _filterItems('');
                            _searchFocusNode.unfocus();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              // First List: Appears ONLY when the search bar is focused
              if (_isSearchFocused)
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: _filteredItems.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: Text('No matching items')),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            final isAlreadySelected =
                                _selectedItems.contains(item);

                            return ListTile(
                              title: Text(item),
                              trailing: Icon(
                                isAlreadySelected
                                    ? Icons.check_circle
                                    : Icons.add_circle_outline,
                                color: isAlreadySelected ? Colors.green : null,
                              ),
                              onTap: () => _selectItem(item),
                            );
                          },
                        ),
                ),

              const SizedBox(height: 24),
              const Text(
                'Selected Items:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Second List: Displays chosen items
              Expanded(
                child: _selectedItems.isEmpty
                    ? const Center(
                        child: Text(
                          'No items selected yet.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _selectedItems.length,
                        itemBuilder: (context, index) {
                          final item = _selectedItems[index];
                          return Card(
                            child: ListTile(
                              title: Text(item),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeItem(item),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
