import '../core/constants.dart';
import '../models/models.dart';

/// Single source of truth for Hotel Sourabh data.
/// Replace method bodies with REST/Firestore calls when scaling to a live backend.
class HotelRepository {
  const HotelRepository._();

  static const List<RoomType> rooms = [
    RoomType(
      id: 'deluxe',
      name: 'Deluxe Room',
      subtitle: 'Cozy comfort with queen bed',
      description:
          'Modern furnishings suited for solo guests, couples, or small families. '
          'Includes high-speed Wi-Fi, AC, flat-screen TV, electric kettle, work desk, '
          'and attached bathroom with hot & cold running water.',
      imageAsset: HotelConstants.imgDeluxe,
      bedType: 'Queen Bed',
      viewLabel: 'City / Courtyard',
      sizeLabel: 'Standard AC',
      maxAdults: 2,
      maxChildren: 1,
      roomOnlyPrice: 1800,
      mapPlanPrice: 3200,
      availableHint: 5,
      amenities: [
        'Air Conditioning',
        'Free Wi-Fi',
        'TV',
        'Work Desk',
        'Electric Kettle',
        'Hot & Cold Water',
        'Wardrobe',
        'Room Service',
      ],
    ),
    RoomType(
      id: 'executive',
      name: 'Executive Room',
      subtitle: 'Contemporary style overlooking lawn',
      description:
          'Warm tones and modern amenities designed for business and leisure stays. '
          'Features a king-size bed, dedicated work desk, garden views, AC, TV, '
          'and complimentary Wi-Fi.',
      imageAsset: HotelConstants.imgExecutive,
      bedType: 'King Bed',
      viewLabel: 'Garden View',
      sizeLabel: 'Executive AC',
      maxAdults: 2,
      maxChildren: 0,
      roomOnlyPrice: 2200,
      mapPlanPrice: 2500,
      availableHint: 4,
      amenities: [
        'Garden View',
        'Air Conditioning',
        'Free Wi-Fi',
        'TV',
        'Work Desk',
        'Bottled Water',
        'Laundry Service',
        'Power Backup',
      ],
    ),
    RoomType(
      id: 'superior',
      name: 'Superior Room',
      subtitle: 'Spacious 330 sq.ft garden-facing stay',
      description:
          'Our most generous room category offering extra seating space, king bed, '
          'scenic garden views, and upgraded comfort for relaxed family or executive stays.',
      imageAsset: HotelConstants.imgSuperior,
      bedType: 'King Bed',
      viewLabel: 'Garden View',
      sizeLabel: '330 sq.ft',
      maxAdults: 2,
      maxChildren: 0,
      roomOnlyPrice: 2880,
      mapPlanPrice: 5120,
      availableHint: 5,
      amenities: [
        '330 sq.ft Layout',
        'Garden View',
        'Seating Corner',
        'Air Conditioning',
        'Free Wi-Fi',
        'TV',
        'Work Desk',
        '24-hr Front Desk',
      ],
    ),
    RoomType(
      id: 'addon_family',
      name: 'Family / Add-on Rooms',
      subtitle: 'Group stays up to 4 guests',
      description:
          'Interconnected or extra-bed room arrangements tailored for families and '
          'groups visiting Hazur Sahib or attending banquet events. Call to confirm availability.',
      imageAsset: HotelConstants.imgSuperior,
      bedType: 'Flexible Bedding',
      viewLabel: 'Lawn / Building',
      sizeLabel: 'Group Option',
      maxAdults: 4,
      maxChildren: 2,
      roomOnlyPrice: 0,
      isEnquiryOnly: true,
      amenities: [
        'Extra Bed Option',
        'Air Conditioning',
        'Free Wi-Fi',
        'Luggage Storage',
        'Free Parking',
        'Room Service',
      ],
    ),
  ];

  /// Representative menu items — prices are indicative until confirmed by hotel staff.
  static const List<MenuItemModel> menuItems = [
    // Restaurant — Starters
    MenuItemModel(
      id: 'r1',
      name: 'Paneer Tikka',
      category: 'Starters',
      description: 'Char-grilled cottage cheese marinated in spiced yogurt.',
      indicativePrice: 260,
      section: MenuSection.restaurant,
      isVeg: true,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'r2',
      name: 'Veg Crispy',
      category: 'Starters',
      description: 'Wok-tossed seasonal vegetables in tangy chilli garlic glaze.',
      indicativePrice: 220,
      section: MenuSection.restaurant,
      isVeg: true,
    ),
    MenuItemModel(
      id: 'r3',
      name: 'Tandoori Chicken (Half)',
      category: 'Starters',
      description: 'Smoky clay-oven roasted chicken served with mint chutney.',
      indicativePrice: 310,
      section: MenuSection.restaurant,
      isVeg: false,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'r4',
      name: 'Chicken Manchurian Dry',
      category: 'Starters',
      description: 'Crisp chicken bites tossed in classic soy-ginger sauce.',
      indicativePrice: 290,
      section: MenuSection.restaurant,
      isVeg: false,
    ),

    // Restaurant — Mains
    MenuItemModel(
      id: 'r5',
      name: 'Paneer Butter Masala',
      category: 'Mains',
      description: 'Soft paneer simmered in rich tomato-cashew butter gravy.',
      indicativePrice: 270,
      section: MenuSection.restaurant,
      isVeg: true,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'r6',
      name: 'Dal Tadka',
      category: 'Mains',
      description: 'Yellow lentils tempered with ghee, cumin, garlic & chillies.',
      indicativePrice: 180,
      section: MenuSection.restaurant,
      isVeg: true,
    ),
    MenuItemModel(
      id: 'r7',
      name: 'Veg Kolhapuri',
      category: 'Mains',
      description: 'Fiery Maharashtrian mixed vegetable curry with roasted spices.',
      indicativePrice: 240,
      section: MenuSection.restaurant,
      isVeg: true,
    ),
    MenuItemModel(
      id: 'r8',
      name: 'Butter Chicken',
      category: 'Mains',
      description: 'Tandoori chicken cooked in velvety spiced makhani gravy.',
      indicativePrice: 340,
      section: MenuSection.restaurant,
      isVeg: false,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'r9',
      name: 'Mutton Handi (Half)',
      category: 'Mains',
      description: 'Slow-cooked Maharashtrian-style mutton in aromatic masala.',
      indicativePrice: 460,
      section: MenuSection.restaurant,
      isVeg: false,
    ),

    // Restaurant — Breads & Rice
    MenuItemModel(
      id: 'r10',
      name: 'Butter Garlic Naan',
      category: 'Breads & Rice',
      description: 'Fluffy clay-oven flatbread brushed with garlic butter.',
      indicativePrice: 65,
      section: MenuSection.restaurant,
      isVeg: true,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'r11',
      name: 'Tandoori Roti',
      category: 'Breads & Rice',
      description: 'Whole wheat flatbread baked fresh in the tandoor.',
      indicativePrice: 30,
      section: MenuSection.restaurant,
      isVeg: true,
    ),
    MenuItemModel(
      id: 'r12',
      name: 'Veg Dum Biryani',
      category: 'Breads & Rice',
      description: 'Fragrant basmati rice layered with vegetables and saffron.',
      indicativePrice: 240,
      section: MenuSection.restaurant,
      isVeg: true,
    ),
    MenuItemModel(
      id: 'r13',
      name: 'Chicken Dum Biryani',
      category: 'Breads & Rice',
      description: 'Spiced basmati rice slow-cooked with chicken and raita.',
      indicativePrice: 310,
      section: MenuSection.restaurant,
      isVeg: false,
      isPopular: true,
    ),

    // Bar & Beverages
    MenuItemModel(
      id: 'b1',
      name: 'Chilled Lager Pint',
      category: 'Beer',
      description: 'Crisp house-selection chilled beer (330 ml). Ask staff for brands.',
      indicativePrice: 190,
      section: MenuSection.bar,
      isVeg: true,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'b2',
      name: 'Strong Beer (650 ml)',
      category: 'Beer',
      description: 'Full bottle chilled strong beer. Multiple Indian labels available.',
      indicativePrice: 320,
      section: MenuSection.bar,
      isVeg: true,
    ),
    MenuItemModel(
      id: 'b3',
      name: 'Classic Whisky Peg (30 ml)',
      category: 'Spirits',
      description: 'Standard Indian or blended whisky served neat, on rocks, or with soda.',
      indicativePrice: 180,
      section: MenuSection.bar,
      isVeg: true,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'b4',
      name: 'Vodka / Gin Peg (30 ml)',
      category: 'Spirits',
      description: 'Served chilled with lime, tonic, or fresh juice mixer.',
      indicativePrice: 200,
      section: MenuSection.bar,
      isVeg: true,
    ),
    MenuItemModel(
      id: 'b5',
      name: 'Fresh Lime Soda',
      category: 'Mocktails & Soft',
      description: 'Sweet, salted, or mixed refreshing sparkling lime cooler.',
      indicativePrice: 80,
      section: MenuSection.bar,
      isVeg: true,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'b6',
      name: 'Virgin Mint Mojito',
      category: 'Mocktails & Soft',
      description: 'Muddled fresh mint, lime, fizz & crushed ice.',
      indicativePrice: 130,
      section: MenuSection.bar,
      isVeg: true,
    ),
    MenuItemModel(
      id: 'b7',
      name: 'Masala Peanut Chaat',
      category: 'Bar Bites',
      description: 'Roasted peanuts tossed with onion, tomato, lime & chaat spice.',
      indicativePrice: 110,
      section: MenuSection.bar,
      isVeg: true,
      isPopular: true,
    ),
    MenuItemModel(
      id: 'b8',
      name: 'Chicken Lollipop (6 pcs)',
      category: 'Bar Bites',
      description: 'Crispy spiced drumettes served with Schezwan dip.',
      indicativePrice: 290,
      section: MenuSection.bar,
      isVeg: false,
      isPopular: true,
    ),
  ];

  static const List<VenueSpace> venues = [
    VenueSpace(
      id: 'banquet',
      name: 'Banquet & Conference Hall',
      capacity: '50 – 250 guests',
      description:
          'Spacious indoor hall ideal for family functions, engagement ceremonies, '
          'birthday dinners, and corporate meetings with in-house catering.',
      imageAsset: HotelConstants.imgBanquet,
      idealFor: ['Weddings', 'Engagements', 'Corporate Meets', 'Birthdays'],
    ),
    VenueSpace(
      id: 'lawn',
      name: 'Garden Lawn & Sun Deck',
      capacity: 'Evening gatherings',
      description:
          'Open-air lawn seating and relaxing sun deck for casual celebrations, '
          'evening cocktails, and group dinners under warm ambient lighting.',
      imageAsset: HotelConstants.imgHero,
      idealFor: ['Receptions', 'Family Dinners', 'Group Gatherings'],
    ),
  ];

  static const List<NearbyPlace> nearbyPlaces = [
    NearbyPlace(
      name: 'Shri Mahadev Mandir',
      distance: '0.55 km',
      category: 'Temple',
    ),
    NearbyPlace(
      name: 'Vitthal Rukmini Mandir',
      distance: '1.0 km',
      category: 'Temple',
    ),
    NearbyPlace(
      name: 'Nanded Railway Station',
      distance: '5.1 km',
      category: 'Transit',
    ),
    NearbyPlace(
      name: 'Nanded Bus Stand',
      distance: '5.0 km',
      category: 'Transit',
    ),
    NearbyPlace(
      name: 'Shri Guru Gobind Singh Ji Airport',
      distance: '5.8 km',
      category: 'Airport',
    ),
    NearbyPlace(
      name: 'Takhat Sachkhand Hazur Sahib',
      distance: '6.6 km',
      category: 'Landmark',
    ),
    NearbyPlace(
      name: 'Gurudwara Langar Sahib',
      distance: '7.0 km',
      category: 'Landmark',
    ),
    NearbyPlace(
      name: 'Nanded Fort',
      distance: '8.3 km',
      category: 'Heritage',
    ),
  ];

  static const List<String> amenities = [
    'Free Parking',
    'Free Wi-Fi',
    'AC Rooms',
    '24-hr Front Desk',
    'In-House Restaurant',
    'Separate Bar',
    'Banquet Hall',
    'Garden Lawn',
    'Sun Deck',
    'Room Service',
    'Power Backup',
    'Laundry Service',
    'Luggage Storage',
    'Common Lounge',
  ];

  static const List<String> policies = [
    'Check-in: 12:00 PM  •  Check-out: 11:00 AM',
    'Accepted ID Proofs: Passport, Aadhaar, or Driving License (Govt. ID).',
    'Guests below 18 years of age are not permitted without guardian.',
    'Pets are not allowed on the property.',
    'Outside food is not permitted inside the hotel premises.',
    'Please confirm unmarried-couple / early check-in rules when booking.',
  ];
}
