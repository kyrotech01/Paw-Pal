import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'seller_workspace.dart';
import 'buyer_care.dart';
import 'design_widgets.dart';

const forest = Color(0xFF0D4339);
const leaf = Color(0xFF2F8F74);
const mint = Color(0xFFD7F1E5);
const ground = Color(0xFFF9FAF7);
const coral = Color(0xFFE96E3F);
const sun = Color(0xFFFFC83D);
const line = Color(0xFFD5E5DE);
const muted = Color(0xFF55706A);

Color _ink(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFD7F1E6)
    : forest;
Color _softInk(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFB1C8BF)
    : muted;
Color _accent(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF83D5B4)
    : leaf;
Color _tint(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF24483D)
    : mint;
Color _outline(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF38554A)
    : line;

class _LanguageScope extends InheritedWidget {
  const _LanguageScope({required this.telugu, required super.child});
  final bool telugu;
  @override
  bool updateShouldNotify(_LanguageScope oldWidget) =>
      telugu != oldWidget.telugu;
}

String _tr(BuildContext context, String text) {
  final scope = context.dependOnInheritedWidgetOfExactType<_LanguageScope>();
  if (scope?.telugu != true) return text;
  return const {
        'Home': 'హోమ్',
        'Explore': 'అన్వేషించండి',
        'Chats': 'చాట్స్',
        'Cart': 'కార్ట్',
        'Profile': 'ప్రొఫైల్',
        'Notifications': 'నోటిఫికేషన్లు',
        'Welcome to Paw & Pal': 'Paw & Pal కు స్వాగతం',
        'Sign in': 'లాగిన్',
        'Email': 'ఇమెయిల్',
        'Password (6+ characters)': 'పాస్‌వర్డ్',
        'Create account': 'ఖాతా సృష్టించండి',
        'New here? Create an account': 'కొత్తవారా? ఖాతా సృష్టించండి',
        'Already registered? Sign in': 'ఖాతా ఉందా? లాగిన్',
        'Browse categories': 'వర్గాలను చూడండి',
        'Near you': 'మీ దగ్గరలో',
        'Featured': 'ప్రత్యేకమైనవి',
        'Your pets': 'మీ పెంపుడు జంతువులు',
        'Dogs': 'కుక్కలు',
        'Cats': 'పిల్లులు',
        'Birds': 'పక్షులు',
        'Fishs': 'చేపలు',
        'Food': 'ఆహారం',
        'Vet': 'పశువైద్యుడు',
        'Account': 'ఖాతా',
        'Dark mode': 'డార్క్ మోడ్',
        'Larger text': 'పెద్ద అక్షరాలు',
        'Saved searches': 'సేవ్ చేసిన శోధనలు',
        'Sign out': 'లాగ్ అవుట్',
      }[text] ??
      text;
}

class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch();
  @override
  Widget build(BuildContext context) => PopupMenuButton<bool>(
    tooltip: 'Language',
    onSelected: (value) => PawPalApp._of(context).setTelugu(value),
    itemBuilder: (_) => const [
      PopupMenuItem(value: false, child: Text('English')),
      PopupMenuItem(value: true, child: Text('తెలుగు')),
    ],
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.language, size: 19),
          SizedBox(width: 5),
          Text('English / తెలుగు'),
        ],
      ),
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://mmioxgtywkhuxlnqcdaq.supabase.co',
    publishableKey: 'sb_publishable_lkUywQ96GwOZ1k41fzj38A_Ya2AuS_u',
  );
  final preferences = await SharedPreferences.getInstance();
  runApp(PawPalApp(preferences: preferences));
}

class PawPalApp extends StatefulWidget {
  const PawPalApp({super.key, required this.preferences});

  final SharedPreferences preferences;

  static _PawPalAppState _of(BuildContext context) =>
      context.findAncestorStateOfType<_PawPalAppState>()!;

  @override
  State<PawPalApp> createState() => _PawPalAppState();
}

class _PawPalAppState extends State<PawPalApp> {
  late bool _largeText = widget.preferences.getBool('large_text') ?? false;
  late bool _darkMode = widget.preferences.getBool('dark_mode') ?? false;
  late bool _telugu = widget.preferences.getBool('telugu') ?? false;

  void setTelugu(bool value) {
    widget.preferences.setBool('telugu', value);
    setState(() => _telugu = value);
  }

  void setLargeText(bool value) {
    widget.preferences.setBool('large_text', value);
    setState(() => _largeText = value);
  }

  void setDarkMode(bool value) {
    widget.preferences.setBool('dark_mode', value);
    setState(() => _darkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paw & Pal',
      debugShowCheckedModeBanner: false,
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF11221D),
        colorScheme: ColorScheme.fromSeed(
          seedColor: leaf,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF11221D),
          foregroundColor: Color(0xFFD7F1E6),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A3027),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF38554A)),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xFF1A3027),
          indicatorColor: Color(0xFF315849),
        ),
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(_largeText ? 1.25 : 1)),
        child: _LanguageScope(telugu: _telugu, child: child!),
      ),
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'InstrumentSans',
        scaffoldBackgroundColor: ground,
        colorScheme: ColorScheme.fromSeed(seedColor: forest, primary: forest),
        appBarTheme: const AppBarTheme(
          backgroundColor: ground,
          titleTextStyle: TextStyle(
            fontFamily: 'RedHatText',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: forest,
          ),
          surfaceTintColor: Colors.transparent,
          foregroundColor: forest,
          elevation: 0,
          centerTitle: false,
        ),
        navigationBarTheme: NavigationBarThemeData(
          height: 72,
          backgroundColor: Colors.white,
          indicatorColor: mint,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: line),
          ),
        ),
      ),
      home: _StartScreen(preferences: widget.preferences),
    );
  }
}

class _StartScreen extends StatefulWidget {
  const _StartScreen({required this.preferences});
  final SharedPreferences preferences;

  @override
  State<_StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<_StartScreen> {
  bool _showSplash = true;
  late bool _showOnboarding =
      !(widget.preferences.getBool('onboarding_seen') ?? false);

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return PawSplash(
        returning: !_showOnboarding,
        onContinue: () => setState(() => _showSplash = false),
      );
    }
    if (_showOnboarding) {
      return PawOnboarding(
        onComplete: () {
          widget.preferences.setBool('onboarding_seen', true);
          setState(() => _showOnboarding = false);
        },
      );
    }
    return const PawPalHome();
  }
}

class PetListing {
  const PetListing({
    this.id,
    required this.name,
    required this.breed,
    required this.species,
    required this.age,
    required this.kind,
    required this.price,
    required this.area,
    required this.seller,
    required this.photo,
    this.verified = true,
    this.vaccinated = false,
    this.hasPedigree = false,
    this.featured = false,
  });

  final String? id;
  final String name;
  final String breed;
  final String species;
  final String age;
  final String kind;
  final String price;
  final String area;
  final String seller;
  final String photo;
  final bool verified;
  final bool vaccinated;
  final bool hasPedigree;
  final bool featured;
}

class Product {
  const Product(
    this.name,
    this.category,
    this.price,
    this.color,
    this.icon, {
    this.subscribable = false,
    this.image = '',
  });

  final String name;
  final String category;
  final int price;
  final Color color;
  final IconData icon;
  final bool subscribable;
  final String image;
}

const petListings = [
  PetListing(
    name: 'Labrador puppy',
    breed: 'Labrador Retriever',
    species: 'Dog',
    age: '8 weeks',
    kind: 'For sale',
    price: '₹18,000',
    area: 'Madhurawada',
    seller: 'Sri Lakshmi Pet House',
    photo: 'https://images.pexels.com/photos/7788603/pexels-photo-7788603.jpeg',
  ),
  PetListing(
    name: 'Rescue kitten',
    breed: 'Indian Domestic Cat',
    species: 'Cat',
    age: '4 months',
    kind: 'Adopt',
    price: 'Free',
    area: 'Gajuwaka',
    seller: 'Rushikonda Rescue Trust',
    verified: false,
    photo: 'https://images.pexels.com/photos/7193186/pexels-photo-7193186.jpeg',
  ),
  PetListing(
    name: 'Calico cat',
    breed: 'Calico',
    species: 'Cat',
    age: '2 years',
    kind: 'Mating',
    price: 'Fee on request',
    area: 'MVP Colony',
    seller: 'Happy Tails Breeders',
    photo:
        'https://images.pexels.com/photos/19834943/pexels-photo-19834943.jpeg',
  ),
  PetListing(
    name: 'Toy poodle puppy',
    breed: 'Toy Poodle',
    species: 'Dog',
    age: '3 months',
    kind: 'For sale',
    price: '₹28,000',
    area: 'Siripuram',
    seller: 'Sri Lakshmi Pet House',
    photo: 'https://images.pexels.com/photos/9191500/pexels-photo-9191500.jpeg',
  ),
  PetListing(
    name: 'Chihuahua puppy',
    breed: 'Chihuahua',
    species: 'Dog',
    age: '6 months',
    kind: 'Adopt',
    price: 'Free',
    area: 'Rushikonda',
    seller: 'Rushikonda Rescue Trust',
    verified: false,
    photo:
        'https://images.pexels.com/photos/20321657/pexels-photo-20321657.jpeg',
  ),
  PetListing(
    name: 'Green parrot',
    breed: 'Ringneck',
    species: 'Bird',
    age: '1 year',
    kind: 'For sale',
    price: '₹4,500',
    area: 'Siripuram',
    seller: 'Feather Nest Aviary',
    photo:
        'https://images.pexels.com/photos/34972912/pexels-photo-34972912.jpeg',
  ),
];

const products = [
  Product(
    'Chicken & Rice Adult Dog Food 3kg',
    'Food',
    1249,
    leaf,
    Icons.rice_bowl,
    subscribable: true,
  ),
  Product(
    'Puppy Starter Kibble 1.5kg',
    'Food',
    899,
    coral,
    Icons.pets,
    subscribable: true,
  ),
  Product(
    'Clumping Cat Litter 5L',
    'Litter',
    549,
    Color(0xFF7AA7E0),
    Icons.water_drop,
    subscribable: true,
  ),
  Product('Dental Chew Sticks 200g', 'Treats', 349, sun, Icons.bakery_dining),
  Product(
    'Rope and Ball Play Set',
    'Toys',
    399,
    Color(0xFFE26F9A),
    Icons.sports_baseball,
  ),
  Product(
    'Orthopaedic Dog Bed, Medium',
    'Beds',
    1899,
    Color(0xFF6C5CE7),
    Icons.bed,
  ),
  Product(
    'Joint Care Supplement, 60 chews',
    'Health',
    799,
    forest,
    Icons.health_and_safety,
    subscribable: true,
  ),
];

const sellerData = [
  ('Sri Lakshmi Pet House', 'Pet shop', 'Madhurawada', '4.8'),
  ('Happy Tails Breeders', 'Dog and cat breeder', 'MVP Colony', '4.9'),
  ('Feather Nest Aviary', 'Bird breeder', 'Siripuram', '4.7'),
  ('Rushikonda Rescue Trust', 'Animal shelter', 'Rushikonda', '4.9'),
];

const careData = [
  (
    'Vet visit',
    'Clinic or home visit with vaccine reminders.',
    'From ₹399',
    Icons.vaccines,
  ),
  (
    'Groomer',
    'Bath, trim and nail care from local groomers.',
    'From ₹499',
    Icons.content_cut,
  ),
  (
    'Boarding and daycare',
    'Safe stays for travel and festival weeks.',
    'From ₹699/day',
    Icons.house,
  ),
  (
    'Pet taxi',
    'Comfortable rides to the vet or across the city.',
    'From ₹249/ride',
    Icons.local_taxi,
  ),
];

class PawPalHome extends StatefulWidget {
  const PawPalHome({super.key});

  @override
  State<PawPalHome> createState() => _PawPalHomeState();
}

class _PawPalHomeState extends State<PawPalHome> {
  bool _showAuth = true;
  bool _registerMode = false;
  bool _showPassword = false;
  String _authRole = 'User';
  int _tab = 0;
  bool _showCare = false;
  bool _showAccount = false;
  bool _buyingMode = false;
  bool _subscribe = false;
  String _listingType = 'All';
  String _species = 'All';
  String _productCategory = 'All';
  String _search = '';
  String? _displayName;
  String? _signedInRole;
  String? _homeCity;
  String? _homePhone;
  final _authNameController = TextEditingController();
  final _authEmailController = TextEditingController();
  final _authPasswordController = TextEditingController();
  final _authShopController = TextEditingController();
  final _db = Supabase.instance.client;
  bool _busy = false;
  bool _catalogLoading = true;
  String? _catalogError;
  List<PetListing> _listings = [];
  List<Product> _products = [];
  List<(String, String, String, String)> _sellers = [];
  Map<String, String> _sellerIds = {};
  final Map<int, int> _cart = {};
  final Set<String> _favorites = {};
  final Set<String> _favoriteBusy = {};
  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  Uri? _lastLink;

  int get _cartCount => _cart.values.fold(0, (sum, count) => sum + count);

  int _price(Product product) => _subscribe && product.subscribable
      ? (product.price * .9).round()
      : product.price;

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
      );
  }

  void _go(int index) {
    setState(() {
      _tab = index;
      _showCare = false;
      _showAccount = false;
      _search = '';
    });
  }

  void _openAccount() => setState(() {
    _showAccount = true;
    _showCare = false;
  });

  Future<bool> _requireLogin() async {
    if (_db.auth.currentUser != null) return true;
    final signIn = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Sign in to continue'),
        content: const Text(
          'Use your Paw & Pal account to save and contact sellers.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Sign in'),
          ),
        ],
      ),
    );
    if (signIn == true && mounted) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).popUntil((route) => route.isFirst);
      _openLogin();
    }
    return false;
  }

  Future<void> _loadFavorites() async {
    final id = _db.auth.currentUser?.id;
    if (id == null) return;
    try {
      final rows = await _db
          .from('favorites')
          .select('listing_id')
          .eq('user_id', id);
      if (mounted && _db.auth.currentUser?.id == id) {
        setState(() {
          _favorites
            ..clear()
            ..addAll(rows.map((row) => row['listing_id'] as String));
        });
      }
    } catch (_) {
      if (mounted) _message('Could not load saved pets.');
    }
  }

  Future<void> _toggleFavorite(PetListing pet) async {
    final id = pet.id;
    if (id == null || !await _requireLogin() || !mounted) return;
    final user = _db.auth.currentUser;
    if (user == null || !_favoriteBusy.add(id)) return;
    final saved = _favorites.contains(id);
    try {
      if (saved) {
        await _db
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('listing_id', id);
      } else {
        await _db.from('favorites').insert({
          'user_id': user.id,
          'listing_id': id,
        });
      }
      if (mounted) {
        setState(() => saved ? _favorites.remove(id) : _favorites.add(id));
      }
    } catch (_) {
      if (mounted) _message('Could not update saved pets. Please try again.');
    } finally {
      _favoriteBusy.remove(id);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCatalog();
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _openSharedLink,
      onError: (_) {},
    );
    _appLinks
        .getInitialLink()
        .then((uri) {
          if (uri != null) _openSharedLink(uri);
        })
        .catchError((Object _) {});
    if (_db.auth.currentSession != null) {
      _restoreSession();
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _authNameController.dispose();
    _authEmailController.dispose();
    _authPasswordController.dispose();
    _authShopController.dispose();
    super.dispose();
  }

  Future<void> _openSharedLink(Uri uri) async {
    if (uri.scheme == 'pawandpal' &&
        uri.host == 'seller' &&
        uri.pathSegments.length == 1) {
      if (uri != _lastLink) {
        _lastLink = uri;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openStorefront(uri.pathSegments.single);
        });
      }
      return;
    }
    if (uri.scheme != 'pawandpal' ||
        uri.host != 'listing' ||
        uri.pathSegments.length != 1 ||
        uri == _lastLink) {
      return;
    }
    _lastLink = uri;
    try {
      final row = await _db
          .from('pet_listings')
          .select(_listingColumns)
          .eq('id', uri.pathSegments.single)
          .eq('status', 'active')
          .maybeSingle();
      if (!mounted) return;
      if (row == null) {
        _message('This listing is no longer available.');
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showPet(_petFromRow(row));
      });
    } catch (_) {
      if (mounted) _message('Could not open this listing.');
    }
  }

  Future<void> _openStorefront(String id) async {
    try {
      final seller = await _db
          .from('seller_profiles')
          .select('business_name,description,city,verification')
          .eq('id', id)
          .maybeSingle();
      final listings = await _db
          .from('pet_listings')
          .select(_listingColumns)
          .eq('seller_id', id)
          .eq('status', 'active')
          .limit(20);
      final products = await _db
          .from('products')
          .select('name,price')
          .eq('seller_id', id)
          .eq('is_active', true)
          .limit(20);
      if (!mounted) return;
      if (seller == null) {
        _message('Storefront unavailable.');
        return;
      }
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: FractionallySizedBox(
            heightFactor: .8,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  seller['business_name'] as String? ?? 'Storefront',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(seller['city'] as String? ?? ''),
                if (seller['verification'] == 'verified')
                  const Chip(label: Text('Verified seller')),
                if (seller['description'] != null)
                  Text(seller['description'] as String),
                TextButton.icon(
                  onPressed: () async {
                    final link = Uri(
                      scheme: 'pawandpal',
                      host: 'seller',
                      pathSegments: [id],
                    );
                    await launchUrl(
                      Uri.https('wa.me', '/', {
                        'text': 'Visit this Paw & Pal store: $link',
                      }),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share storefront'),
                ),
                for (final row in listings)
                  ListTile(
                    title: Text(row['title'] as String? ?? 'Pet'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _showPet(_petFromRow(row));
                    },
                  ),
                if (listings.isEmpty) const Text('No active pet listings yet.'),
                if (products.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      'Products',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                for (final product in products)
                  ListTile(
                    title: Text(product['name'] as String? ?? 'Product'),
                    subtitle: Text('₹${product['price']}'),
                  ),
              ],
            ),
          ),
        ),
      );
    } catch (_) {
      if (mounted) _message('Could not open storefront.');
    }
  }

  Future<void> _shareListing(PetListing pet) async {
    if (pet.id == null) return;
    final link = Uri(
      scheme: 'pawandpal',
      host: 'listing',
      pathSegments: [pet.id!],
    );
    final whatsapp = Uri.https('wa.me', '/', {
      'text': 'See ${pet.name} on Paw & Pal: $link',
    });
    if (!await launchUrl(whatsapp, mode: LaunchMode.externalApplication) &&
        mounted) {
      _message('Could not open WhatsApp sharing.');
    }
  }

  Future<void> _startChat(PetListing pet, {bool fromSheet = true}) async {
    if (!await _requireLogin()) return;
    if (pet.id == null) return;
    try {
      final id = await _db.rpc(
        'start_conversation',
        params: {'p_listing': pet.id},
      );
      if (!mounted) return;
      if (fromSheet) Navigator.of(context).pop();
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ConversationPage(client: _db, id: id as String),
        ),
      );
    } catch (_) {
      if (mounted) _message('Could not start the conversation.');
    }
  }

  Future<void> _requestListing(PetListing pet) async {
    if (!await _requireLogin()) return;
    final user = _db.auth.currentUser;
    if (pet.id == null || user == null) return;
    try {
      await _db.from('listing_requests').insert({
        'listing_id': pet.id,
        'requester_id': user.id,
        'purpose': pet.kind == 'Adopt'
            ? 'adoption'
            : pet.kind == 'Mating'
            ? 'mating'
            : 'sale',
      });
      if (!mounted) return;
      Navigator.of(context).pop();
      _message('Request sent to ${pet.seller}.');
    } catch (_) {
      if (mounted) {
        _message(
          'Could not send the request. You may already have requested this listing.',
        );
      }
    }
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _NotificationsPage(client: _db)),
    );
  }

  void _openSavedSearches() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SavedSearchesPage(client: _db, initialSearch: _search),
      ),
    );
  }

  Map<String, dynamic> _related(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : {};

  static const _listingColumns =
      'id,title,purpose,price,adoption_fee,stud_fee,age_months,city,is_vaccinated,has_kci_papers,is_featured,pet_categories(name),breeds(name),seller_profiles(business_name,verification),listing_media(url,sort_order,is_video)';

  PetListing _petFromRow(Map<String, dynamic> row) {
    final category = _related(row['pet_categories']);
    final breed = _related(row['breeds']);
    final seller = _related(row['seller_profiles']);
    final media =
        (row['listing_media'] as List? ?? [])
            .whereType<Map>()
            .where((m) => m['is_video'] != true && m['url'] != null)
            .toList()
          ..sort(
            (a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0),
          );
    final purpose = row['purpose'] as String? ?? 'sale';
    final amount = purpose == 'adoption'
        ? row['adoption_fee']
        : purpose == 'mating'
        ? row['stud_fee']
        : row['price'];
    return PetListing(
      id: row['id'] as String?,
      name: row['title'] as String? ?? 'Pet',
      breed:
          breed['name'] as String? ??
          category['name'] as String? ??
          'Unknown breed',
      species: category['name'] as String? ?? 'Other',
      age: row['age_months'] == null
          ? 'Age unknown'
          : '${row['age_months']} months',
      kind: purpose == 'adoption'
          ? 'Adopt'
          : purpose == 'mating'
          ? 'Mating'
          : 'For sale',
      price: amount == null ? 'On request' : '₹$amount',
      area: row['city'] as String? ?? '',
      seller: seller['business_name'] as String? ?? 'Seller',
      photo: media.isEmpty ? '' : media.first['url'] as String,
      verified: seller['verification'] == 'verified',
      vaccinated: row['is_vaccinated'] == true,
      hasPedigree: row['has_kci_papers'] == true,
      featured: row['is_featured'] == true,
    );
  }

  Future<void> _loadCatalog() async {
    unawaited(_loadHomeCity());
    setState(() {
      _catalogLoading = true;
      _catalogError = null;
    });
    try {
      final results = await Future.wait([
        _db
            .from('pet_listings')
            .select(_listingColumns)
            .eq('status', 'active')
            .limit(100),
        _db
            .from('products')
            .select('name,price,image_urls,product_categories(name)')
            .eq('is_active', true)
            .limit(100),
        _db
            .from('seller_profiles')
            .select('id,business_name,type,city,rating_avg')
            .eq('verification', 'verified')
            .limit(100),
      ]);
      final listings = results[0].map(_petFromRow).toList();
      final items = results[1].map((row) {
        final category =
            _related(row['product_categories'])['name'] as String? ?? 'Other';
        final price = (row['price'] as num? ?? 0).round();
        return Product(
          row['name'] as String,
          category,
          price,
          leaf,
          Icons.shopping_bag_outlined,
          image: (row['image_urls'] as List? ?? []).whereType<String>().isEmpty
              ? ''
              : (row['image_urls'] as List).whereType<String>().first,
        );
      }).toList();
      final sellers = results[2]
          .map(
            (row) => (
              row['business_name'] as String,
              (row['type'] as String? ?? '').replaceAll('_', ' '),
              row['city'] as String? ?? '',
              (row['rating_avg'] as num? ?? 0).toStringAsFixed(1),
            ),
          )
          .toList();
      if (!mounted) return;
      setState(() {
        _listings = listings;
        _products = items;
        _sellers = sellers;
        _sellerIds = {
          for (final row in results[2])
            row['business_name'] as String: row['id'] as String,
        };
        _catalogLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _catalogLoading = false;
        _catalogError =
            'Could not load the catalogue. Check your connection and try again.';
      });
    }
  }

  Future<void> _loadHomeCity() async {
    final user = _db.auth.currentUser;
    if (user == null) return;
    try {
      final row = await _db
          .from('profiles')
          .select('city,phone')
          .eq('id', user.id)
          .maybeSingle();
      if (mounted)
        setState(() {
          _homeCity = row?['city'] as String?;
          _homePhone = row?['phone'] as String?;
        });
    } catch (_) {}
  }

  Future<void> _restoreSession() async {
    try {
      await _finishSession();
    } catch (_) {
      if (mounted) {
        _message('Could not load your account. Please sign in again.');
      }
    }
  }

  Future<void> _finishSession({String? requestedRole}) async {
    final user = _db.auth.currentUser;
    if (user == null) return;
    final profile = await _db
        .from('profiles')
        .select('full_name,role')
        .eq('id', user.id)
        .single();
    var seller = await _db
        .from('seller_profiles')
        .select('business_name')
        .eq('owner_id', user.id)
        .maybeSingle();
    final businessName = user.userMetadata?['seller_business_name'] as String?;
    if (seller == null &&
        businessName != null &&
        businessName.isNotEmpty &&
        requestedRole != 'User' &&
        requestedRole != 'Admin') {
      seller = await _db
          .from('seller_profiles')
          .insert({
            'owner_id': user.id,
            'type': 'individual',
            'business_name': businessName,
          })
          .select('business_name')
          .single();
    }
    final role = profile['role'] == 'admin'
        ? 'admin'
        : seller != null
        ? 'seller'
        : 'user';
    if ((requestedRole == 'Admin' && role != 'admin') ||
        (requestedRole == 'Seller' && role != 'seller') ||
        (requestedRole == 'User' && role != 'user')) {
      await _db.auth.signOut();
      if (mounted) _message('This account does not match the selected role.');
      return;
    }
    if (!mounted) return;
    setState(() {
      _displayName = profile['full_name'] as String?;
      _signedInRole = role;
      _showAuth = false;
      _showAccount = false;
      _tab = 0;
    });
    _authPasswordController.clear();
    unawaited(_loadFavorites());
    _loadCatalog();
  }

  Future<void> _submitAuth() async {
    if (_busy) return;
    final email = _authEmailController.text.trim().toLowerCase();
    final password = _authPasswordController.text;
    final registering = _registerMode && _authRole != 'Admin';
    final name = _authNameController.text.trim();
    final shop = _authShopController.text.trim();
    if (!email.contains('@') ||
        password.length < 6 ||
        (registering &&
            (name.isEmpty || (_authRole == 'Seller' && shop.isEmpty)))) {
      _message(
        'Enter the required details and a password of at least 6 characters.',
      );
      return;
    }
    setState(() => _busy = true);
    try {
      if (registering) {
        final response = await _db.auth.signUp(
          email: email,
          password: password,
          data: {
            'full_name': name,
            if (_authRole == 'Seller') 'seller_business_name': shop,
          },
        );
        if (response.session == null) {
          if (mounted) {
            setState(() => _registerMode = false);
            _message('Check your email to confirm your account, then sign in.');
          }
          return;
        }
      } else {
        await _db.auth.signInWithPassword(email: email, password: password);
      }
      await _finishSession(
        requestedRole: registering && _authRole == 'Seller' ? 'Seller' : null,
      );
    } on AuthException catch (e) {
      if (mounted) _message(e.message);
    } catch (_) {
      if (mounted) _message('Could not load your account. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    try {
      await _db.auth.signOut();
      if (!mounted) return;
      setState(() {
        _displayName = null;
        _homeCity = null;
        _homePhone = null;
        _signedInRole = null;
        _showAuth = true;
        _showAccount = false;
        _registerMode = false;
        _authRole = 'User';
        _cart.clear();
        _favorites.clear();
      });
    } catch (_) {
      if (mounted) _message('Could not sign out. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showAuth) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => setState(() {
                        _showAuth = false;
                        _tab = 0;
                      }),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const Spacer(),
                    const _LanguageSwitch(),
                  ],
                ),
              ),
              Expanded(child: _authPage()),
            ],
          ),
        ),
      );
    }
    if (_signedInRole == 'seller' && !_buyingMode && !_showAccount) {
      return SellerWorkspace(
        client: _db,
        onProfile: () => setState(() {
          _buyingMode = true;
          _showAccount = true;
        }),
        onNotifications: _openNotifications,
      );
    }
    final titles = [
      'Home',
      'Explore',
      'Chats',
      'Cart',
      'Profile',
      'Sellers',
      'Shop',
      'Health card',
    ];
    final page = _showAccount
        ? _accountPage()
        : _showCare
        ? _carePage()
        : switch (_tab) {
            0 => _homePage(),
            1 => _petsPage(),
            2 => ConversationList(
              client: _db,
              seller: false,
              onBrowse: () => _go(1),
            ),
            3 => _cartPage(),
            4 => _accountPage(),
            5 => _sellersPage(),
            6 => _shopPage(),
            _ => _healthPage(),
          };

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/branding/paw_pal_mark.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _showAccount
                  ? 'Account'
                  : _showCare
                  ? 'Pet care'
                  : titles[_tab],
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: _ink(context),
              ),
            ),
          ],
        ),
        actions: [
          if (_showAccount || _showCare)
            IconButton(
              onPressed: () => setState(() {
                _showAccount = false;
                _showCare = false;
              }),
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
            ),
          if (!_showCare && !_showAccount)
            IconButton(
              onPressed: _openNotifications,
              tooltip: 'Notifications',
              icon: const Icon(Icons.notifications_outlined),
            ),
          if (!_showCare && !_showAccount)
            IconButton(
              onPressed: _openAccount,
              tooltip: 'Account',
              icon: const Icon(Icons.account_circle_outlined),
            ),
          if (!_showCare && !_showAccount)
            IconButton(
              onPressed: _openCart,
              tooltip: 'Open cart',
              icon: Badge(
                isLabelVisible: _cartCount > 0,
                label: Text('$_cartCount'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(child: page),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _showAccount
            ? 4
            : _tab > 4
            ? 1
            : _tab,
        onDestinationSelected: _go,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: _tr(context, 'Home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.pets_outlined),
            selectedIcon: const Icon(Icons.pets),
            label: _tr(context, 'Explore'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            selectedIcon: const Icon(Icons.chat_bubble),
            label: _tr(context, 'Chats'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_cart_outlined),
            selectedIcon: const Icon(Icons.shopping_cart),
            label: _tr(context, 'Cart'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: _tr(context, 'Profile'),
          ),
        ],
      ),
    );
  }

  Widget _catalogNotice() {
    if (_catalogLoading) return const LinearProgressIndicator();
    if (_catalogError == null) return const SizedBox.shrink();
    return Card(
      child: ListTile(
        title: Text(_catalogError!),
        trailing: TextButton(
          onPressed: _loadCatalog,
          child: const Text('Retry'),
        ),
      ),
    );
  }

  Future<void> _openSellerEntry() async {
    if (_signedInRole == 'seller') {
      setState(() {
        _buyingMode = false;
        _showAccount = false;
      });
      return;
    }
    if (_db.auth.currentUser == null) {
      setState(() {
        _authRole = 'Seller';
        _registerMode = true;
        _showAuth = true;
        _showAccount = false;
      });
      return;
    }
    _message('Seller applications can be started from seller registration.');
  }

  Widget _compactPetCard(PetListing pet, double width) => SizedBox(
    width: width,
    child: Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _showPet(pet),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PetAvatar(
              url: pet.photo,
              size: 108,
              radius: 0,
              width: double.infinity,
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [pet.area, pet.age].where((v) => v.isNotEmpty).join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _softInk(context), fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    pet.price,
                    style: TextStyle(
                      color: _ink(context),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _homePage() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final city = _homeCity?.trim() ?? '';
    final nearby = city.isEmpty
        ? _listings
        : _listings
              .where((p) => p.area.toLowerCase() == city.toLowerCase())
              .toList();
    final name = _displayName?.trim().split(RegExp(r'\s+')).first ?? '';
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      children: [
        _catalogNotice(),
        Text(
          name.isEmpty ? greeting : '$greeting, $name',
          style: TextStyle(color: _softInk(context), fontSize: 15),
        ),
        const SizedBox(height: 2),
        Text(
          'Paw & Pal',
          style: TextStyle(
            fontFamily: 'RedHatText',
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
            color: _ink(context),
          ),
        ),
        const SizedBox(height: 16),
        _searchField('Search breed, city or pet type'),
        const SizedBox(height: 20),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: forest,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -38,
                top: -48,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: mint.withValues(alpha: .10),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FIND YOUR NEXT COMPANION',
                      style: TextStyle(
                        color: sun,
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Buy, adopt or meet a breeder near you',
                      style: TextStyle(
                        fontFamily: 'RedHatText',
                        color: Colors.white,
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      city.isEmpty
                          ? 'Explore local sellers, photos and vaccination details.'
                          : 'Explore verified sellers around $city, with photos and vaccination details.',
                      style: const TextStyle(
                        color: Color(0xFFD7F1E5),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _go(1),
                          icon: const Icon(Icons.arrow_forward),
                          style: FilledButton.styleFrom(
                            backgroundColor: sun,
                            foregroundColor: forest,
                          ),
                          label: const Text('Browse pets'),
                        ),
                        OutlinedButton(
                          onPressed: _openSellerEntry,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFF8CB5A9)),
                          ),
                          child: const Text('List a pet'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            _quickAction(Icons.pets, 'Buy', () {
              _go(1);
              setState(() => _listingType = 'For sale');
            }),
            _quickAction(Icons.favorite, 'Adopt', () {
              _go(1);
              setState(() => _listingType = 'Adopt');
            }),
            _quickAction(Icons.storefront, 'Sellers', () => _go(5)),
            _quickAction(Icons.shopping_bag, 'Shop', () => _go(6)),
          ],
        ),
        const SizedBox(height: 22),
        _sectionTitle('Browse categories'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in ['Dog', 'Cat', 'Bird', 'Fish'])
              ActionChip(
                label: Text(category == 'Fish' ? 'Fish' : '${category}s'),
                onPressed: () {
                  _go(1);
                  setState(() {
                    _species = category;
                    _listingType = 'All';
                  });
                },
              ),
            ActionChip(
              label: const Text('Food'),
              onPressed: () {
                _go(6);
                setState(() => _productCategory = 'Food');
              },
            ),
            ActionChip(
              label: const Text('Vet'),
              onPressed: () => setState(() => _showCare = true),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _sectionTitle(
          city.isEmpty ? 'Near you' : 'Near you in $city',
          onTap: () => _go(1),
        ),
        const SizedBox(height: 10),
        if (nearby.isEmpty && !_catalogLoading)
          Text(
            city.isEmpty
                ? 'New listings will appear here.'
                : 'No listings nearby yet. Browse all pets.',
            style: TextStyle(color: _softInk(context)),
          )
        else
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final pet in nearby.take(4))
                  _compactPetCard(pet, (box.maxWidth - 12) / 2),
              ],
            ),
          ),
      ],
    );
  }

  Widget _petsPage() {
    final found = _listings.where((pet) {
      final matchesType = _listingType == 'All' || pet.kind == _listingType;
      final matchesSpecies = _species == 'All' || pet.species == _species;
      final text = '${pet.name} ${pet.breed} ${pet.area} ${pet.seller}'
          .toLowerCase();
      return matchesType &&
          matchesSpecies &&
          text.contains(_search.toLowerCase());
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      children: [
        _catalogNotice(),
        Text('Buy, adopt or mate', style: TextStyle(color: _softInk(context))),
        Text(
          'Pets',
          style: TextStyle(
            fontFamily: 'RedHatText',
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: _ink(context),
          ),
        ),
        const SizedBox(height: 14),
        _searchField('Breed, area or seller'),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _openSavedSearches,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Saved searches'),
          ),
        ),
        const SizedBox(height: 12),
        _choiceChips(
          ['All', 'Dog', 'Cat', 'Bird', 'Fish', 'Rabbit', 'Hamster', 'Other'],
          _species,
          (value) => setState(() => _species = value),
        ),
        const SizedBox(height: 8),
        _choiceChips(
          ['All', 'For sale', 'Adopt', 'Mating'],
          _listingType,
          (value) => setState(() => _listingType = value),
        ),
        const SizedBox(height: 4),
        if (found.isEmpty && !_catalogLoading && _catalogError == null)
          const _EmptyState(
            text: 'No pets match. Try another breed, area or filter.',
          ),
        for (final listing in found) _petListingCard(listing),
      ],
    );
  }

  Widget _sellersPage() => ListView(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
    children: [
      _catalogNotice(),
      Text(
        'Pet shops, breeders and shelters',
        style: TextStyle(color: _softInk(context)),
      ),
      Text(
        'Sellers',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: _ink(context),
        ),
      ),
      OutlinedButton.icon(
        onPressed: _openAccount,
        icon: const Icon(Icons.login),
        label: const Text('Account'),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF0D4A43),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sell your pets here',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Reach buyers and adopters nearby',
                    style: TextStyle(color: Color(0xFFC9E4DC)),
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: _openAccount,
              style: FilledButton.styleFrom(
                backgroundColor: sun,
                foregroundColor: forest,
              ),
              child: const Text('List a pet'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      if (_sellers.isEmpty && !_catalogLoading && _catalogError == null)
        const _EmptyState(text: 'No verified sellers yet.'),
      for (final seller in _sellers) _sellerTile(seller, large: true),
      const SizedBox(height: 20),
      Card(
        child: ExpansionTile(
          leading: Icon(Icons.camera_alt_outlined, color: _ink(context)),
          title: Text('Seller tip: better pet photos'),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                'Use natural light, a clean background and clear photos from the front and side. Let the pet rest between photos.',
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Future<void> _forgotPassword() async {
    final email = TextEditingController(text: _authEmailController.text.trim());
    final address = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Reset password'),
        content: TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, email.text.trim()),
            child: const Text('Send email'),
          ),
        ],
      ),
    );
    email.dispose();
    if (address == null || !address.contains('@')) return;
    try {
      await _db.auth.resetPasswordForEmail(address);
      if (mounted) {
        _message('If this email has an account, a reset link has been sent.');
      }
    } catch (_) {
      if (mounted) {
        _message('Could not send the reset email. Please try again.');
      }
    }
  }

  void _openLogin() => setState(() {
    _showAuth = true;
    _showAccount = false;
    _registerMode = false;
    _authRole = 'User';
  });

  Widget _authPage() {
    final seller = _authRole == 'Seller';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ClipOval(
                  child: Image.asset(
                    'assets/branding/paw_pal_mark.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _registerMode ? 'Create your account' : 'Welcome to Paw & Pal',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _ink(context),
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Buy · Adopt · Care',
                textAlign: TextAlign.center,
                style: TextStyle(color: _softInk(context), fontSize: 14),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: line),
                ),
                child: Row(
                  children: [
                    for (final role in ['User', 'Seller'])
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => setState(() {
                            _authRole = role;
                            _registerMode = false;
                          }),
                          child: Container(
                            height: 38,
                            decoration: BoxDecoration(
                              color: role == _authRole
                                  ? mint
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  role == 'User'
                                      ? Icons.person_outline
                                      : Icons.storefront_outlined,
                                  size: 18,
                                  color: forest,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  role,
                                  style: const TextStyle(
                                    color: forest,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _registerMode
                                  ? 'Your details'
                                  : seller
                                  ? 'Seller sign in'
                                  : 'User sign in',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (!_registerMode)
                            _tag(seller ? 'Seller' : 'Pet Parent', mint),
                        ],
                      ),
                      const SizedBox(height: 18),
                      if (_registerMode) ...[
                        const Text('Full name'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _authNameController,
                          decoration: _authDecoration(
                            'Full name',
                            Icons.person_outline,
                          ),
                        ),
                        if (seller) ...[
                          const SizedBox(height: 12),
                          const Text('Shop or shelter name'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _authShopController,
                            decoration: _authDecoration(
                              'Shop or shelter name',
                              Icons.storefront_outlined,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                      ],
                      const Text('Email'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _authEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _authDecoration(
                          'you@pawandpal.in',
                          Icons.mail_outline,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Expanded(child: Text('Password')),
                          if (!_registerMode)
                            TextButton(
                              onPressed: _forgotPassword,
                              child: const Text('Forgot password?'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _authPasswordController,
                        obscureText: !_showPassword,
                        decoration:
                            _authDecoration(
                              '6+ characters',
                              Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _showPassword = !_showPassword,
                                ),
                                icon: Icon(
                                  _showPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                              ),
                            ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 48,
                        child: FilledButton(
                          onPressed: _busy ? null : _submitAuth,
                          child: Text(
                            _registerMode ? 'Create account' : 'Sign in',
                          ),
                        ),
                      ),
                      const Divider(height: 28),
                      Text(
                        _registerMode
                            ? 'Already registered?'
                            : 'New to Paw & Pal?',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 48,
                        child: FilledButton(
                          onPressed: () =>
                              setState(() => _registerMode = !_registerMode),
                          style: FilledButton.styleFrom(
                            backgroundColor: mint,
                            foregroundColor: forest,
                          ),
                          child: Text(
                            _registerMode ? 'Sign in' : 'Create an account',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sign in with your Paw & Pal account.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _showAuth = false;
                  _tab = 0;
                }),
                child: const Text('Continue as guest'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _authDecoration(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xFFF0F1EF),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: line),
        ),
      );

  void _openSavedPets() {
    if (_db.auth.currentUser == null) {
      _openLogin();
      return;
    }
    final saved = _listings
        .where((pet) => _favorites.contains(pet.id))
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Saved pets')),
          body: saved.isEmpty
              ? const _EmptyState(text: 'No saved pets yet.')
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [for (final pet in saved) _petListingCard(pet)],
                ),
        ),
      ),
    );
  }

  Future<void> _openOrders() async {
    final user = _db.auth.currentUser;
    if (user == null) {
      _openLogin();
      return;
    }
    final orders = _db
        .from('orders')
        .select('order_no,status,total,created_at')
        .eq('buyer_id', user.id)
        .order('created_at', ascending: false);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Orders & supplies')),
          body: FutureBuilder<List<Map<String, dynamic>>>(
            future: orders,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError) {
                return const _EmptyState(text: 'Could not load your orders.');
              }
              final rows = snapshot.data ?? [];
              if (rows.isEmpty) {
                return const _EmptyState(text: 'Your orders will appear here.');
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final row in rows)
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.receipt_long_outlined),
                        ),
                        title: Text(row['order_no'] as String? ?? 'Order'),
                        subtitle: Text(row['status'] as String? ?? ''),
                        trailing: Text('₹${row['total'] ?? ''}'),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _profileLink(IconData icon, String title, VoidCallback onTap) =>
      ListTile(
        leading: Icon(icon, color: _ink(context)),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );

  Widget _accountRow(String label, String value, {bool last = false}) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: _softInk(context), fontSize: 14),
              ),
            ),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
      if (!last) const Divider(height: 1),
    ],
  );

  void _editProfile() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.viewInsetsOf(sheet).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: ProfileDetails(client: _db, onSaved: _loadHomeCity),
      ),
    ),
  );

  Widget _accountPage() {
    final user = _db.auth.currentUser;
    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_circle_outlined,
                color: _ink(context),
                size: 64,
              ),
              const SizedBox(height: 12),
              const Text(
                'Your Paw & Pal profile',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _openLogin,
                child: const Text('Sign in or create account'),
              ),
            ],
          ),
        ),
      );
    }
    final name = (_displayName ?? user.email ?? 'Pet parent').trim();
    final initials = name
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Account',
          style: TextStyle(
            fontFamily: 'RedHatText',
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: _ink(context),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: mint,
                  foregroundColor: forest,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          _tag(
                            _signedInRole == 'seller' ? 'Seller' : 'Pet Parent',
                            mint,
                          ),
                        ],
                      ),
                      Text(
                        user.email ?? '',
                        style: TextStyle(
                          color: _softInk(context),
                          fontSize: 14,
                        ),
                      ),
                      if ((_homeCity ?? '').isNotEmpty)
                        Text(
                          _homeCity!,
                          style: TextStyle(
                            color: _softInk(context),
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text(
                  'Account details',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: TextButton(
                  onPressed: _editProfile,
                  child: const Text('Edit'),
                ),
              ),
              const Divider(height: 1),
              _accountRow('Full name', name),
              _accountRow('Email', user.email ?? '—'),
              _accountRow(
                'Phone',
                _homePhone?.isNotEmpty == true ? _homePhone! : '—',
              ),
              _accountRow(
                'Location',
                _homeCity?.isNotEmpty == true ? _homeCity! : '—',
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _profileLink(Icons.favorite_border, 'Saved pets', _openSavedPets),
              const Divider(height: 1),
              _profileLink(
                Icons.receipt_long_outlined,
                'Orders & supplies',
                _openOrders,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.language, color: _ink(context)),
                title: const Text('Language'),
                trailing: const _LanguageSwitch(),
              ),
            ],
          ),
        ),
        if (_signedInRole == 'seller') ...[
          const SizedBox(height: 12),
          Card(
            child: _profileLink(
              Icons.storefront_outlined,
              'Switch to selling',
              _openSellerEntry,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('User account'),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _signOut,
                    style: FilledButton.styleFrom(
                      backgroundColor: mint,
                      foregroundColor: forest,
                    ),
                    child: const Text('Sign out'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFA53C10),
                      backgroundColor: const Color(0xFFFFEBE4),
                      side: const BorderSide(color: Color(0xFFE7B7A6)),
                    ),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (dialog) => AlertDialog(
                        title: const Text('Delete account'),
                        content: const Text(
                          'Account deletion is not available in this version. No data has been deleted.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialog),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                    child: const Text('Delete account'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Larger text'),
                value: PawPalApp._of(context)._largeText,
                onChanged: (v) => PawPalApp._of(context).setLargeText(v),
              ),
              SwitchListTile(
                title: const Text('Dark mode'),
                value: PawPalApp._of(context)._darkMode,
                onChanged: (v) => PawPalApp._of(context).setDarkMode(v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _shopPage() {
    final filtered = _products
        .where(
          (product) =>
              (_productCategory == 'All' ||
                  product.category == _productCategory) &&
              product.name.toLowerCase().contains(_search.toLowerCase()),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      children: [
        _catalogNotice(),
        Text('Pet store', style: TextStyle(color: _softInk(context))),
        Text(
          'Shop essentials',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: _ink(context),
          ),
        ),
        const SizedBox(height: 14),
        _subscriptionCard(),
        const SizedBox(height: 12),
        _searchField('Search food, litter, toys'),
        const SizedBox(height: 12),
        _choiceChips(
          ['All', 'Food', 'Treats', 'Litter', 'Toys', 'Beds', 'Health'],
          _productCategory,
          (value) => setState(() => _productCategory = value),
        ),
        const SizedBox(height: 4),
        if (filtered.isEmpty && !_catalogLoading && _catalogError == null)
          const _EmptyState(text: 'No products match yet.'),
        for (final product in filtered) _productTile(product),
      ],
    );
  }

  Widget _productImage(Product product, double size) {
    Widget fallback() => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _tint(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(product.icon, color: _ink(context), size: size * .42),
    );
    if (product.image.isEmpty) return fallback();
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        product.image,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      ),
    );
  }

  void _changeCart(int key, int delta) => setState(() {
    final next = (_cart[key] ?? 0) + delta;
    if (next <= 0) {
      _cart.remove(key);
    } else {
      _cart[key] = next;
    }
  });

  Widget _cartPage() {
    final entries = _cart.entries
        .where((e) => e.key >= 0 && e.key < _products.length)
        .toList();
    final subtotal = entries.fold<int>(
      0,
      (sum, e) => sum + _price(_products[e.key]) * e.value,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your cart',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: _ink(context),
                    ),
                  ),
                  Text(
                    entries.isEmpty
                        ? 'No items yet'
                        : '$_cartCount items in your cart',
                    style: TextStyle(color: _softInk(context)),
                  ),
                ],
              ),
            ),
            if (entries.isNotEmpty)
              TextButton(
                onPressed: () => setState(_cart.clear),
                child: const Text('Clear'),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (entries.isEmpty) ...[
          _EmptyState(
            text:
                'Your cart is empty. Explore pet food, toys and essentials for your companion.',
          ),
          FilledButton.icon(
            onPressed: () => _go(6),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Explore shop'),
          ),
        ] else ...[
          for (final entry in entries)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _productImage(_products[entry.key], 72),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _products[entry.key].name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            _products[entry.key].category,
                            style: TextStyle(
                              color: _softInk(context),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '₹${_price(_products[entry.key])}',
                            style: TextStyle(
                              color: _ink(context),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Remove one',
                                onPressed: () => _changeCart(entry.key, -1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(entry.value.toString()),
                              IconButton(
                                tooltip: 'Add one',
                                onPressed: () => _changeCart(entry.key, 1),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Subtotal')),
                      Text('₹$subtotal'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(child: Text('Delivery')),
                      Text(
                        'At checkout',
                        style: TextStyle(color: _softInk(context)),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Items total',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        '₹$subtotal',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _ink(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _message('Checkout is not connected yet.'),
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Proceed to checkout'),
          ),
        ],
      ],
    );
  }

  Widget _healthPage() => BuyerHealthPage(client: _db, embedded: true);

  Widget _carePage() => ListView(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
    children: [
      Text(
        'Verified local providers',
        style: TextStyle(color: _softInk(context)),
      ),
      Text(
        'Care services',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: _ink(context),
        ),
      ),
      const SizedBox(height: 12),
      for (final service in careData)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: _tint(context),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(service.$4, color: _ink(context)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        service.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(service.$2, style: TextStyle(color: _softInk(context))),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        service.$3,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    FilledButton(
                      onPressed: () => _bookService(service.$1),
                      child: const Text('Book now'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      Card(
        child: ListTile(
          leading: Icon(Icons.notifications_active, color: _ink(context)),
          title: Text('Vaccine reminders'),
          subtitle: Text('We remind you before a booster is due.'),
        ),
      ),
    ],
  );

  Widget _searchField(String hint) => TextFormField(
    key: ValueKey(hint),
    initialValue: _search,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: _outline(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: _outline(context)),
      ),
    ),
    onChanged: (value) => setState(() => _search = value),
    onFieldSubmitted: (value) {
      if (_tab == 0) {
        _go(1);
        setState(() => _search = value.trim());
      }
    },
  );

  Widget _sectionTitle(String title, {VoidCallback? onTap}) => Row(
    children: [
      Expanded(
        child: Text(
          _tr(context, title),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: _ink(context),
          ),
        ),
      ),
      if (onTap != null)
        TextButton(onPressed: onTap, child: const Text('See all')),
    ],
  );

  Widget _quickAction(IconData icon, String title, VoidCallback action) =>
      Expanded(
        child: InkWell(
          onTap: action,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: title == 'Adopt' ? const Color(0xFFFFF1C2) : mint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: _ink(context)),
              ),
              const SizedBox(height: 7),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _choiceChips(
    List<String> options,
    String selected,
    ValueChanged<String> onSelected,
  ) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final value in options)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(value),
              selected: value == selected,
              onSelected: (_) => onSelected(value),
              selectedColor: forest,
              labelStyle: TextStyle(
                color: value == selected ? Colors.white : forest,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    ),
  );

  Widget _petListingCard(PetListing pet) {
    final saved = pet.id != null && _favorites.contains(pet.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(top: 12),
      child: InkWell(
        onTap: () => _showPet(pet),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _PetAvatar(
                  url: pet.photo,
                  size: 184,
                  radius: 0,
                  width: double.infinity,
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _tag(
                    pet.verified ? '✓ Verified seller' : 'Seller',
                    pet.verified ? mint : Colors.white,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: _tag(pet.kind, Colors.white),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          pet.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: saved ? 'Remove saved pet' : 'Save pet',
                        onPressed: () => _toggleFavorite(pet),
                        icon: Icon(
                          saved ? Icons.favorite : Icons.favorite_border,
                          color: coral,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${pet.breed} · ${pet.age}',
                    style: TextStyle(color: _softInk(context)),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    [
                      pet.area,
                      pet.seller,
                    ].where((v) => v.isNotEmpty).join(' · '),
                    style: TextStyle(color: _softInk(context), fontSize: 13),
                  ),
                  if (pet.vaccinated || pet.hasPedigree) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        if (pet.vaccinated) _tag('Vaccinated', mint),
                        if (pet.hasPedigree) _tag('Pedigree papers', mint),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          pet.price,
                          style: TextStyle(
                            color: _ink(context),
                            fontWeight: FontWeight.w800,
                            fontSize: 21,
                          ),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => _startChat(pet, fromSheet: false),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: Text(
                          pet.kind == 'Adopt' ? 'Inquire' : 'Message',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text, Color color) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: forest,
        ),
      ),
    ),
  );

  Widget _sellerTile(
    (String, String, String, String) seller, {
    bool large = false,
  }) => Card(
    margin: const EdgeInsets.only(top: 10),
    child: ListTile(
      contentPadding: EdgeInsets.all(large ? 14 : 10),
      leading: CircleAvatar(
        radius: large ? 27 : 22,
        backgroundColor: mint,
        child: Text(
          seller.$1.substring(0, 1),
          style: TextStyle(color: _ink(context), fontWeight: FontWeight.w800),
        ),
      ),
      title: Text(
        seller.$1,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${seller.$2} · ${seller.$3}\n★ ${seller.$4} · Verified',
        maxLines: 2,
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        final id = _sellerIds[seller.$1];
        if (id != null) _openStorefront(id);
      },
    ),
  );

  Widget _subscriptionCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: sun.withValues(alpha: .35),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.replay, color: _ink(context)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subscribe & save 10%',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  'On food and litter',
                  style: TextStyle(color: _softInk(context), fontSize: 13),
                ),
              ],
            ),
          ),
          Switch(
            value: _subscribe,
            activeTrackColor: leaf,
            onChanged: (value) => setState(() => _subscribe = value),
          ),
        ],
      ),
    ),
  );

  Widget _productTile(Product product) => Card(
    margin: const EdgeInsets.only(top: 10),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: product.color.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(product.icon, color: product.color, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.category,
                  style: TextStyle(color: _softInk(context), fontSize: 12),
                ),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${_price(product)}${_subscribe && product.subscribable ? ' · subscribed' : ''}',
                  style: TextStyle(
                    color: _ink(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: () {
              setState(
                () => _cart[_products.indexOf(product)] =
                    (_cart[_products.indexOf(product)] ?? 0) + 1,
              );
              _message('Added to cart');
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    ),
  );

  void _showPet(PetListing pet) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: _PetAvatar(
                  url: pet.photo,
                  size: 220,
                  radius: 0,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                pet.kind.toUpperCase(),
                style: TextStyle(
                  color: _accent(context),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              Text(
                pet.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 25,
                ),
              ),
              Text(
                '${pet.breed} · ${pet.age} · ${pet.area}',
                style: TextStyle(color: _softInk(context)),
              ),
              const SizedBox(height: 8),
              Text(
                pet.price,
                style: TextStyle(
                  color: _ink(context),
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              if (pet.id != null)
                TextButton.icon(
                  onPressed: () => _shareListing(pet),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share on WhatsApp'),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: mint,
                  child: Icon(Icons.storefront, color: _ink(context)),
                ),
                title: Text(pet.seller),
                subtitle: Text(pet.area),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _requestListing(pet),
                  child: Text(
                    pet.kind == 'Adopt'
                        ? 'Request to adopt'
                        : pet.kind == 'Mating'
                        ? 'Ask about match'
                        : 'Reserve',
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _startChat(pet),
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text('Message ${pet.seller}'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCart() => _go(3);

  void _bookService(String service) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                service,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Request a local service booking',
                style: TextStyle(color: _softInk(context)),
              ),
              const SizedBox(height: 14),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Your name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              const TextField(
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _message('Booking request sent (demo)');
                  },
                  child: const Text('Send request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PetAvatar extends StatelessWidget {
  const _PetAvatar({
    required this.url,
    required this.size,
    required this.radius,
    this.width,
  });

  final String url;
  final double size;
  final double radius;
  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width ?? size,
    height: size,
    child: Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: _tint(context),
        alignment: Alignment.center,
        child: Icon(Icons.pets, size: 38, color: _ink(context)),
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(36),
    child: Column(
      children: [
        Icon(Icons.search_off, color: _softInk(context), size: 40),
        const SizedBox(height: 8),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: _softInk(context)),
        ),
      ],
    ),
  );
}

class _NotificationsPage extends StatefulWidget {
  const _NotificationsPage({required this.client});
  final SupabaseClient client;

  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<_NotificationsPage> {
  late Future<List<Map<String, dynamic>>> _items = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final id = widget.client.auth.currentUser?.id;
    if (id == null) return [];
    return await widget.client
        .from('notifications')
        .select()
        .eq('user_id', id)
        .order('created_at', ascending: false)
        .limit(100);
  }

  void _refresh() => setState(() => _items = _load());

  Future<void> _read(String id) async {
    try {
      await widget.client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', id);
      if (mounted) _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update notification.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notifications')),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _items,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return _RetryMessage(
            message: 'Could not load notifications.',
            onRetry: _refresh,
          );
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const _EmptyState(
            text:
                'No notifications yet. Enquiry, order and reminder updates will appear here.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            _refresh();
            await _items;
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in items)
                Card(
                  child: ListTile(
                    leading: Icon(
                      item['is_read'] == true
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                      color: _accent(context),
                    ),
                    title: Text(item['title'] as String? ?? 'Update'),
                    subtitle: Text(item['body'] as String? ?? ''),
                    onTap: item['is_read'] == true
                        ? null
                        : () => _read(item['id'] as String),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _RetryMessage extends StatelessWidget {
  const _RetryMessage({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}

class _SavedSearchesPage extends StatefulWidget {
  const _SavedSearchesPage({required this.client, required this.initialSearch});
  final SupabaseClient client;
  final String initialSearch;

  @override
  State<_SavedSearchesPage> createState() => _SavedSearchesPageState();
}

class _SavedSearchesPageState extends State<_SavedSearchesPage> {
  late Future<List<Map<String, dynamic>>> _items = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final id = widget.client.auth.currentUser?.id;
    if (id == null) return [];
    return await widget.client
        .from('wishlist_alerts')
        .select(
          'id,city,max_price,purpose,is_active,pet_categories(name),breeds(name)',
        )
        .eq('user_id', id)
        .order('created_at', ascending: false);
  }

  void _refresh() => setState(() => _items = _load());

  Future<void> _add() async {
    final user = widget.client.auth.currentUser;
    if (user == null) return;
    final form = await showDialog<_SearchDetails>(
      context: context,
      builder: (_) => _SearchDialog(initialBreed: widget.initialSearch),
    );
    if (form == null || !mounted) return;
    try {
      int? categoryId;
      int? breedId;
      if (form.category != null) {
        final category = await widget.client
            .from('pet_categories')
            .select('id')
            .eq('name', form.category!)
            .maybeSingle();
        categoryId = category?['id'] as int?;
      }
      if (form.breed.isNotEmpty) {
        var query = widget.client
            .from('breeds')
            .select('id')
            .ilike('name', form.breed);
        if (categoryId != null) query = query.eq('category_id', categoryId);
        final breed = await query.limit(1).maybeSingle();
        if (breed == null) throw const FormatException('Breed not found');
        breedId = breed['id'] as int?;
      }
      await widget.client.from('wishlist_alerts').insert({
        'user_id': user.id,
        'category_id': categoryId,
        'breed_id': breedId,
        'city': form.city.isEmpty ? null : form.city,
        'max_price': form.maxPrice,
        'purpose': form.purpose,
      });
      if (mounted) _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save search. Check the breed name and try again.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _delete(String id) async {
    try {
      await widget.client.from('wishlist_alerts').delete().eq('id', id);
      if (mounted) _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete search.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved searches')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _add,
      icon: const Icon(Icons.add),
      label: const Text('Save search'),
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _items,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return _RetryMessage(
            message: 'Could not load saved searches.',
            onRetry: _refresh,
          );
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const _EmptyState(
            text: 'Save a breed, city or budget to keep your search handy.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            for (final item in items)
              Card(
                child: ListTile(
                  title: Text(
                    [
                          if (item['breeds'] is Map) item['breeds']['name'],
                          if (item['pet_categories'] is Map)
                            item['pet_categories']['name'],
                          if (item['city'] != null) item['city'],
                        ].whereType<String>().join(' · ').isEmpty
                        ? 'Pet search'
                        : [
                            if (item['breeds'] is Map) item['breeds']['name'],
                            if (item['pet_categories'] is Map)
                              item['pet_categories']['name'],
                            if (item['city'] != null) item['city'],
                          ].whereType<String>().join(' · '),
                  ),
                  subtitle: Text(
                    item['max_price'] == null
                        ? 'Any budget'
                        : 'Under ₹${item['max_price']}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Delete search',
                    onPressed: () => _delete(item['id'] as String),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _SearchDetails {
  const _SearchDetails(
    this.category,
    this.breed,
    this.city,
    this.maxPrice,
    this.purpose,
  );
  final String? category;
  final String breed;
  final String city;
  final num? maxPrice;
  final String? purpose;
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.initialBreed});
  final String initialBreed;

  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  late final _breed = TextEditingController(text: widget.initialBreed);
  final _city = TextEditingController();
  final _price = TextEditingController();
  String? _category;
  String? _purpose;

  @override
  void dispose() {
    _breed.dispose();
    _city.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Save a search'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              'Dog',
              'Cat',
              'Bird',
              'Fish',
              'Rabbit',
              'Hamster',
              'Other',
            ].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
            onChanged: (value) => setState(() => _category = value),
          ),
          TextField(
            controller: _breed,
            decoration: const InputDecoration(labelText: 'Breed (optional)'),
          ),
          TextField(
            controller: _city,
            decoration: const InputDecoration(labelText: 'City (optional)'),
          ),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Maximum price (₹)'),
          ),
          DropdownButtonFormField<String>(
            initialValue: _purpose,
            decoration: const InputDecoration(labelText: 'Purpose'),
            items: const [
              DropdownMenuItem(value: 'sale', child: Text('Sale')),
              DropdownMenuItem(value: 'adoption', child: Text('Adoption')),
              DropdownMenuItem(value: 'mating', child: Text('Mating')),
            ],
            onChanged: (value) => setState(() => _purpose = value),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final price = _price.text.trim().isEmpty
              ? null
              : num.tryParse(_price.text.trim());
          if (_price.text.trim().isNotEmpty && (price == null || price < 0)) {
            return;
          }
          Navigator.pop(
            context,
            _SearchDetails(
              _category,
              _breed.text.trim(),
              _city.text.trim(),
              price,
              _purpose,
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}
