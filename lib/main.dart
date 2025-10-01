import 'package:flutter/material.dart';
import 'booking_page.dart';
import 'saved_page.dart';
import 'trips_page.dart';
import 'profile_page.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'forgot_password_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LoginPage(),
    );
  }
}

const List<String> _categories = <String>[
  'All',
  'Beaches',
  'Mountains',
  'Cities',
  'Deserts',
  'Islands'
];

class TravelHomePage extends StatefulWidget {
  const TravelHomePage({super.key});

  @override
  State<TravelHomePage> createState() => _TravelHomePageState();
}

class _TravelHomePageState extends State<TravelHomePage> {
  int _currentIndex = 0;
  String _query = '';
  int _selectedCategoryIndex = 0;
  final Set<String> _savedDestinationIds = <String>{};
  final List<BookingDetails> _bookings = <BookingDetails>[];

  List<Destination> get _filteredDestinations {
    final String selectedCategory = _categories[_selectedCategoryIndex];
    final String q = _query.trim().toLowerCase();
    return destinations.where((d) {
      final bool categoryMatches =
          selectedCategory == 'All' || d.category == selectedCategory;
      if (q.isEmpty) return categoryMatches;
      final bool textMatches = d.name.toLowerCase().contains(q) ||
          d.location.toLowerCase().contains(q);
      return categoryMatches && textMatches;
    }).toList();
  }

  void _toggleSaved(String destinationName) {
    setState(() {
      if (_savedDestinationIds.contains(destinationName)) {
        _savedDestinationIds.remove(destinationName);
      } else {
        _savedDestinationIds.add(destinationName);
      }
    });
  }

  Widget _getCurrentPage() {
    switch (_currentIndex) {
      case 0:
        return _buildExplorePage();
      case 1:
        return SavedPage(
          savedDestinations: destinations
              .where((d) => _savedDestinationIds.contains(d.name))
              .toList(),
          onToggleSaved: _toggleSaved,
        );
      case 2:
        return TripsPage(bookings: _bookings);
      case 3:
        return const ProfilePage();
      default:
        return _buildExplorePage();
    }
  }

  Widget _buildExplorePage() {
    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          floating: true,
          title: _SearchField(
            initial: _query,
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SectionHeader(title: 'Categories'),
                const SizedBox(height: 8),
                _CategoryChips(
                  categories: _categories,
                  selectedIndex: _selectedCategoryIndex,
                  onSelected: (index) =>
                      setState(() => _selectedCategoryIndex = index),
                ),
                const SizedBox(height: 24),
                const _SectionHeader(title: 'Popular Destinations'),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 360,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _filteredDestinations.length,
              separatorBuilder: (context, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final destination = _filteredDestinations[index];
                return _DestinationCard(
                  destination: destination,
                  onToggleSaved: () => _toggleSaved(destination.name),
                  onBook: (booking) => setState(() => _bookings.add(booking)),
                );
              },
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 24),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 12),
                const _SectionHeader(title: 'Recommended for You'),
                const SizedBox(height: 12),
                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: _filteredDestinations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _RecommendedTile(
                    destination: _filteredDestinations[index],
                    onToggleSaved: () =>
                        _toggleSaved(_filteredDestinations[index].name),
                    onBook: (booking) => setState(() => _bookings.add(booking)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _getCurrentPage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({this.initial = '', this.onChanged});

  final String initial;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: TextEditingController(text: initial),
      decoration: InputDecoration(
        hintText: 'Search destinations, hotels, or experiences',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: onChanged,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        TextButton(onPressed: () {}, child: const Text('See all')),
      ],
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.categories,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> categories;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(right: 16),
        itemBuilder: (context, index) {
          final bool isSelected = index == selectedIndex;
          return ChoiceChip(
            selected: isSelected,
            onSelected: (_) => onSelected(index),
            label: Text(categories[index]),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w600,
            ),
            selectedColor: Theme.of(context).colorScheme.primary,
            backgroundColor: Colors.grey.shade100,
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: categories.length,
      ),
    );
  }
}

class Destination {
  const Destination({
    required this.name,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.price,
    required this.category,
  });

  final String name;
  final String location;
  final String imageUrl;
  final double rating;
  final int price;
  final String category; // One of _categories
}

const List<Destination> destinations = <Destination>[
  Destination(
    name: 'Bali Getaway',
    location: 'Indonesia',
    imageUrl:
        'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop',
    rating: 4.8,
    price: 420,
    category: 'Mountains',
  ),
  Destination(
    name: 'Swiss Alps',
    location: 'Switzerland',
    imageUrl:
        'https://images.unsplash.com/photo-1501785888041-af3ef285b470?q=80&w=1200&auto=format&fit=crop',
    rating: 4.9,
    price: 780,
    category: 'Beaches',
  ),
  Destination(
    name: 'Santorini Blue',
    location: 'Greece',
    imageUrl:
        'https://www.santoriniexperts.com/wp-content/uploads/santorini-blue-domes-1.jpg',
    rating: 4.7,
    price: 650,
    category: 'Islands',
  ),
  Destination(
    name: 'Tokyo Lights',
    location: 'Japan',
    imageUrl: 'https://www.fubiz.net/wp-content/uploads/2016/08/xavierportela-1.jpg',
    rating: 4.6,
    price: 540,
    category: 'Cities',
  ),
  Destination(
    name: 'New York Skyline',
    location: 'United States',
    imageUrl:
        'https://cdn.surfingtheplanet.com/wp-content/uploads/2017/10/vista-manhattan-top-rock-nueva-york.jpg?strip=all&lossy=1&ssl=1',
    rating: 4.5,
    price: 590,
    category: 'Cities',
  ),
  Destination(
    name: 'Lahbab Desert',
    location: 'Dubai',
    imageUrl:
        'https://desertbuggyrental.com/wp-content/uploads/2025/09/Al-Lahbab-desert-safari.jpeg',
    rating: 4.6,
    price: 540,
    category: 'Deserts',
  ),
];

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.destination,
    this.onToggleSaved,
    this.onBook,
  });

  final Destination destination;
  final VoidCallback? onToggleSaved;
  final Function(BookingDetails)? onBook;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    destination.imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: onToggleSaved,
                    icon: const Icon(Icons.favorite_border),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    destination.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    destination.location,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber[400], size: 20),
                      const SizedBox(width: 4),
                      Text(
                        destination.rating.toString(),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        '\$${destination.price}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final booking = await Navigator.push<BookingDetails>(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                BookingPage(destination: destination),
                          ),
                        );
                        if (booking != null && onBook != null) {
                          onBook!(booking);
                        }
                      },
                      child: const Text('Book Now'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendedTile extends StatelessWidget {
  const _RecommendedTile({
    required this.destination,
    this.onToggleSaved,
    this.onBook,
  });

  final Destination destination;
  final VoidCallback? onToggleSaved;
  final Function(BookingDetails)? onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            destination.imageUrl,
            width: 64,
            height: 64,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(destination.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Row(
          children: <Widget>[
            const Icon(Icons.location_on_outlined, size: 14),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                destination.location,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.star, size: 14, color: Colors.amber),
            const SizedBox(width: 4),
            Text(destination.rating.toStringAsFixed(1)),
          ],
        ),
        trailing: SizedBox(
          width: 140,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Text('\$${destination.price}', style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onToggleSaved,
                child: const Icon(
                  Icons.favorite_border,
                  color: Colors.red,
                  size: 18,
                ),
              ),
              const SizedBox(width: 4),
              ElevatedButton(
                onPressed: () async {
                  final booking = await Navigator.push<BookingDetails>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingPage(destination: destination),
                    ),
                  );
                  if (booking != null && onBook != null) {
                    onBook!(booking);
                  }
                },
                child: const Text('Book', style: TextStyle(fontSize: 11)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 28),
                ),
              ),
            ],
          ),
        ),
          
        ),
      );
  }
}