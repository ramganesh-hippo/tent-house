// lib/data/models/item_model.dart

class ItemModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final String name;
  final String category; // from AppConstants.itemCategories
  final String categoryId;
  final String subcategory;
  final String description;
  final double pricePerDay;
  final int availableQuantity;
  final int totalQuantity;
  final String unit;
  final String city;
  final bool isActive;

  // Optional specifications (e.g. tent sizes, basin weights)
  final String specType;      // 'none' | 'size' | 'weight' | 'volume' | 'custom'
  final String specLabel;     // e.g. 'Size', 'Weight', 'Capacity'
  final String specUnit;      // e.g. 'ft', 'kg', 'litre'
  final List<String> specOptions; // e.g. ['10×20', '20×30', '30×40']

  // Optional delivery
  final bool deliveryAvailable;
  final double deliveryCharge; // flat fee per booking
  final DateTime createdAt;
  final DateTime updatedAt;

  ItemModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.name,
    required this.category,
    required this.categoryId,
    required this.subcategory,
    required this.description,
    required this.pricePerDay,
    required this.availableQuantity,
    required this.totalQuantity,
    required this.unit,
    required this.city,
    this.isActive = true,
    this.specType = 'none',
    this.specLabel = '',
    this.specUnit = '',
    this.specOptions = const [],
    this.deliveryAvailable = false,
    this.deliveryCharge = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ItemModel.fromMap(Map<String, dynamic> map, String id) {
    return ItemModel(
      id: id,
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      ownerPhone: map['ownerPhone'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      categoryId: map['categoryId'] ?? '',
      subcategory: map['subcategory'] ?? '',
      description: map['description'] ?? '',
      pricePerDay: (map['pricePerDay'] ?? 0).toDouble(),
      availableQuantity: map['availableQuantity'] ?? 0,
      totalQuantity: map['totalQuantity'] ?? 0,
      unit: map['unit'] ?? 'per piece',
      city: map['city'] ?? '',
      isActive: map['isActive'] ?? true,
      specType: map['specType'] ?? 'none',
      specLabel: map['specLabel'] ?? '',
      specUnit: map['specUnit'] ?? '',
      specOptions: (map['specOptions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      deliveryAvailable: map['deliveryAvailable'] ?? false,
      deliveryCharge: (map['deliveryCharge'] ?? 0).toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'name': name,
      'category': category,
      'categoryId': categoryId,
      'subcategory': subcategory,
      'description': description,
      'pricePerDay': pricePerDay,
      'availableQuantity': availableQuantity,
      'totalQuantity': totalQuantity,
      'unit': unit,
      'city': city,
      'isActive': isActive,
      'specType': specType,
      'specLabel': specLabel,
      'specUnit': specUnit,
      'specOptions': specOptions,
      'deliveryAvailable': deliveryAvailable,
      'deliveryCharge': deliveryCharge,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  ItemModel copyWith({
    String? name,
    String? description,
    double? pricePerDay,
    int? availableQuantity,
    int? totalQuantity,
    bool? isActive,
    String? specType,
    String? specLabel,
    String? specUnit,
    List<String>? specOptions,
    bool? deliveryAvailable,
    double? deliveryCharge,
  }) {
    return ItemModel(
      id: id,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      name: name ?? this.name,
      category: category,
      categoryId: categoryId,
      subcategory: subcategory,
      description: description ?? this.description,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      unit: unit,
      city: city,
      isActive: isActive ?? this.isActive,
      specType: specType ?? this.specType,
      specLabel: specLabel ?? this.specLabel,
      specUnit: specUnit ?? this.specUnit,
      specOptions: specOptions ?? this.specOptions,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
