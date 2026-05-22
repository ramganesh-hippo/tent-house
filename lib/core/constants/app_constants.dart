// lib/core/constants/app_constants.dart

class AppConstants {
  // App Info
  static const String appName = 'TentHouse Pro';
  static const String appTagline = 'भारत का #1 टेंट हाउस बुकिंग App';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String itemsCollection = 'items';
  static const String bookingsCollection = 'bookings';
  static const String ownersCollection = 'owners';

  // User Roles
  static const String roleOwner = 'owner';
  static const String roleUser = 'user';

  // Item Categories - Common Indian Tent House Items
  static const List<Map<String, dynamic>> itemCategories = [
    {
      'id': 'tent',
      'name': 'Tent / शामियाना',
      'icon': '⛺',
      'unit': 'per piece',
      'subcategories': ['Wedding Tent', 'Party Tent', 'Shamiyana', 'Canopy'],
    },
    {
      'id': 'chair',
      'name': 'Chair / कुर्सी',
      'icon': '🪑',
      'unit': 'per piece',
      'subcategories': [
        'Plastic Chair',
        'Banquet Chair',
        'Sofa Chair',
        'Folding Chair',
      ],
    },
    {
      'id': 'table',
      'name': 'Table / मेज़',
      'icon': '🪵',
      'unit': 'per piece',
      'subcategories': [
        'Dining Table',
        'Round Table',
        'Rectangular Table',
        'Buffet Table',
      ],
    },
    {
      'id': 'basin',
      'name': 'Basin / बेसिन',
      'icon': '🪣',
      'unit': 'per piece',
      'subcategories': ['Wash Basin', 'Steel Basin', 'Plastic Basin'],
    },
    {
      'id': 'rod',
      'name': 'Rod / रॉड',
      'icon': '📏',
      'unit': 'per piece',
      'subcategories': ['Curtain Rod', 'Iron Rod', 'Bamboo Rod', 'Steel Rod'],
    },
    {
      'id': 'light',
      'name': 'Light / रोशनी',
      'icon': '💡',
      'unit': 'per set',
      'subcategories': [
        'LED Lights',
        'Fancy Lights',
        'Tube Light',
        'Bulb String',
      ],
    },
    {
      'id': 'generator',
      'name': 'Generator / जनरेटर',
      'icon': '⚡',
      'unit': 'per day',
      'subcategories': ['5 KVA', '10 KVA', '15 KVA', '25 KVA'],
    },
    {
      'id': 'cooler',
      'name': 'Cooler / कूलर',
      'icon': '❄️',
      'unit': 'per piece',
      'subcategories': [
        'Desert Cooler',
        'Air Cooler',
        'Tower Cooler',
        'Window Cooler',
      ],
    },
    {
      'id': 'carpet',
      'name': 'Carpet / कालीन',
      'icon': '🔲',
      'unit': 'per sq.ft',
      'subcategories': ['Red Carpet', 'Shamiana Carpet', 'Floor Mat'],
    },
    {
      'id': 'crockery',
      'name': 'Crockery / बर्तन',
      'icon': '🍽️',
      'unit': 'per set',
      'subcategories': [
        'Dinner Set',
        'Steel Plates',
        'Glasses',
        'Serving Bowls',
      ],
    },
    {
      'id': 'sofa',
      'name': 'Sofa / सोफा',
      'icon': '🛋️',
      'unit': 'per piece',
      'subcategories': ['2 Seater', '3 Seater', 'Corner Sofa', 'Divan'],
    },
    {
      'id': 'stage',
      'name': 'Stage / स्टेज',
      'icon': '🎭',
      'unit': 'per setup',
      'subcategories': [
        'Wedding Stage',
        'Birthday Stage',
        'Mandap',
        'Reception Stage',
      ],
    },
    {
      'id': 'decoration',
      'name': 'Decoration / सजावट',
      'icon': '🌸',
      'unit': 'per set',
      'subcategories': [
        'Flower Decoration',
        'Balloon Decoration',
        'Ribbon Work',
        'Rangoli',
      ],
    },
    {
      'id': 'sound',
      'name': 'Sound System / साउंड',
      'icon': '🔊',
      'unit': 'per set',
      'subcategories': ['PA System', 'DJ Setup', 'Speaker Set', 'Microphone'],
    },
    {
      'id': 'other',
      'name': 'Other / अन्य',
      'icon': '📦',
      'unit': 'per piece',
      'subcategories': ['Custom'],
    },
  ];

  // Booking Status
  static const String bookingPending = 'pending';
  static const String bookingConfirmed = 'confirmed';
  static const String bookingCancelled = 'cancelled';
  static const String bookingCompleted = 'completed';

  // Shared Preferences Keys
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyIsLoggedIn = 'is_logged_in';
}
