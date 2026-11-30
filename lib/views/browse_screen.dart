import 'package:flutter/material.dart';
import 'package:groupmeepeatright/models/recipe_model.dart';
import 'recipe_page.dart';
import 'create_recipe_screen.dart';
import '../presenters/recipe_presenter.dart';
import 'search_test2.dart';

//Branching successful?

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {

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

  // 3. Controllers to manage text and focus state
  final TextEditingController _tagSearchController = TextEditingController();
  final FocusNode _tagSearchFocusNode = FocusNode();
  bool _isTagSearchFocused = false;

  @override
  void dispose() {
    _tagSearchController.dispose();
    _tagSearchFocusNode.dispose();
    super.dispose();
  }

  void _filterTags(String query) {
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
  void _selectTag(String item) {
    setState(() {
      if (!_selectedItems.contains(item)) {
        _selectedItems.add(item);
      }
      // Optional: Clear search and close dropdown after selection
      _tagSearchController.clear();
      _filteredItems = List.from(_allItems);
      _tagSearchFocusNode.unfocus();
    });
  }

  // Remove item from the selected list
  void _removeTag(String item) {
    setState(() {
      _selectedItems.remove(item);
    });
  }


  final RecipePresenter presenter = RecipePresenter();
  bool _isLoading = true;

  
  List<RecipeModel> get recipes => presenter.recipes;
  
  List<RecipeModel> _filteredRecipes = [];

  @override
  void initState() {
    super.initState();
    _loadRecipes();
    _filteredRecipes = recipes;
    _filteredItems = List.from(_allItems);

    // Listen for focus changes to show/hide the search list
    _tagSearchFocusNode.addListener(() {
      setState(() {
        _isTagSearchFocused = _tagSearchFocusNode.hasFocus;
      });
    });
  }


  // 3. Filter logic triggered on text change
  void _runFilter(String enteredKeyword) {
    List<RecipeModel> results = [];
    if (enteredKeyword.isEmpty) {
      results = recipes;
    } 
    if (_selectedSearch == 'Creator') {
      results = recipes
          .where((recipe) =>
              recipe.createdBy.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    } else {
      results = recipes
          .where((recipe) =>
              recipe.title.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }

    setState(() {
      if (_selectedSort == 'Servings') {
        _filteredRecipes = results;

        _filteredRecipes.sort((a, b) => a.servings.compareTo(b.servings));
      } else {
        _filteredRecipes = results;
      }
    });
  }

  
  Future<void> _loadRecipes() async {
    await presenter.loadRecipes();
    setState(() => _isLoading = false);
  }
  
  // final TextEditingController _searchController = TextEditingController();
  
  // State for SearchBy dropdown
  String? _selectedSearch;
  final List<String> _searchOptions = ['Title', 'Creator'];

  // State for SortBy dropdown
  String? _selectedSort;
  final List<String> _sortOptions = ['Alphabetical(title)', 'Servings', 'Date Posted'];

  // State for FilterMealType dropdown
  String? _filterMealType;
  final List<String> _filterMealTypeOptions = ['Breakfast', 'Lunch', 'Dinner'];

  // State for FilterIngredients dropdown
  String? _filterIngredients;
  final List<String> _filterIngredientsOptions = ['Ingredient1', 'Ingredient2', 'Ingredient3'];

  // State for FilterEthnicity dropdown
  String? _filterEthnicity;
  final List<String> _filterEthnicityOptions = ['Italian', 'Mexican', 'Indian'];

  // State for FilterOther dropdown
  String? _filterOther;
  final List<String> _filterOtherOptions = ['Baked Goods', 'Pasta', 'Salads'];

  // @override
  // void dispose() {
  //   _searchController.dispose();
  //   super.dispose();
  // }

  @override
  Widget tagsBody() {
    return GestureDetector(
      // Tapping outside the search bar unfocuses it and hides the list
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              TextField(
                controller: _tagSearchController,
                focusNode: _tagSearchFocusNode,
                onChanged: _filterTags,
                decoration: InputDecoration(
                  hintText: 'Tap to search items...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isTagSearchFocused
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _tagSearchController.clear();
                            _filterTags('');
                            _tagSearchFocusNode.unfocus();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              // First List: Appears ONLY when the search bar is focused
              if (_isTagSearchFocused)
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
                              onTap: () => _selectTag(item),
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
                                onPressed: () => _removeTag(item),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      }
  

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Search Bar at the top
            TextField(
              onChanged: (value) => _runFilter(value),
              decoration: InputDecoration(
                labelText: 'Search',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
              ),
            ),
            const SizedBox(height: 10.0),

            // Text(
            //   NutritionData.fromString('assets/files/nutrition.csv').getNames().isEmpty
            //       ? 'No items available.'
            //       : NutritionData.fromString('assets/files/nutrition.csv').getNames().join(', ')
            // ),

            // 2. Two Dropdown Menus Next to Each Other
            Row(
              children: [
                // First Dropdown
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedSearch,
                    decoration: InputDecoration(
                      labelText: 'Search By',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
                    ),
                    items: _searchOptions.map((String search) {
                      return DropdownMenuItem<String>(
                        value: search,
                        child: Text(search),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedSearch = newValue;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12.0), // box for spacing

                // Second Dropdown
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedSort,
                    decoration: InputDecoration(
                      labelText: 'Sort By',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
                    ),
                    items: _sortOptions.map((String sort) {
                      return DropdownMenuItem<String>(
                        value: sort,
                        child: Text(sort, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedSort = newValue;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10.0),

            const Text(
              "Filter:"
            ),
            // 3. Filter section
            tagsBody(),
            const SizedBox(height: 10.0),
            
            // Button to navigate to the Recipe Page
            ElevatedButton(
              onPressed: () {
                // Navigate to the second page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SearchAndSelectScreen()),
                );
              },
              child: const Text('Go to Search Page'),
            ),
            
            
            // Button to navigate to the CreateRecipe Page
            ElevatedButton(
              onPressed: () {
                // Navigate to the second page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CreateRecipeScreen()),
                );
              },
              child: const Text('Go to Create Recipe Page'),
            ),
            
            // Display area showing current selections
            Container(
              height: 100, // Required so Flutter knows when to scroll
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),

              child: _filteredRecipes.isNotEmpty? ListView.builder(
                padding: const EdgeInsets.all(10.0),
                itemCount: _filteredRecipes.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to the recipe page
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RecipePage(recipe: _filteredRecipes[index])
                          ),
                        );
                      },
                      child: Text(_filteredRecipes[index].title),
                    ),
                  );
                },
              ): const Text('No results found'),
            ), // End of Container for displaying filtered recipes
          ],
        ),
      ),
    );
  }
}