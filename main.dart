import 'package:flutter/material.dart';
import 'indian_cuisines.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? selectedCuisine;
  String? selectedFood;
  List<String> foodList = [];
  String foodQuery = '';
  List<String> filteredFoods = [];
  bool isLoadingFoods = false;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
  }

  void updateFoodList() {
    if (selectedCuisine != null) {
      foodList = cuisineFoods[selectedCuisine!] ?? [];
    } else {
      foodList = [];
    }
    selectedFood = null;
  }

  Future<void> updateFilteredFoodList(String query) async {
    setState(() {
      foodQuery = query;
      isLoadingFoods = true;
      errorMsg = null;
    });
    if (selectedCuisine != null && query.isNotEmpty) {
      try {
        filteredFoods = await fetchFoodsForCuisine(selectedCuisine!, query);
      } catch (e) {
        filteredFoods = [];
        errorMsg = 'Failed to load foods. Please check your API settings.';
      }
    } else {
      filteredFoods = [];
    }
    setState(() {
      isLoadingFoods = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text('Indian Recipe Finder'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Cuisine:', style: TextStyle(fontSize: 18)),
            DropdownButton<String>(
              value: selectedCuisine,
              hint: const Text('Choose a cuisine'),
              isExpanded: true,
              items: indianCuisines.map((cuisine) {
                return DropdownMenuItem<String>(
                  value: cuisine,
                  child: Text(cuisine),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCuisine = value;
                  foodQuery = '';
                  filteredFoods = [];
                });
                updateFoodList();
              },
            ),
            const SizedBox(height: 20),
            const Text('Select Food Name:', style: TextStyle(fontSize: 18)),
            DropdownButton<String>(
              value: selectedFood,
              hint: const Text('Choose a food'),
              isExpanded: true,
              items: foodList.map((food) {
                return DropdownMenuItem<String>(
                  value: food,
                  child: Text(food),
                );
              }).toList(),
              onChanged: selectedCuisine == null
                  ? null
                  : (value) {
                      setState(() {
                        selectedFood = value;
                      });
                    },
            ),
            const SizedBox(height: 20),
            if (isLoadingFoods)
              const Center(child: CircularProgressIndicator()),
            if (foodQuery.isNotEmpty && filteredFoods.isNotEmpty && !isLoadingFoods)
              Expanded(
                child: ListView.builder(
                  itemCount: filteredFoods.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(filteredFoods[index]),
                    );
                  },
                ),
              ),
            if (foodQuery.isNotEmpty && filteredFoods.isEmpty && !isLoadingFoods)
              const Text('No foods found.', style: TextStyle(color: Colors.red)),
            if (errorMsg != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Text(
                  errorMsg!,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: selectedFood == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RecipePage(foodName: selectedFood!),
                        ),
                      );
                    },
              child: const Text('Get Recipe'),
            ),
          ],
        ),
      ),
    );
  }
}

class RecipePage extends StatefulWidget {
  final String foodName;
  const RecipePage({super.key, required this.foodName});

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  String? recipe;
  String? errorMsg;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRecipe(widget.foodName).then((result) {
      setState(() {
        recipe = result;
        isLoading = false;
      });
    }).catchError((e) {
      setState(() {
        errorMsg = e.toString();
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.foodName)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMsg != null
                ? Text(errorMsg!, style: const TextStyle(color: Colors.red))
                : recipe != null
                    ? SingleChildScrollView(child: SelectableText(recipe!))
                    : const Text('No recipe found.'),
      ),
    );
  }
}
