import 'package:flutter/material.dart';
import 'package:groupmeepeatright/models/recipe_model.dart';
import 'recipe_page.dart';
import '../presenters/recipe_presenter.dart';
import 'search_test.dart';

//Branching successful?

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {

//tag stuff
// 1. Source list of available tags
  final List<String> _allTags = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Dessert',
    'Snack',
    'Vegan',
    'Gluten-Free',
    'Pasta',
    'Baked',
    'Italian',
    'Persian',
    'Chinese',
  ];

  // 2. State lists for filtering and selection
  List<String> _filteredTags = [];
  final List<String> _selectedTags = [];

  // 3. Controllers to manage text and focus state
  final TextEditingController _tagSearchController =TextEditingController();
  final FocusNode _tagSearchFocusNode = FocusNode();
  bool _isTagSearchFocused = false;

  // Filter the source list based on search query
  void _filterTags(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredTags = List.from(_allTags);
      } else {
        _filteredTags = _allTags
            .where((tag) => tag.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  // Add tag to the selected list (preventing duplicates)
  void _selectTag(String tag) {
    setState(() {
      if (!_selectedTags.contains(tag)) {
        _selectedTags.add(tag);
      }
      // Optional: Clear search and close dropdown after selection
      _tagSearchController.clear();
      _filteredTags = List.from(_allTags);
      _tagSearchFocusNode.unfocus();
    });
  }

  // Remove tag from the selected list
  void _removeTag(String tag) {
    setState(() {
      _selectedTags.remove(tag);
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
    _filteredTags = List.from(_allTags);

    // Listen for focus changes to show/hide the search list
    _tagSearchFocusNode.addListener(() {
      setState(() {
        _isTagSearchFocused = _tagSearchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _tagSearchController.dispose();
    _tagSearchFocusNode.dispose();
    super.dispose();
  }


  // 3. Filter logic triggered on text change
  void _runFilter(String enteredKeyword) {
    List<RecipeModel> results = [];
    List<RecipeModel> taggedResults = [];
    if (enteredKeyword.isEmpty) {
      results = recipes;
    } 
    if (_selectedSearch == 'Creator') {
      results = recipes
          .where((recipe) =>
              recipe.creatorEmail.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    } else {
      results = recipes
          .where((recipe) =>
              recipe.title.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }

    if (_selectedTags.isEmpty) {
      taggedResults = results;
    } else {
      taggedResults = results
          .where((recipe) => _selectedTags.every((tag) => recipe.tags.contains(tag)))
          .toList();
    }

    setState(() {
      if (_selectedSort == 'Servings') {
        _filteredRecipes = taggedResults;

        _filteredRecipes.sort((a, b) => b.servings.compareTo(a.servings));
      } else {
        _filteredRecipes = taggedResults;

        _filteredRecipes.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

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
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tapping outside the search bar unfocuses it and hides the list
      onTap: () => FocusScope.of(context).unfocus(),
    
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Search & Filter'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 40.0, // Desired height
                width: 250.0, // Desired width
                child: TextField(
                  onChanged: (value) => _runFilter(value),
                  decoration: InputDecoration(
                    labelText: 'Search...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true, // Reduces default vertical height
                    contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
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
                        isDense: true, // Reduces default vertical height
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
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
                  const SizedBox(width: 5.0), // box for spacing

                  // Second Dropdown
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedSort,
                      decoration: InputDecoration(
                        labelText: 'Sort By',
                        isDense: true, // Reduces default vertical height
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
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

              SizedBox(
                height: 40.0, // Desired height
                width: 250.0, // Desired width
                child: TextField(
                  controller: _tagSearchController,
                  focusNode: _tagSearchFocusNode,
                  onChanged: _filterTags,
                  decoration: InputDecoration(
                    labelText: 'Add Tags to Filter...',
                    // prefixIcon: const Icon(Icons.search, size: 20),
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
                    isDense: true, // Reduces default vertical height
                    contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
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
                    child: _filteredTags.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: Text('No matching tags')),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: _filteredTags.length,
                            itemBuilder: (context, index) {
                              final tag = _filteredTags[index];
                              final isAlreadySelected =
                                  _selectedTags.contains(tag);

                              return ListTile(
                                title: Text(tag),
                                trailing: Icon(
                                  isAlreadySelected
                                      ? Icons.check_circle
                                      : Icons.add_circle_outline,
                                  color: isAlreadySelected ? Colors.green : null,
                                ),
                                onTap: () => _selectTag(tag),
                              );
                            },
                          ),
                  ),

                const SizedBox(height: 10),
                const Text(
                  'Selected Tags:',
                    style: TextStyle(fontSize: 15),
                ),
                if (_selectedTags.isNotEmpty) ...[
                  Wrap(
                    spacing: 8.0,
                    children: _selectedTags.map((item) {
                      return Chip(
                        label: Text(item),
                        onDeleted: () => _removeTag(item),
                      );
                    }).toList(),
                  ),
                ],
                const Divider(
                  color: Colors.black,
                  thickness: 1,
                  height: 24, // Total vertical space the divider occupies
                ),
                // // Second List: Displays chosen tags
                // Expanded(
                //   child: _selectedTags.isEmpty
                //       ? const Center(
                //           child: Text(
                //             'No tags selected yet.',
                //             style: TextStyle(color: Colors.grey),
                //           ),
                //         )
                //       : ListView.builder(
                //           itemCount: _selectedTags.length,
                //           itemBuilder: (context, index) {
                //             final tag = _selectedTags[index];
                //             return Card(
                //               child: ListTile(
                //                 title: Text(tag),
                //                 trailing: IconButton(
                //                   icon: const Icon(Icons.delete, color: Colors.red),
                //                   onPressed: () => _removeTag(tag),
                //                 ),
                //               ),
                //             );
                //           },
                //         ),
                // ),
              
              const SizedBox(height: 10.0),
              
              // // Button to navigate to the Recipe Page
              // ElevatedButton(
              //   onPressed: () {
              //     // Navigate to the second page
              //     Navigator.push(
              //       context,
              //       MaterialPageRoute(builder: (context) => IngredientSearchScreen()),
              //     );
              //   },
              //   child: const Text('Go to Search Page'),
              // ),
              
              
              // // Button to navigate to the CreateRecipe Page
              // ElevatedButton(
              //   onPressed: () {
              //     // Navigate to the second page
              //     Navigator.push(
              //       context,
              //       MaterialPageRoute(builder: (context) => CreateRecipeScreen()),
              //     );
              //   },
              //   child: const Text('Go to Create Recipe Page'),
              // ),
              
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
      ),
    );
  }
}