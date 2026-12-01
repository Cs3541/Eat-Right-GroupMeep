import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(home: SearchWithChipsScreen()));

// 1. Model to hold both the item name and its editable amount
class SelectedItem {
  final String name;
  int amount;

  SelectedItem({required this.name, this.amount = 1});
}

class SearchWithChipsScreen extends StatefulWidget {
  const SearchWithChipsScreen({super.key});

  @override
  State<SearchWithChipsScreen> createState() => _SearchWithChipsScreenState();
}

class _SearchWithChipsScreenState extends State<SearchWithChipsScreen> {
  // Available options to search through
  final List<String> _allOptions = [
    'Apples',
    'Bananas',
    'Carrots',
    'Dates',
    'Eggplants',
    'Figs',
    'Grapes',
  ];

  // List of items the user has selected
  final List<SelectedItem> _selectedItems = [];

  // Controller to open/close the dropdown view
  final SearchController _searchController = SearchController();

  void _addItem(String itemName) {
    setState(() {
      // Check if it's already in the list; if so, just increment the amount
      final existingIndex =
          _selectedItems.indexWhere((item) => item.name == itemName);
      if (existingIndex != -1) {
        _selectedItems[existingIndex].amount++;
      } else {
        _selectedItems.add(SelectedItem(name: itemName, amount: 1));
      }
    });
    // Close the dropdown and clear the search text
    _searchController.closeView('');
  }

  void _removeItem(SelectedItem item) {
    setState(() {
      _selectedItems.remove(item);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Items & Amounts')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 2. Search Bar that ONLY opens when clicked
            SearchAnchor(
              searchController: _searchController,
              builder: (BuildContext context, SearchController controller) {
                return SearchBar(
                  controller: controller,
                  hintText: 'Tap to search items...',
                  padding: const WidgetStatePropertyAll<EdgeInsets>(
                    EdgeInsets.symmetric(horizontal: 16.0),
                  ),
                  onTap: () {
                    controller.openView(); // Opens dropdown on click
                  },
                  onChanged: (_) {
                    controller.openView();
                  },
                  leading: const Icon(Icons.search),
                );
              },
              suggestionsBuilder:
                  (BuildContext context, SearchController controller) {
                final query = controller.text.toLowerCase();
                final filteredOptions = _allOptions.where((option) {
                  return option.toLowerCase().contains(query);
                }).toList();

                return filteredOptions.map((option) {
                  return ListTile(
                    title: Text(option),
                    onTap: () => _addItem(option),
                  );
                }).toList();
              },
            ),

            const SizedBox(height: 24),
            const Text(
              'Selected Items:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // 3. Display selections as editable Chips
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: _selectedItems.map((item) {
                    return _EditableAmountChip(
                      // ValueKey ensures Flutter keeps track of the right text field when items are deleted
                      key: ValueKey(item.name),
                      item: item,
                      onDelete: () => _removeItem(item),
                      onAmountChanged: (newAmount) {
                        setState(() {
                          item.amount = newAmount;
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 4. Custom Chip Widget with an inline TextField for typing the amount
class _EditableAmountChip extends StatefulWidget {
  final SelectedItem item;
  final VoidCallback onDelete;
  final ValueChanged<int> onAmountChanged;

  const _EditableAmountChip({
    super.key,
    required this.item,
    required this.onDelete,
    required this.onAmountChanged,
  });

  @override
  State<_EditableAmountChip> createState() => _EditableAmountChipState();
}

class _EditableAmountChipState extends State<_EditableAmountChip> {
  late TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController =
        TextEditingController(text: widget.item.amount.toString());
  }

  @override
  void didUpdateWidget(covariant _EditableAmountChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Updates the text box if the user clicks the same item in the search dropdown again
    if (widget.item.amount.toString() != _amountController.text) {
      _amountController.text = widget.item.amount.toString();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.item.name,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 8),
          // Small inline input box for the amount
          Container(
            width: 45,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
              // Only allow digits
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.only(bottom: 12),
                isDense: true,
              ),
              onChanged: (value) {
                final parsed = int.tryParse(value) ?? 0;
                widget.onAmountChanged(parsed);
              },
            ),
          ),
        ],
      ),
      onDeleted: widget.onDelete,
      deleteIconColor: Colors.red.shade400,
    );
  }
}
