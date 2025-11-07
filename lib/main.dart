// lib/main.dart
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

void main() {
  runApp(const FoodVibeApp());
}

class FoodVibeApp extends StatelessWidget {
  const FoodVibeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Vibe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        scaffoldBackgroundColor: Colors.black,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

/* -------------------- Splash -> Home flow -------------------- */
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600));
    _c.forward();
    Future.delayed(const Duration(milliseconds: 1700), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, a, __, c) {
            return FadeTransition(opacity: a, child: c);
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // keep animated background behind splash
      body: Stack(
        children: [
          const AnimatedBackground(),
          Center(
            child: ScaleTransition(
              scale: CurvedAnimation(parent: _c, curve: Curves.elasticOut),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // logo bubble
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.orangeAccent.shade200,
                          Colors.pinkAccent.shade200
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          // ignore: deprecated_member_use
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.delivery_dining,
                        size: 64, color: Colors.white),
                  ),
                  const SizedBox(height: 18),
                  const Text('Food Vibe',
                      style: TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Opacity(
                    opacity: 0.9,
                    child: Text('Delicious delivered. Fast.',
                        style: Theme.of(context).textTheme.bodyMedium),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* -------------------- Animated Background -------------------- */
/* A colorful animated gradient + moving soft blobs using CustomPainter */
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<_Blob> blobs;

  @override
  void initState() {
    super.initState();
    _ctrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..repeat();
    // define a few moving blobs with different speeds/sizes
    blobs = [
      _Blob(
          offset: const Offset(0.2, 0.25),
          radius: 280,
          dx: 0.01,
          dy: 0.005,
          // ignore: deprecated_member_use
          color: Colors.pinkAccent.shade100.withOpacity(0.18)),
      _Blob(
          offset: const Offset(0.8, 0.15),
          radius: 200,
          dx: -0.008,
          dy: 0.006,
          // ignore: deprecated_member_use
          color: Colors.deepPurpleAccent.shade100.withOpacity(0.14)),
      _Blob(
          offset: const Offset(0.1, 0.8),
          radius: 220,
          dx: 0.006,
          dy: -0.009,
          // ignore: deprecated_member_use
          color: Colors.orangeAccent.shade100.withOpacity(0.12)),
      _Blob(
          offset: const Offset(0.7, 0.75),
          radius: 160,
          dx: -0.007,
          dy: -0.01,
          // ignore: deprecated_member_use
          color: Colors.tealAccent.shade100.withOpacity(0.10)),
    ];
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return CustomPaint(
          painter:
              _BackgroundPainter(animationValue: _ctrl.value, blobs: blobs),
          size: MediaQuery.of(context).size,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 0.0, sigmaY: 0.0),
            child: Container(), // transparent layer to allow painter to show
          ),
        );
      },
    );
  }
}

class _Blob {
  Offset offset; // relative (0..1)
  final double radius;
  final double dx, dy; // direction speeds
  final Color color;

  _Blob(
      {required this.offset,
      required this.radius,
      required this.dx,
      required this.dy,
      required this.color});
}

class _BackgroundPainter extends CustomPainter {
  final double animationValue;
  final List<_Blob> blobs;
  final Random rnd = Random();

  _BackgroundPainter({required this.animationValue, required this.blobs});

  @override
  void paint(Canvas canvas, Size size) {
    // animated gradient base
    final rect = Offset.zero & size;

    // move gradient stop slightly over time for life
    final double t = animationValue * 2 * pi;
    final gradient = LinearGradient(
      begin: Alignment(-0.9 + 0.3 * sin(t), -0.8),
      end: Alignment(0.9, 0.8 + 0.25 * cos(t)),
      colors: [
        // layered warm/cool for depth
        const Color(0xFF0F044C),
        Color.lerp(const Color(0xFF0F044C), Colors.deepPurple.shade700, 0.2)!,
        Colors.deepPurple.shade600,
        Colors.deepPurple.shade400,
      ],
      stops: const [0.0, 0.35, 0.7, 1.0],
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    // draw soft glowing circular blobs
    for (var blob in blobs) {
      // animate position slightly
      final dx = blob.dx * sin(t * (1 + blob.dx * 5));
      final dy = blob.dy * cos(t * (1 + blob.dy * 5));
      final center = Offset(size.width * (blob.offset.dx + dx),
          size.height * (blob.offset.dy + dy));
      final r = blob.radius;

      // radial gradient for soft glow
      final g = RadialGradient(
        // ignore: deprecated_member_use
        colors: [blob.color, blob.color.withOpacity(0.0)],
      );
      final paintBlob = Paint()
        ..shader = g.createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, paintBlob);
    }

    // a subtle diagonal shimmer overlay
    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        // ignore: deprecated_member_use
        colors: [Colors.white.withOpacity(0.02), Colors.white.withOpacity(0.0)],
      ).createShader(rect)
      ..blendMode = BlendMode.overlay;
    canvas.drawRect(rect, shimmerPaint);
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter old) => true;
}

/* -------------------- Simple Data Models & Cart -------------------- */
class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image;

  FoodItem(
      {required this.id,
      required this.name,
      required this.description,
      required this.price,
      required this.image});
}

class Restaurant {
  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final String image;
  final List<FoodItem> items;

  Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.image,
    required this.items,
  });
}

class CartModel extends ChangeNotifier {
  final Map<String, int> _items = {}; // foodId -> qty
  final Map<String, FoodItem> _catalog = {};

  void registerItem(FoodItem item) {
    _catalog[item.id] = item;
  }

  void add(FoodItem item) {
    _catalog[item.id] = item;
    _items[item.id] = (_items[item.id] ?? 0) + 1;
    notifyListeners();
  }

  void removeOne(FoodItem item) {
    if (!_items.containsKey(item.id)) return;
    if (_items[item.id]! > 1) {
      _items[item.id] = _items[item.id]! - 1;
    } else {
      _items.remove(item.id);
    }
    notifyListeners();
  }

  void removeAll(FoodItem item) {
    _items.remove(item.id);
    notifyListeners();
  }

  int quantityOf(FoodItem item) => _items[item.id] ?? 0;

  List<MapEntry<FoodItem, int>> get entries {
    return _items.entries
        .map((e) => MapEntry(_catalog[e.key]!, e.value))
        .toList();
  }

  double get total {
    return entries.fold(0.0, (p, e) => p + e.key.price * e.value);
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

/* -------------------- Home Screen -------------------- */

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final List<Restaurant> restaurants;
  late final CartModel cart;

  @override
  void initState() {
    super.initState();

    restaurants = [
      Restaurant(
        id: 'r1',
        name: 'Spice Hub',
        cuisine: 'Indian',
        rating: 4.5,
        image: 'assets/images/restaurant1..jpg',
        items: [
          FoodItem(
              id: 'f3',
              name: 'Masala Dosa',
              description: 'Crispy dosa with spicy chutney',
              price: 160,
              image: 'assets/images/masala_dosa.jpg'),
        ],
      ),
      Restaurant(
        id: 'r2',
        name: 'Green Bowl',
        cuisine: 'Healthy',
        rating: 4.3,
        image: 'assets/images/restaurant2.jpg',
        items: [
          FoodItem(
              id: 'f1',
              name: 'Paneer Wrap',
              description: 'Tasty and fresh - chef special',
              price: 80,
              image: 'assets/images/paneer_wrap.jpg'),
        ],
      ),
      Restaurant(
        id: 'r3',
        name: 'Urban Eats',
        cuisine: 'Fast Food',
        rating: 4.2,
        image: 'assets/images/restaurant3.jpg',
        items: [
          FoodItem(
              id: 'f2',
              name: 'Veg Burger',
              description: 'Crispy and juicy veggie delight',
              price: 120,
              image: 'assets/images/veg_burger.jpg'),
        ],
      ),
      Restaurant(
        id: 'r4',
        name: 'Curry Corner',
        cuisine: 'Indian',
        rating: 4.4,
        image: 'assets/images/restaurant4.jpg',
        items: [
          FoodItem(
              id: 'f4',
              name: 'Chicken Biryani',
              description: 'Flavourful biryani with spices',
              price: 200,
              image: 'assets/images/chicken_biryani.jpg'),
        ],
      ),
      Restaurant(
        id: 'r5',
        name: 'Sizzle',
        cuisine: 'Grill',
        rating: 4.1,
        image: 'assets/images/restaurant5.jpg',
        items: [
          FoodItem(
              id: 'f4',
              name: 'Chicken Biryani',
              description: 'salad make u feel happy',
              price: 200,
              image: 'assets/images/salad.jpg'),
        ],
      ),
      Restaurant(
        id: 'r6',
        name: 'Panini House',
        cuisine: 'Italian',
        rating: 4.0,
        image: 'assets/images/restaurant6.jpg',
        items: [
          FoodItem(
              id: 'f5',
              name: 'Pasta',
              description: 'Creamy Italian pasta',
              price: 240,
              image: 'assets/images/pasta.jpg'),
        ],
      ),
    ];

    cart = CartModel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),

          // Foreground content
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔹 Top bar with better visible icons
                    Row(
                      children: [
                        // Profile avatar
                        Container(
                          decoration: BoxDecoration(
                            // ignore: deprecated_member_use
                            color: Colors.black.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(6.0),
                            child: Icon(Icons.person,
                                color: Colors.white, size: 24),
                          ),
                        ),
                        const SizedBox(width: 12),

                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Good evening',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              ),
                              Text(
                                'Abiselvi',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Search icon with shadow
                        Container(
                          decoration: BoxDecoration(
                            // ignore: deprecated_member_use
                            color: Colors.black.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.search, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Cart icon
                        Container(
                          decoration: BoxDecoration(
                            // ignore: deprecated_member_use
                            color: Colors.black.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: _openCart,
                            icon: const Icon(Icons.shopping_cart_outlined,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // 🔹 Categories / hero area
                    SizedBox(
                      height: 140,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _HeroPromoCard(),
                          const SizedBox(width: 12),
                          const _CategoryChip(label: 'Popular'),
                          const SizedBox(width: 8),
                          const _CategoryChip(label: 'New'),
                          const SizedBox(width: 8),
                          const _CategoryChip(label: 'Vegetarian'),
                          const SizedBox(width: 8),
                          const _CategoryChip(label: 'Desserts'),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 🔹 Restaurants list (no overflow)
                    ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: restaurants.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, idx) {
                        final r = restaurants[idx];
                        return RestaurantCard(
                          restaurant: r,
                          onTap: () async {
                            for (var it in r.items) {
                              cart.registerItem(it);
                            }
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    MenuScreen(restaurant: r, cart: cart),
                              ),
                            );
                            setState(() {});
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCart,
        label: const Text('Cart'),
        icon: const Icon(Icons.shopping_bag),
        backgroundColor: Colors.deepOrangeAccent,
      ),
    );
  }

  void _openCart() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
              builder: (_) => ChangeNotifierProviderCart(
                  cart: cart, child: CartScreen(cart: cart))),
        )
        .then((_) => setState(() {}));
  }
}

/* -------------------- UI Components -------------------- */

class _HeroPromoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        // ignore: deprecated_member_use
        gradient: LinearGradient(colors: [
          // ignore: deprecated_member_use
          Colors.orange.shade400.withOpacity(0.95),
          // ignore: deprecated_member_use
          Colors.pink.shade300.withOpacity(0.9)
        ]),
        // ignore: deprecated_member_use
        boxShadow: [
          BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 8))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Spacer(),
          const Text('Hot & Fresh',
              style: TextStyle(
                  color: Colors.white70, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          const Text('Free delivery on first order',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.bottomRight,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white70,
                  foregroundColor: Colors.black),
              onPressed: () {},
              icon: const Icon(Icons.local_shipping),
              label: const Text('Order now'),
            ),
          )
        ]),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  const _CategoryChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      elevation: 4,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      // ignore: deprecated_member_use
      backgroundColor: Colors.deepOrangeAccent.withOpacity(0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Colors.deepOrangeAccent),
      ),
      avatar: const Icon(Icons.restaurant_menu,
          size: 18, color: Colors.deepOrangeAccent),
      label: Text(
        label,
        style: const TextStyle(
          color: Colors.deepOrangeAccent,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback onTap;
  const RestaurantCard(
      {required this.restaurant, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: restaurant.id,
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.white12,
            // ignore: deprecated_member_use
            boxShadow: [
              BoxShadow(
                  // ignore: deprecated_member_use
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 6))
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(14)),
                child: Image.network(restaurant.image,
                    width: 140, height: 120, fit: BoxFit.cover),
              ),
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(restaurant.name,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 6),
                      Text(
                          '${restaurant.cuisine} • ${restaurant.rating.toStringAsFixed(1)} ⭐',
                          style: const TextStyle(color: Colors.white70)),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.timer,
                              size: 16, color: Colors.white70),
                          const SizedBox(width: 6),
                          const Text('25-35 min',
                              style: TextStyle(color: Colors.white70)),
                          const Spacer(),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepOrangeAccent),
                            onPressed: onTap,
                            child: const Text('Menu'),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

/* -------------------- Menu Screen -------------------- */
class MenuScreen extends StatefulWidget {
  final Restaurant restaurant;
  final CartModel cart;
  const MenuScreen({required this.restaurant, required this.cart, super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _ctrl.forward();
    // register items
    for (var it in widget.restaurant.items) {
      widget.cart.registerItem(it);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.restaurant;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(r.name),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ChangeNotifierProviderCart(
                      cart: widget.cart,
                      child: CartScreen(cart: widget.cart))));
            },
            icon: const Icon(Icons.shopping_cart_outlined),
          )
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const AnimatedBackground(),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 90, 18, 120),
            child: Column(
              children: [
                // header card with image
                Hero(
                  tag: r.id,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      r.image,
                      fit: BoxFit.cover,
                      height: 180,
                      width: double.infinity,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Text(r.cuisine,
                        style: const TextStyle(color: Colors.white70))),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                        child: Text(r.name,
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white))),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(10)),
                      child: Row(children: [
                        const Icon(Icons.star, size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(r.rating.toStringAsFixed(1))
                      ]),
                    )
                  ],
                ),
                const SizedBox(height: 18),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: r.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final it = r.items[idx];
                    return _MenuItemTile(
                        item: it,
                        onAdd: () {
                          widget.cart.add(it);
                          setState(() {});
                          // quick snack
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text('${it.name} added'),
                              duration: const Duration(milliseconds: 700)));
                        });
                  },
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ChangeNotifierProviderCart(
                  cart: widget.cart, child: CartScreen(cart: widget.cart))));
        },
        icon: const Icon(Icons.shopping_bag),
        label: Text(
            'Cart • ${widget.cart.entries.fold<int>(0, (p, e) => p + e.value)}'),
        backgroundColor: Colors.deepOrangeAccent,
      ),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onAdd;
  const _MenuItemTile({required this.item, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white10, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        isThreeLine: true,
        leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(item.image,
                width: 64, height: 64, fit: BoxFit.cover)),
        title: Text(item.name,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(item.description,
            style: const TextStyle(color: Colors.white70)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('\u20B9 ${item.price.toStringAsFixed(0)}',
                style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 6),
            ElevatedButton(onPressed: onAdd, child: const Text('Add'))
          ],
        ),
      ),
    );
  }
}

/* -------------------- Cart Screen -------------------- */
class CartScreen extends StatefulWidget {
  final CartModel cart;
  const CartScreen({required this.cart, super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final items = widget.cart.entries;
    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: Stack(
        children: [
          const AnimatedBackground(),
          if (items.isEmpty)
            const Center(
                child: Text('Your cart is empty',
                    style: TextStyle(color: Colors.white70, fontSize: 18)))
          else
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 20),
                        itemBuilder: (context, idx) {
                          final entry = items[idx];
                          final item = entry.key;
                          final qty = entry.value;
                          return Container(
                            decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(item.image,
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover)),
                              title: Text(item.name,
                                  style: const TextStyle(color: Colors.white)),
                              subtitle: Text(
                                  '\u20B9 ${item.price.toStringAsFixed(0)} • Qty: $qty',
                                  style:
                                      const TextStyle(color: Colors.white70)),
                              trailing: Column(
                                children: [
                                  IconButton(
                                      onPressed: () {
                                        setState(() {
                                          widget.cart.add(item);
                                        });
                                      },
                                      icon: const Icon(Icons.add,
                                          color: Colors.white)),
                                  IconButton(
                                      onPressed: () {
                                        setState(() {
                                          widget.cart.removeOne(item);
                                        });
                                      },
                                      icon: const Icon(Icons.remove,
                                          color: Colors.white)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                                  'Total: \u20B9 ${widget.cart.total.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold))),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepOrangeAccent),
                            onPressed: () {
                              // fake checkout
                              showDialog(
                                  context: context,
                                  builder: (_) {
                                    return AlertDialog(
                                      backgroundColor: Colors.black87,
                                      title: const Text('Order placed!',
                                          style:
                                              TextStyle(color: Colors.white)),
                                      content: Text(
                                          'You spent \u20B9 ${widget.cart.total.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                              color: Colors.white70)),
                                      actions: [
                                        TextButton(
                                            onPressed: () {
                                              widget.cart.clear();
                                              Navigator.of(context).pop();
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text('OK'))
                                      ],
                                    );
                                  });
                            },
                            child: const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Text('Checkout')),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/* -------------------- Small helper for providing cart via simple InheritedWidget -------------------- */
class ChangeNotifierProviderCart extends InheritedNotifier {
  const ChangeNotifierProviderCart(
      {required CartModel cart, required super.child, super.key})
      : super(notifier: cart);

  static CartModel of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<ChangeNotifierProviderCart>();
    return provider!.notifier as CartModel;
  }
}
