// lib/viewmodels/owner_view_model.dart

import 'dart:async';
import 'package:stacked/stacked.dart';
import 'package:flutter/material.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/booking_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/models/item_model.dart';
import '../data/models/booking_model.dart';
import '../data/models/app_notification_model.dart';
import '../data/models/user_model.dart';
import '../core/constants/app_constants.dart';
import '../core/services/location_service.dart';

class OwnerViewModel extends BaseViewModel {
  final ItemRepository _itemRepository = ItemRepository();
  final BookingRepository _bookingRepository = BookingRepository();
  final NotificationRepository _notifRepo = NotificationRepository();

  UserModel? _owner;
  List<ItemModel> _items = [];
  List<BookingModel> _bookings = [];
  Map<String, dynamic> _stats = {};
  List<AppNotificationModel> _notifications = [];

  StreamSubscription<List<ItemModel>>? _itemsSub;
  StreamSubscription<List<BookingModel>>? _bookingsSub;
  StreamSubscription<List<AppNotificationModel>>? _notifSub;

  List<AppNotificationModel> get notifications => _notifications;
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  UserModel? get owner => _owner;
  List<ItemModel> get items => _items;
  List<BookingModel> get bookings => _bookings;
  Map<String, dynamic> get stats => _stats;

  // ── Item form controllers ─────────────────────────────────────────────────
  final itemNameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();
  final deliveryChargeController = TextEditingController();
  final specLabelController = TextEditingController();
  final specUnitController = TextEditingController();
  final specOptionController = TextEditingController(); // for adding individual options
  late final TextEditingController itemCityController;

  String _selectedCategoryId = 'tent';
  String _selectedCategory = 'Tent / शामियाना';
  String _selectedSubcategory = '';
  String _selectedUnit = 'per piece';

  // Spec fields
  String _specType = 'none'; // 'none' | 'size' | 'weight' | 'volume' | 'custom'
  List<String> _specOptions = [];
  bool _deliveryAvailable = false;

  String get selectedCategoryId => _selectedCategoryId;
  String get selectedCategory => _selectedCategory;
  String get selectedSubcategory => _selectedSubcategory;
  String get selectedUnit => _selectedUnit;
  String get specType => _specType;
  List<String> get specOptions => List.unmodifiable(_specOptions);
  bool get deliveryAvailable => _deliveryAvailable;

  // ── Location ──────────────────────────────────────────────────────────────
  bool _locationLoading = false;
  bool get locationLoading => _locationLoading;

  // ── Messages ──────────────────────────────────────────────────────────────
  String? _errorMessage;
  String? _successMessage;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // ─────────────────────────────────────────────────────────────────────────
  void init(UserModel owner) {
    _owner = owner;
    itemCityController = TextEditingController(text: owner.city);
    _listenToItems();
    _listenToBookings();
    _listenToNotifications(owner.uid);
    _loadStats();
  }

  void _listenToItems() {
    _itemsSub?.cancel();
    _itemsSub =
        _itemRepository.getOwnerItemsStream(_owner!.uid).listen((items) {
      _items = items;
      notifyListeners();
    });
  }

  void _listenToBookings() {
    _bookingsSub?.cancel();
    _bookingsSub = _bookingRepository
        .getOwnerBookingsStream(_owner!.uid)
        .listen((bookings) {
      _bookings = bookings;
      notifyListeners();
    });
  }

  void _listenToNotifications(String uid) {
    _notifSub?.cancel();
    _notifSub = _notifRepo.getNotificationsStream(uid).listen((notifs) {
      _notifications = notifs;
      notifyListeners();
    });
  }

  Future<void> markNotificationsRead() =>
      _notifRepo.markAllRead(_owner!.uid);

  Future<void> _loadStats() async {
    _stats = await _bookingRepository.getOwnerStats(_owner!.uid);
    notifyListeners();
  }

  // ── Location fetch for item ───────────────────────────────────────────────
  /// Fetches GPS coordinates and reverse-geocodes to fill the city field.
  Future<void> fetchItemLocation() async {
    _locationLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final address = await LocationService.getCurrentAddress();
      if (address != null && address['city']!.isNotEmpty) {
        itemCityController.text = address['city']!;
      } else {
        _errorMessage = 'Could not detect location. Please enter city manually.';
      }
    } catch (_) {
      _errorMessage = 'Location error. Please enter city manually.';
    } finally {
      _locationLoading = false;
      notifyListeners();
    }
  }

  // ── Category / subcategory ────────────────────────────────────────────────
  void setCategory(String categoryId, String categoryName) {
    _selectedCategoryId = categoryId;
    _selectedCategory = categoryName;
    final cat = AppConstants.itemCategories
        .firstWhere((c) => c['id'] == categoryId, orElse: () => {});
    if (cat.isNotEmpty) {
      _selectedUnit = cat['unit'] ?? 'per piece';
      final subs = cat['subcategories'] as List<String>? ?? [];
      _selectedSubcategory = subs.isNotEmpty ? subs.first : '';
    }
    notifyListeners();
  }

  void setSubcategory(String sub) {
    _selectedSubcategory = sub;
    notifyListeners();
  }

  // ── Spec / Delivery ───────────────────────────────────────────────────────
  void setSpecType(String type) {
    _specType = type;
    _specOptions = [];
    specLabelController.clear();
    specUnitController.clear();
    // Pre-fill label/unit hints based on type
    if (type == 'size') {
      specLabelController.text = 'Size';
      specUnitController.text = 'ft';
    } else if (type == 'weight') {
      specLabelController.text = 'Weight';
      specUnitController.text = 'kg';
    } else if (type == 'volume') {
      specLabelController.text = 'Capacity';
      specUnitController.text = 'litre';
    }
    notifyListeners();
  }

  void addSpecOption() {
    final opt = specOptionController.text.trim();
    if (opt.isNotEmpty && !_specOptions.contains(opt)) {
      _specOptions = [..._specOptions, opt];
      specOptionController.clear();
      notifyListeners();
    }
  }

  void removeSpecOption(String opt) {
    _specOptions = _specOptions.where((o) => o != opt).toList();
    notifyListeners();
  }

  void setDeliveryAvailable(bool val) {
    _deliveryAvailable = val;
    if (!val) deliveryChargeController.clear();
    notifyListeners();
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────
  Future<bool> addItem() async {
    final cityText = itemCityController.text.trim();
    if (itemNameController.text.isEmpty ||
        priceController.text.isEmpty ||
        quantityController.text.isEmpty ||
        cityText.isEmpty) {
      _errorMessage = 'Please fill in all required fields including city';
      notifyListeners();
      return false;
    }

    setBusy(true);
    _errorMessage = null;

    try {
      final qty = int.parse(quantityController.text.trim());
      final item = ItemModel(
        id: '',
        ownerId: _owner!.uid,
        ownerName: _owner!.name,
        ownerPhone: _owner!.phone,
        name: itemNameController.text.trim(),
        category: _selectedCategory,
        categoryId: _selectedCategoryId,
        subcategory: _selectedSubcategory,
        description: descriptionController.text.trim(),
        pricePerDay: double.parse(priceController.text.trim()),
        availableQuantity: qty,
        totalQuantity: qty,
        unit: _selectedUnit,
        city: cityText,
        specType: _specType,
        specLabel: specLabelController.text.trim(),
        specUnit: specUnitController.text.trim(),
        specOptions: List<String>.from(_specOptions),
        deliveryAvailable: _deliveryAvailable,
        deliveryCharge: _deliveryAvailable && deliveryChargeController.text.isNotEmpty
            ? double.tryParse(deliveryChargeController.text.trim()) ?? 0
            : 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _itemRepository.addItem(item);
      _successMessage = 'Item added successfully!';
      clearForm();
      setBusy(false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add item: $e';
      setBusy(false);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateItem(ItemModel item) async {
    setBusy(true);
    try {
      await _itemRepository.updateItem(item);
      _successMessage = 'Item updated!';
      setBusy(false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update: $e';
      setBusy(false);
      notifyListeners();
      return false;
    }
  }

  // Builds an updated ItemModel from current form state and saves it.
  Future<bool> updateItemFromForm(ItemModel original) async {
    final cityText = itemCityController.text.trim();
    if (itemNameController.text.isEmpty ||
        priceController.text.isEmpty ||
        quantityController.text.isEmpty ||
        cityText.isEmpty) {
      _errorMessage = 'Please fill in all required fields including city';
      notifyListeners();
      return false;
    }

    setBusy(true);
    _errorMessage = null;

    try {
      final newQty = int.parse(quantityController.text.trim());
      final updated = ItemModel(
        id: original.id,
        ownerId: original.ownerId,
        ownerName: original.ownerName,
        ownerPhone: original.ownerPhone,
        name: itemNameController.text.trim(),
        category: _selectedCategory,
        categoryId: _selectedCategoryId,
        subcategory: _selectedSubcategory,
        description: descriptionController.text.trim(),
        pricePerDay: double.parse(priceController.text.trim()),
        availableQuantity: newQty,
        totalQuantity: newQty,
        unit: _selectedUnit,
        city: cityText,
        isActive: original.isActive,
        specType: _specType,
        specLabel: specLabelController.text.trim(),
        specUnit: specUnitController.text.trim(),
        specOptions: List<String>.from(_specOptions),
        deliveryAvailable: _deliveryAvailable,
        deliveryCharge: _deliveryAvailable && deliveryChargeController.text.isNotEmpty
            ? double.tryParse(deliveryChargeController.text.trim()) ?? 0
            : 0,
        createdAt: original.createdAt,
        updatedAt: DateTime.now(),
      );
      await _itemRepository.updateItem(updated);
      _successMessage = 'Item updated successfully!';
      clearForm();
      setBusy(false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update item: $e';
      setBusy(false);
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleItemStatus(ItemModel item) async {
    try {
      if (item.isActive) {
        await _itemRepository.deactivateItem(item.id);
      } else {
        await _itemRepository.activateItem(item.id);
      }
    } catch (e) {
      _errorMessage = 'Failed to update status: $e';
      notifyListeners();
    }
  }

  // Returns true if the item has any pending or confirmed bookings.
  bool hasActiveBookings(String itemId) {
    return _bookings.any((b) =>
        b.itemId == itemId &&
        (b.status == AppConstants.bookingPending ||
            b.status == AppConstants.bookingConfirmed));
  }

  Future<bool> deleteItem(String itemId) async {
    try {
      await _itemRepository.deleteItem(itemId);
      _successMessage = 'Item deleted successfully';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete item: $e';
      notifyListeners();
      return false;
    }
  }

  // ── Booking management (owner side) ──────────────────────────────────────
  Future<void> confirmBooking(String bookingId) async {
    await _bookingRepository.updateBookingStatus(
        bookingId, AppConstants.bookingConfirmed);
    await _loadStats();
  }

  Future<void> cancelBooking(String bookingId) async {
    await _bookingRepository.updateBookingStatus(
        bookingId, AppConstants.bookingCancelled);
    await _loadStats();
  }

  Future<void> completeBooking(String bookingId) async {
    await _bookingRepository.updateBookingStatus(
        bookingId, AppConstants.bookingCompleted);
    await _loadStats();
  }

  Stream<List<BookingModel>> getItemBookingsStream(String itemId) {
    return _bookingRepository.getItemBookingsStream(itemId);
  }

  List<BookingModel> get pendingBookings =>
      _bookings.where((b) => b.status == AppConstants.bookingPending).toList();

  List<BookingModel> get activeBookings => _bookings
      .where((b) => b.status == AppConstants.bookingConfirmed)
      .toList();

  // ── Form helpers ──────────────────────────────────────────────────────────
  void clearForm() {
    itemNameController.clear();
    descriptionController.clear();
    priceController.clear();
    quantityController.clear();
    itemCityController.text = _owner?.city ?? '';
    deliveryChargeController.clear();
    specLabelController.clear();
    specUnitController.clear();
    specOptionController.clear();
    _selectedCategoryId = 'tent';
    _selectedCategory = 'Tent / शामियाना';
    _selectedSubcategory = '';
    _selectedUnit = 'per piece';
    _specType = 'none';
    _specOptions = [];
    _deliveryAvailable = false;
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void populateForm(ItemModel item) {
    itemNameController.text = item.name;
    descriptionController.text = item.description;
    priceController.text = item.pricePerDay.toString();
    quantityController.text = item.totalQuantity.toString();
    itemCityController.text = item.city;
    _selectedCategoryId = item.categoryId;
    _selectedCategory = item.category;
    _selectedSubcategory = item.subcategory;
    _selectedUnit = item.unit;
    _specType = item.specType;
    specLabelController.text = item.specLabel;
    specUnitController.text = item.specUnit;
    _specOptions = List<String>.from(item.specOptions);
    _deliveryAvailable = item.deliveryAvailable;
    deliveryChargeController.text =
        item.deliveryCharge > 0 ? item.deliveryCharge.toStringAsFixed(0) : '';
    notifyListeners();
  }

  @override
  void dispose() {
    itemNameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    quantityController.dispose();
    itemCityController.dispose();
    deliveryChargeController.dispose();
    specLabelController.dispose();
    specUnitController.dispose();
    specOptionController.dispose();
    _itemsSub?.cancel();
    _bookingsSub?.cancel();
    _notifSub?.cancel();
    super.dispose();
  }
}
