import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

void main() {
  runApp(const MyApp());
}

const Color kGreen = Color(0xFF00704A);
const Color kDarkGreen = Color(0xFF0B5B3B);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Super App',
      debugShowCheckedModeBanner: false,
      // Allow mouse / trackpad drag scrolling so horizontal lists can be
      // swiped in Chrome responsive mode and desktop, like on a phone.
      scrollBehavior: const AppScrollBehavior(),
      // On wide screens (web/tablet) keep a phone-width layout centred.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFF0F0F0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kGreen),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Requirement 6: bottom nav hides when user scrolls up (content moves up),
  // shows again when user scrolls down.
  bool _showBottomNav = true;

  bool _onScroll(UserScrollNotification n) {
    // Only react to the main vertical list, not horizontal carousels.
    if (n.metrics.axis != Axis.vertical) return false;
    if (n.direction == ScrollDirection.reverse && _showBottomNav) {
      setState(() => _showBottomNav = false);
    } else if (n.direction == ScrollDirection.forward && !_showBottomNav) {
      setState(() => _showBottomNav = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      // Requirement 7: FAB (bag) stays fixed on the screen.
      floatingActionButton: const _BagFab(),
      body: NotificationListener<UserScrollNotification>(
        onNotification: _onScroll,
        // Requirement 3: whole screen scrolls vertically.
        child: CustomScrollView(
          slivers: [
            // Requirement 4: search app bar hides when scrolling up,
            // reappears as soon as user scrolls down.
            const _SearchAppBar(),
            const SliverToBoxAdapter(child: _CategorySection()),
            const SliverToBoxAdapter(child: _QuickActions()),
            SliverToBoxAdapter(
              child: _SectionTitle(title: 'Request Now', onTap: () {}),
            ),
            const SliverToBoxAdapter(child: _RequestNowCarousel()),
            // Requirement 5: 2 original cards + 2 more cards.
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
              sliver: _AdGrid(),
            ),
            // Space so last cards are not hidden behind bottom nav.
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      bottomNavigationBar: AnimatedSlide(
        duration: const Duration(milliseconds: 250),
        offset: _showBottomNav ? Offset.zero : const Offset(0, 1),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: _showBottomNav ? 1 : 0,
          child: const _BottomNav(),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// App bar with search
// ---------------------------------------------------------------------------
class _SearchAppBar extends StatelessWidget {
  const _SearchAppBar();

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      floating: true,
      snap: true,
      pinned: false,
      elevation: 0,
      toolbarHeight: 72,
      automaticallyImplyLeading: false,
      backgroundColor: kDarkGreen,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.qr_code_scanner, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: Colors.black54),
                  SizedBox(width: 8),
                  Text(
                    'Search places',
                    style: TextStyle(color: Colors.black45, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFFFC107),
            child: Text(
              'G',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white24,
            backgroundImage: AssetImage('assets/images/profile/profile.jpg'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Requirement 1: service icons, scroll right and back left
// ---------------------------------------------------------------------------
class _Service {
  final String label;
  final IconData icon;
  final Color color;
  const _Service(this.label, this.icon, this.color);
}

const _services = <_Service>[
  _Service('Food', Icons.rice_bowl, Color(0xFFFF9800)),
  _Service('Express', Icons.inventory_2, Color(0xFFE67E22)),
  _Service('Mart', Icons.shopping_basket, Color(0xFF4CAF50)),
  _Service('Nham24', Icons.delivery_dining, Color(0xFF26C6DA)),
  _Service('Car', Icons.directions_car, Color(0xFF2E7D32)),
  _Service('Bike', Icons.two_wheeler, Color(0xFF388E3C)),
  _Service('Transport', Icons.airport_shuttle, Color(0xFF43A047)),
  _Service('Mall', Icons.shopping_bag, Color(0xFFAB47BC)),
  _Service('GoNow', Icons.location_on, Color(0xFFE53935)),
  _Service('Ride later', Icons.event, Color(0xFF1E88E5)),
  _Service('TukTuk', Icons.electric_rickshaw, Color(0xFF00897B)),
  _Service('Gifts', Icons.card_giftcard, Color(0xFFFDD835)),
  _Service('Pharmacy', Icons.local_pharmacy, Color(0xFFD81B60)),
  _Service('Hotel', Icons.hotel, Color(0xFF5E35B1)),
  _Service('Flights', Icons.flight, Color(0xFF039BE5)),
  _Service('Parcel', Icons.local_shipping, Color(0xFF6D4C41)),
  _Service('Laundry', Icons.local_laundry_service, Color(0xFF00ACC1)),
  _Service('Pet', Icons.pets, Color(0xFFFF7043)),
  _Service('Bills', Icons.receipt, Color(0xFF3949AB)),
  _Service('Rewards', Icons.stars, Color(0xFFFFB300)),
  _Service('Insurance', Icons.health_and_safety, Color(0xFF43A047)),
  _Service('Tickets', Icons.confirmation_number, Color(0xFFE53935)),
  _Service('Coffee', Icons.local_cafe, Color(0xFF795548)),
  _Service('More', Icons.apps, Color(0xFF757575)),
];

class _CategorySection extends StatefulWidget {
  const _CategorySection();

  @override
  State<_CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<_CategorySection> {
  final _controller = ScrollController();
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final max = _controller.position.maxScrollExtent;
      setState(() => _progress = max == 0 ? 0 : _controller.offset / max);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Responsive: show ~5.5 icons per screen width so there is always more
    // to scroll to (the half icon at the edge hints "swipe me").
    final screenWidth = MediaQuery.sizeOf(context).width;
    final itemWidth = (screenWidth / 5.5).clamp(64.0, 84.0);
    final half = (_services.length / 2).ceil();
    final row1 = _services.sublist(0, half);
    final row2 = _services.sublist(half);

    Widget buildRow(List<_Service> items) => Row(
          children: [
            for (final s in items)
              SizedBox(width: itemWidth, child: _ServiceItem(service: s)),
          ],
        );

    return Column(
      children: [
        const SizedBox(height: 16),
        SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildRow(row1),
              const SizedBox(height: 12),
              buildRow(row2),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Scroll indicator (the little bar under the icons)
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(2),
          ),
          alignment: Alignment(-1 + 2 * _progress, 0),
          child: Container(
            width: 24,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceItem extends StatelessWidget {
  final _Service service;
  const _ServiceItem({required this.service});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {},
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: service.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(service.icon, color: service.color, size: 30),
          ),
          const SizedBox(height: 4),
          Text(
            service.label,
            maxLines: 1,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick action buttons (ABA PAY / Ride to airport)
// ---------------------------------------------------------------------------
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: _QuickActionCard(
              top: 'View',
              bottom: 'ABA PAY',
              icon: Icons.account_balance_wallet,
              iconColor: Color(0xFF005B7F),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _QuickActionCard(
              top: 'Schedule',
              bottom: 'Ride to airport',
              icon: Icons.calendar_month,
              iconColor: Color(0xFF00897B),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String top;
  final String bottom;
  final IconData icon;
  final Color iconColor;
  const _QuickActionCard({
    required this.top,
    required this.bottom,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(top, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 2),
                Text(
                  bottom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, color: iconColor),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section title
// ---------------------------------------------------------------------------
class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _SectionTitle({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.black26,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chevron_right,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Requirement 2: Request Now horizontal carousel
// ---------------------------------------------------------------------------
class _Promo {
  final String image;
  final String caption;
  const _Promo(this.image, this.caption);
}

const _promos = <_Promo>[
  _Promo('assets/images/promos/install_locker.png',
      'Get a free GrabFood Locker at your building'),
  _Promo('assets/images/promos/food_25_off.png',
      '25% off GrabFood – order now'),
  _Promo('assets/images/promos/ride_50_off.jpg',
      '50% off your first ride'),
  _Promo('assets/images/promos/free-delivery.jpg',
      'Free delivery on your next order'),
];

class _RequestNowCarousel extends StatelessWidget {
  const _RequestNowCarousel();

  @override
  Widget build(BuildContext context) {
    // Responsive: card is 82% of screen width, banner keeps a 2:1 ratio.
    final width = MediaQuery.sizeOf(context).width * 0.82;
    final imageHeight = width / 2;
    return SizedBox(
      height: imageHeight + 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _promos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = _promos[i];
          return SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    p.image,
                    width: width,
                    height: imageHeight,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  p.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Requirement 5: ad cards grid (2 original + 2 more)
// ---------------------------------------------------------------------------
class _AdCard {
  final String image;
  final bool isAd;
  const _AdCard(this.image, {this.isAd = false});
}

const _adCards = <_AdCard>[
  _AdCard('assets/images/cards/best_seafood.jpg', isAd: true),
  _AdCard('assets/images/cards/fresh_juice.webp'),
  // --- 2 additional cards ---
  _AdCard('assets/images/cards/pizza_house.jpg', isAd: true),
  _AdCard('assets/images/cards/coffee_time.webp'),
];

class _AdGrid extends StatelessWidget {
  const _AdGrid();

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, i) => _AdCardView(card: _adCards[i]),
        childCount: _adCards.length,
      ),
    );
  }
}

class _AdCardView extends StatelessWidget {
  final _AdCard card;
  const _AdCardView({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(card.image, fit: BoxFit.cover),
          ),
          if (card.isAd)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Ad',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(height: 5, color: const Color(0xFFFF7043)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Requirement 7: floating bag button
// ---------------------------------------------------------------------------
class _BagFab extends StatelessWidget {
  const _BagFab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 70),
      child: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.shopping_bag_outlined,
                color: Colors.black54, size: 30),
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Requirement 6: bottom navigation (display only, no screen switching)
// ---------------------------------------------------------------------------
class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: const [
              _NavItem(icon: Icons.home, label: 'Home', selected: true),
              _NavItem(icon: Icons.explore_outlined, label: 'Moments', dot: true),
              _NavItem(icon: Icons.account_balance_wallet_outlined, label: 'Payment'),
              _NavItem(icon: Icons.receipt_long_outlined, label: 'Activity'),
              _NavItem(icon: Icons.chat_bubble_outline, label: 'Messages', badge: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool dot;
  final int badge;
  const _NavItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.dot = false,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? kGreen : Colors.black54;
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: color, size: 26),
              if (dot)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: Colors.red, shape: BoxShape.circle),
                  ),
                ),
              if (badge > 0)
                Positioned(
                  right: -8,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: Colors.red, shape: BoxShape.circle),
                    child: Text('$badge',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
