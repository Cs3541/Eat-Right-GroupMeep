import 'package:flutter/material.dart';

class TagSearch extends StatefulWidget {
  const TagSearch({super.key});

  @override
  State<TagSearch> createState() => _TagSearchState();
}

class _TagSearchState extends State<TagSearch> {
  final TextEditingController _tagSearchController = TextEditingController();

  // 1. Your original master list
  final List<String> _allItems = [
    'Apple',
    'Banana',
    'Blueberry',
    'Cherry',
    'Dragonfruit',
    'Grape',
    'Kiwi',
    'Mango',
    'Orange',
    'Peach',
    'Pineapple',
    'Strawberry',
  ];

  // 2. The list updated by the search bar
  List<String> _filteredItems = [];

  // 3. The target list holding your selected items
  final List<String> _selectedItems = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = List.from(_allItems);
  }

  @override
  void dispose() {
    _tagSearchController.dispose();
    super.dispose();
  }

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

  void _toggleSelection(String item) {
    setState(() {
      if (_selectedItems.contains(item)) {
        _selectedItems.remove(item);
      } else {
        _selectedItems.add(item);
      }
    });
  }

  @override
  Widget tagsBody() {
    return Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _tagSearchController,
              onChanged: _filterItems,
              decoration: InputDecoration(
                hintText: 'Search items...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _tagSearchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _tagSearchController.clear();
                          _filterItems('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Display the second list (Selected Items) as chips
          if (_selectedItems.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 5.0),
              child: Wrap(
                spacing: 8.0,
                children: _selectedItems.map((item) {
                  return Chip(
                    label: Text(item),
                    onDeleted: () => _toggleSelection(item),
                  );
                }).toList(),
              ),
            ),

          const Divider(),

          // Filtered Search Results
          SizedBox(
            height: 200, // Set a fixed height for the list
            child: _filteredItems.isEmpty
                ? const Center(child: Text('No matching items found.'))
                : ListView.builder(
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      final isSelected = _selectedItems.contains(item);

                      return CheckboxListTile(
                        title: Text(item),
                        value: isSelected,
                        onChanged: (_) => _toggleSelection(item),
                      );
                    },
                  ),
          ),
        ],
    );
  }
}