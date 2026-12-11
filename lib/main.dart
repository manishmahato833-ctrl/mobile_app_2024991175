import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/meal.dart';
import 'services/meal_api.dart';

const brand = Color(0xFFD6A84F);
const background = Color(0xFF0B0B0D);
const surface = Color(0xFF19191D);
const ink = Color(0xFFF5F1E8);
const muted = Color(0xFFA6A19A);
const outline = Color(0xFF303036);

void main() => runApp(const RecipeApp());

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NoirBite',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(seedColor: brand, brightness: Brightness.dark, surface: surface),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(backgroundColor: background, foregroundColor: ink),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: Color(0xFF393020),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(color: ink)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: const TextStyle(color: muted),
        prefixIconColor: muted,
        suffixIconColor: brand,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: brand),
      snackBarTheme: const SnackBarThemeData(backgroundColor: surface, contentTextStyle: TextStyle(color: ink)),
    ),
    home: const AppShell(),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final api = MealApi();
  int tab = 0;
  List<Meal> favorites = [];
  bool ready = false;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('favorite_ids') ?? [];
    final result = <Meal>[];
    for (final id in ids) {
      try {
        final meal = await api.details(id);
        if (meal != null) result.add(meal);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() { favorites = result; ready = true; });
  }

  Future<void> toggleFavorite(Meal meal) async {
    setState(() {
      if (favorites.any((m) => m.id == meal.id)) {
        favorites.removeWhere((m) => m.id == meal.id);
      } else {
        favorites.add(meal);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_ids', favorites.map((m) => m.id).toList());
  }

  bool hasFavorite(Meal meal) => favorites.any((m) => m.id == meal.id);

  void openMeal(Meal meal) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(
      id: meal.id, api: api, favorite: hasFavorite(meal), onFavorite: () => toggleFavorite(meal),
    )));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(api: api, onMeal: openMeal),
      SearchPage(api: api, onMeal: openMeal),
      FavoritesPage(meals: favorites, ready: ready, onMeal: openMeal, onRemove: toggleFavorite),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final MealApi api;
  final ValueChanged<Meal> onMeal;
  const HomePage({super.key, required this.api, required this.onMeal});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Map<String, dynamic>>> future;
  @override
  void initState() { super.initState(); future = widget.api.categories(); }

  Future<void> surprise() async {
    try {
      final meal = await widget.api.random();
      if (meal != null && mounted) widget.onMeal(meal);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: RefreshIndicator(
      onRefresh: () async => setState(() => future = widget.api.categories()),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('GOOD FOOD, GOOD MOOD', style: TextStyle(color: brand, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 7),
          const Text('What are we cooking today?', style: TextStyle(fontSize: 30, height: 1.12, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 20),
          InkWell(
            onTap: surprise,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF8E6420), Color(0xFFD6A84F)])),
              child: const Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('NEED AN IDEA?', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Surprise me with a recipe!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 21)),
                  SizedBox(height: 10),
                  Text('TAP TO DISCOVER  →', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                ])),
                Icon(Icons.casino_outlined, color: Colors.white, size: 48),
              ]),
            ),
          ),
          const SizedBox(height: 27),
          const Text('Explore categories', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 5),
          const Text('Find something delicious to make', style: TextStyle(color: muted)),
          const SizedBox(height: 15),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(35), child: CircularProgressIndicator()));
              if (snapshot.hasError) return Center(child: Column(children: [
                const Text('Could not load categories.'),
                TextButton(onPressed: () => setState(() => future = widget.api.categories()), child: const Text('Try again')),
              ]));
              final data = snapshot.data ?? [];
              return GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: data.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.12, crossAxisSpacing: 12, mainAxisSpacing: 12),
                itemBuilder: (context, i) {
                  final item = data[i];
                  final name = item['strCategory'].toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryPage(category: name, api: widget.api, onMeal: widget.onMeal))),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: outline)),
                      child: Column(children: [
                        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(item['strCategoryThumb'].toString(), width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.restaurant, size: 40, color: brand)))),
                        const SizedBox(height: 7),
                        Text(name, style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
                      ]),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    ),
  );
}

class CategoryPage extends StatefulWidget {
  final String category;
  final MealApi api;
  final ValueChanged<Meal> onMeal;
  const CategoryPage({super.key, required this.category, required this.api, required this.onMeal});
  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late Future<List<Meal>> future;
  @override
  void initState() { super.initState(); future = widget.api.byCategory(widget.category); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.category)),
    body: FutureBuilder<List<Meal>>(future: future, builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
      if (snapshot.hasError) return Center(child: TextButton(onPressed: () => setState(() => future = widget.api.byCategory(widget.category)), child: const Text('Could not load. Try again')));
      return MealGrid(meals: snapshot.data ?? [], onMeal: widget.onMeal);
    }),
  );
}

class SearchPage extends StatefulWidget {
  final MealApi api;
  final ValueChanged<Meal> onMeal;
  const SearchPage({super.key, required this.api, required this.onMeal});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final controller = TextEditingController();
  List<Meal> results = [];
  bool loading = false;
  String? error;

  Future<void> search() async {
    if (controller.text.trim().isEmpty) return;
    setState(() { loading = true; error = null; });
    try {
      final found = await widget.api.search(controller.text.trim());
      if (mounted) setState(() => results = found);
    } catch (_) {
      if (mounted) setState(() => error = 'Search failed. Check your connection.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() { controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => SafeArea(child: Column(children: [
    const Padding(padding: EdgeInsets.fromLTRB(20, 22, 20, 12), child: Align(alignment: Alignment.centerLeft, child: Text('Find your next meal', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: ink)))),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: TextField(
      controller: controller, textInputAction: TextInputAction.search, onSubmitted: (_) => search(),
      decoration: InputDecoration(hintText: 'Search recipes...', prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: search)),
    )),
    const SizedBox(height: 10),
    Expanded(child: loading ? const Center(child: CircularProgressIndicator()) : error != null ? Center(child: Text(error!)) : results.isEmpty ? const Center(child: Text('Search for a dish, like pasta or chicken.')) : MealGrid(meals: results, onMeal: widget.onMeal)),
  ]));
}

class FavoritesPage extends StatelessWidget {
  final List<Meal> meals;
  final bool ready;
  final ValueChanged<Meal> onMeal;
  final ValueChanged<Meal> onRemove;
  const FavoritesPage({super.key, required this.meals, required this.ready, required this.onMeal, required this.onRemove});
  @override
  Widget build(BuildContext context) {
    if (!ready) return const Center(child: CircularProgressIndicator());
    return SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(padding: EdgeInsets.fromLTRB(20, 22, 20, 12), child: Text('Your favorites', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: ink))),
      if (meals.isEmpty) const Expanded(child: Center(child: Text('No favorites yet. Save recipes to see them here.')))
      else Expanded(child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: meals.length,
        itemBuilder: (context, i) => ListTile(
          leading: ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.network(meals[i].imageUrl, width: 60, height: 60, fit: BoxFit.cover)),
          title: Text(meals[i].name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(meals[i].area, style: const TextStyle(color: muted)),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => onRemove(meals[i])),
          onTap: () => onMeal(meals[i]),
        ),
      )),
    ]));
  }
}

class MealGrid extends StatelessWidget {
  final List<Meal> meals;
  final ValueChanged<Meal> onMeal;
  const MealGrid({super.key, required this.meals, required this.onMeal});
  @override
  Widget build(BuildContext context) {
    if (meals.isEmpty) return const Center(child: Text('No recipes found.'));
    return GridView.builder(
      padding: const EdgeInsets.all(16), itemCount: meals.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .78, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemBuilder: (context, i) => InkWell(
        onTap: () => onMeal(meals[i]), borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: outline)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), child: Image.network(meals[i].imageUrl, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.restaurant, color: brand)))),
            Padding(padding: const EdgeInsets.all(10), child: Text(meals[i].name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: ink))),
          ]),
        ),
      ),
    );
  }
}

class DetailPage extends StatefulWidget {
  final String id;
  final MealApi api;
  final bool favorite;
  final VoidCallback onFavorite;
  const DetailPage({super.key, required this.id, required this.api, required this.favorite, required this.onFavorite});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Meal?> future;
  @override
  void initState() { super.initState(); future = widget.api.details(widget.id); }
  @override
  Widget build(BuildContext context) => FutureBuilder<Meal?>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      if (snapshot.hasError || snapshot.data == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Recipe could not be loaded.')));
      final meal = snapshot.data!;
      return Scaffold(
        body: CustomScrollView(slivers: [
          SliverAppBar(expandedHeight: 270, pinned: true, actions: [IconButton(onPressed: widget.onFavorite, icon: Icon(widget.favorite ? Icons.favorite : Icons.favorite_border, color: brand))], flexibleSpace: FlexibleSpaceBar(background: Image.network(meal.imageUrl, fit: BoxFit.cover))),
          SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 35), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(meal.name, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 8),
            Text([meal.category, meal.area].where((s) => s.isNotEmpty).join(' • '), style: const TextStyle(color: brand, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            const Text('Ingredients', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 9),
            ...meal.ingredients.map((s) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [const Icon(Icons.check_circle, color: brand, size: 18), const SizedBox(width: 9), Expanded(child: Text(s))]))),
            const SizedBox(height: 24),
            const Text('Instructions', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 9),
            Text(meal.instructions, style: const TextStyle(fontSize: 15, height: 1.6)),
            const SizedBox(height: 25),
            const Text('Manish Mahato · 2024991175', style: TextStyle(color: muted, fontSize: 12)),
          ]))),
        ]),
      );
    },
  );
}
