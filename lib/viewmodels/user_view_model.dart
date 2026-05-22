// lib/viewmodels/user_view_model.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/booking_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/models/item_model.dart';
import '../data/models/booking_model.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/app_notification_model.dart';
import '../data/models/user_model.dart';
import '../core/constants/app_constants.dart';
import '../core/services/location_service.dart';

class UserViewModel extends BaseViewModel {
  final ItemRepository _itemRepository = ItemRepository();
  final BookingRepository _bookingRepository = BookingRepository();
  final NotificationRepository _notifRepo = NotificationRepository();

  UserModel? _user;
  List<ItemModel> _allItems = [];
  List<ItemModel> _filteredItems = [];
  List<BookingModel> _myBookings = [];
  Map<DateTime, int> _bookedDates = {};

  // Stream subscriptions — cancelled on dispose to prevent memory leaks.
  StreamSubscription<List<ItemModel>>? _itemsSub;
  StreamSubscription<List<BookingModel>>? _bookingsSub;
  StreamSubscription<Map<DateTime, int>>? _bookedDatesSub;
  StreamSubscription<List<AppNotificationModel>>? _notifSub;

  // ── Notifications ─────────────────────────────────────────────────────────
  List<AppNotificationModel> _notifications = [];
  List<AppNotificationModel> get notifications => _notifications;
  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;

  UserModel? get user => _user;
  List<ItemModel> get allItems => _allItems;
  List<ItemModel> get filteredItems => _filteredItems;
  List<BookingModel> get myBookings => _myBookings;
  Map<DateTime, int> get bookedDates => _bookedDates;

  // ── Search / filter ──────────────────────────────────────────────────────
  String _searchQuery = '';
  String _selectedCategoryId = '';
  String get searchQuery => _searchQuery;
  String get selectedCategoryId => _selectedCategoryId;

  // ── Location ─────────────────────────────────────────────────────────────
  // City used for filtering Firestore results. Starts from the user profile,
  // then auto-updated from GPS. Null means "show all cities".
  String? _filterCity;
  bool _locationLoading = false;
  String? get filterCity => _filterCity;
  bool get locationLoading => _locationLoading;

  // ── Messages ─────────────────────────────────────────────────────────────
  String? _errorMessage;
  String? _successMessage;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // ── Booking state ─────────────────────────────────────────────────────────
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  TimeOfDay _selectedStartTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _selectedEndTime = const TimeOfDay(hour: 18, minute: 0);
  int _bookingQuantity = 1;
  String _bookingNotes = '';
  bool _isBookingBusy = false;

  // Per-item-detail transient state (reset when opening a new item)
  String _selectedSpec = '';
  bool _wantsDelivery = false;

  DateTime? get selectedStartDate => _selectedStartDate;
  DateTime? get selectedEndDate => _selectedEndDate;
  TimeOfDay get selectedStartTime => _selectedStartTime;
  TimeOfDay get selectedEndTime => _selectedEndTime;
  int get bookingQuantity => _bookingQuantity;
  bool get isBookingBusy => _isBookingBusy;
  String get selectedSpec => _selectedSpec;
  bool get wantsDelivery => _wantsDelivery;

  // ── Cart ──────────────────────────────────────────────────────────────────
  final List<CartItem> _cart = [];
  List<CartItem> get cart => List.unmodifiable(_cart);
  int get cartCount => _cart.length;

  double cartTotal(int days) =>
      _cart.fold(0.0, (sum, ci) => sum + ci.totalForDays(days));

  // ────────────────────────────────────────────────────────────────────────
  void init(UserModel user) {
    _user = user;
    _filterCity = user.city.isNotEmpty ? user.city : null;
    _listenToItems();
    _listenToMyBookings();
    _listenToNotifications(user.uid);
    _detectLocation();
  }

  // ── Items stream ─────────────────────────────────────────────────────────
  void _listenToItems([String? city]) {
    _itemsSub?.cancel();
    _itemsSub = _itemRepository
        .getAllActiveItemsStream(city: city)
        .listen(
      (items) {
        _allItems = items;
        _applyFilters();
        notifyListeners();
      },
      onError: (e) {
        // Missing Firestore index — show empty list instead of crashing.
        _allItems = [];
        _applyFilters();
        _errorMessage = 'Index building, please wait a moment and refresh.';
        notifyListeners();
      },
    );
  }

  // ── Bookings stream ───────────────────────────────────────────────────────
  void _listenToMyBookings() {
    _bookingsSub?.cancel();
    _bookingsSub =
        _bookingRepository.getUserBookingsStream(_user!.uid).listen((bookings) {
      _myBookings = bookings;
      notifyListeners();
    });
  }

  // ── Notifications stream ──────────────────────────────────────────────────
  void _listenToNotifications(String uid) {
    _notifSub?.cancel();
    _notifSub = _notifRepo.getNotificationsStream(uid).listen((notifs) {
      _notifications = notifs;
      notifyListeners();
    });
  }

  Future<void> markNotificationsRead() =>
      _notifRepo.markAllRead(_user!.uid);

  // ── Location detection ────────────────────────────────────────────────────
  Future<void> _detectLocation() async {
    _locationLoading = true;
    notifyListeners();
    try {
      final address = await LocationService.getCurrentAddress();
      if (address != null && address['city']!.isNotEmpty) {
        _filterCity = address['city'];
        _listenToItems(_filterCity);
      }
    } finally {
      _locationLoading = false;
      notifyListeners();
    }
  }

  /// Call this from the UI "refresh location" button.
  Future<void> refreshLocation() => _detectLocation();

  /// Manually override the city filter (empty string = show all).
  void setFilterCity(String? city) {
    _filterCity = (city != null && city.isNotEmpty) ? city : null;
    _listenToItems(_filterCity);
    notifyListeners();
  }

  // ── Search / filter ───────────────────────────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setCategory(String categoryId) {
    _selectedCategoryId = _selectedCategoryId == categoryId ? '' : categoryId;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredItems = _allItems.where((item) {
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategoryId.isEmpty || item.categoryId == _selectedCategoryId;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  // Returns the minimum available quantity across every day in the selected
  // date range. This is the maximum a user can book without exceeding capacity
  // on any single day.
  int minAvailableInRange(ItemModel item) {
    if (_selectedStartDate == null || _selectedEndDate == null) {
      return item.totalQuantity;
    }
    final startDay = DateTime(_selectedStartDate!.year,
        _selectedStartDate!.month, _selectedStartDate!.day);
    final endDay = DateTime(
        _selectedEndDate!.year, _selectedEndDate!.month, _selectedEndDate!.day);
    int minimum = item.totalQuantity;
    DateTime current = startDay;
    while (!current.isAfter(endDay)) {
      final avail = getAvailableOnDate(current, item);
      if (avail < minimum) minimum = avail;
      current = current.add(const Duration(days: 1));
    }
    return minimum;
  }

  // ── Calendar / availability ───────────────────────────────────────────────
  // Subscribes to a live Firestore stream so the calendar auto-updates when
  // any other user creates or cancels a booking for the same item.
  void subscribeToBookedDates(String itemId) {
    _bookedDatesSub?.cancel();
    _bookedDates = {};
    notifyListeners();
    _bookedDatesSub =
        _bookingRepository.getBookedQuantityStream(itemId).listen(
      (data) {
        _bookedDates = data;
        notifyListeners();
      },
      onError: (_) {
        _bookedDates = {};
        notifyListeners();
      },
    );
  }

  void unsubscribeBookedDates() {
    _bookedDatesSub?.cancel();
    _bookedDatesSub = null;
    _bookedDates = {};
  }

  void setStartDate(DateTime date) {
    _selectedStartDate = date;
    if (_selectedEndDate != null &&
        _selectedEndDate!.isBefore(_selectedStartDate!)) {
      _selectedEndDate = null;
    }
    _errorMessage = null;
    notifyListeners();
  }

  void setEndDate(DateTime? date) {
    _selectedEndDate = date;
    notifyListeners();
  }

  void setStartTime(TimeOfDay time) {
    _selectedStartTime = time;
    _errorMessage = null;
    notifyListeners();
  }

  void setEndTime(TimeOfDay time) {
    _selectedEndTime = time;
    notifyListeners();
  }

  void setQuantity(int qty) {
    _bookingQuantity = qty;
    notifyListeners();
  }

  void setNotes(String notes) {
    _bookingNotes = notes;
  }

  void setSelectedSpec(String spec) {
    _selectedSpec = spec;
    notifyListeners();
  }

  void setWantsDelivery(bool val) {
    _wantsDelivery = val;
    notifyListeners();
  }

  // Resets spec/delivery/quantity state when opening an item detail sheet.
  // Intentionally does NOT pre-select the first spec — user must actively choose.
  void resetItemDetailState(ItemModel item) {
    _selectedSpec = '';
    _wantsDelivery = false;
    _bookingQuantity = 1;
    _errorMessage = null;
  }

  // ── Cart management ───────────────────────────────────────────────────────
  void addToCart(ItemModel item) {
    final existing = _cart.indexWhere((ci) => ci.item.id == item.id);
    if (existing >= 0) {
      // Update spec/delivery if already in cart
      _cart[existing] = _cart[existing].copyWith(
        selectedSpec: _selectedSpec,
        wantsDelivery: _wantsDelivery,
        quantity: _bookingQuantity,
      );
    } else {
      _cart.add(CartItem(
        item: item,
        quantity: _bookingQuantity,
        selectedSpec: _selectedSpec,
        wantsDelivery: _wantsDelivery,
      ));
    }
    notifyListeners();
  }

  void removeFromCart(String itemId) {
    _cart.removeWhere((ci) => ci.item.id == itemId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  bool isInCart(String itemId) => _cart.any((ci) => ci.item.id == itemId);

  bool isDateBlocked(DateTime date, ItemModel item) {
    final day = DateTime(date.year, date.month, date.day);
    final booked = _bookedDates[day] ?? 0;
    return booked >= item.totalQuantity;
  }

  int getAvailableOnDate(DateTime date, ItemModel item) {
    final day = DateTime(date.year, date.month, date.day);
    final booked = _bookedDates[day] ?? 0;
    return (item.totalQuantity - booked).clamp(0, item.totalQuantity);
  }

  // Count of unique calendar days touched by the booking (time-independent)
  int get totalBookingDays {
    if (_selectedStartDate == null || _selectedEndDate == null) return 0;
    final startDay = DateTime(_selectedStartDate!.year,
        _selectedStartDate!.month, _selectedStartDate!.day);
    final endDay = DateTime(
        _selectedEndDate!.year, _selectedEndDate!.month, _selectedEndDate!.day);
    return endDay.difference(startDay).inDays + 1;
  }

  double calculateTotalAmount(double pricePerDay) {
    return totalBookingDays * pricePerDay * _bookingQuantity;
  }

  // Combines a date and a TimeOfDay into a single DateTime
  DateTime _combineDatetime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  // ── Booking creation ──────────────────────────────────────────────────────
  Future<bool> createBooking(ItemModel item) async {
    if (_selectedStartDate == null || _selectedEndDate == null) {
      _errorMessage = 'Please select booking dates';
      notifyListeners();
      return false;
    }

    final startDateTime =
        _combineDatetime(_selectedStartDate!, _selectedStartTime);
    final endDateTime = _combineDatetime(_selectedEndDate!, _selectedEndTime);

    // Validate end is strictly after start
    if (!endDateTime.isAfter(startDateTime)) {
      _errorMessage =
          'Return time must be after pick-up time';
      notifyListeners();
      return false;
    }

    _isBookingBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Client-side per-day quantity check
      final startDay = DateTime(_selectedStartDate!.year,
          _selectedStartDate!.month, _selectedStartDate!.day);
      final endDay = DateTime(_selectedEndDate!.year, _selectedEndDate!.month,
          _selectedEndDate!.day);
      DateTime check = startDay;
      while (!check.isAfter(endDay)) {
        final available = getAvailableOnDate(check, item);
        if (available < _bookingQuantity) {
          _errorMessage =
              'Only $available item(s) available on ${check.day}/${check.month}. Reduce quantity or choose different dates.';
          _isBookingBusy = false;
          notifyListeners();
          return false;
        }
        check = check.add(const Duration(days: 1));
      }

      final deliveryCharge = _wantsDelivery && item.deliveryAvailable
          ? item.deliveryCharge
          : 0.0;
      final itemTotal = calculateTotalAmount(item.pricePerDay) + deliveryCharge;

      final booking = BookingModel(
        id: '',
        userId: _user!.uid,
        userName: _user!.name,
        userPhone: _user!.phone,
        ownerId: item.ownerId,
        ownerName: item.ownerName,
        ownerPhone: item.ownerPhone,
        itemId: item.id,
        itemName: item.name,
        itemCategory: item.category,
        categoryId: item.categoryId,
        quantity: _bookingQuantity,
        startDate: startDateTime,
        endDate: endDateTime,
        totalDays: totalBookingDays,
        pricePerDay: item.pricePerDay,
        totalAmount: itemTotal,
        status: AppConstants.bookingPending,
        notes: _bookingNotes.isEmpty ? null : _bookingNotes,
        city: item.city,
        selectedSpec: _selectedSpec,
        deliveryRequested: _wantsDelivery && item.deliveryAvailable,
        deliveryCharge: deliveryCharge,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _bookingRepository.createBooking(booking);
      _successMessage = 'Booking request sent! Owner will confirm shortly.';
      _resetBookingState();
      _isBookingBusy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isBookingBusy = false;
      notifyListeners();
      return false;
    }
  }

  // ── Cart checkout ─────────────────────────────────────────────────────────
  // Creates one booking per cart item, all sharing the same orderId.
  Future<bool> checkoutCart() async {
    if (_cart.isEmpty) return false;
    if (_selectedStartDate == null || _selectedEndDate == null) {
      _errorMessage = 'Please select booking dates';
      notifyListeners();
      return false;
    }

    final startDateTime =
        _combineDatetime(_selectedStartDate!, _selectedStartTime);
    final endDateTime = _combineDatetime(_selectedEndDate!, _selectedEndTime);

    if (!endDateTime.isAfter(startDateTime)) {
      _errorMessage = 'Return time must be after pick-up time';
      notifyListeners();
      return false;
    }

    _isBookingBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate per-day availability for every cart item
      for (final ci in _cart) {
        final startDay = DateTime(_selectedStartDate!.year,
            _selectedStartDate!.month, _selectedStartDate!.day);
        final endDay = DateTime(_selectedEndDate!.year,
            _selectedEndDate!.month, _selectedEndDate!.day);
        // Load fresh booked dates for this item
        final bookedMap = await _bookingRepository
            .getBookedQuantityByDate(ci.item.id);
        DateTime check = startDay;
        while (!check.isAfter(endDay)) {
          final booked = bookedMap[check] ?? 0;
          final available = (ci.item.totalQuantity - booked)
              .clamp(0, ci.item.totalQuantity);
          if (available < ci.quantity) {
            _errorMessage =
                '"${ci.item.name}": only $available available on ${check.day}/${check.month}. '
                'Remove it from cart or choose different dates.';
            _isBookingBusy = false;
            notifyListeners();
            return false;
          }
          check = check.add(const Duration(days: 1));
        }
      }

      final orderId =
          DateTime.now().millisecondsSinceEpoch.toString();
      final days = totalBookingDays;

      for (final ci in _cart) {
        final deliveryCharge = ci.wantsDelivery && ci.item.deliveryAvailable
            ? ci.item.deliveryCharge
            : 0.0;
        final total =
            ci.item.pricePerDay * days * ci.quantity + deliveryCharge;

        final booking = BookingModel(
          id: '',
          userId: _user!.uid,
          userName: _user!.name,
          userPhone: _user!.phone,
          ownerId: ci.item.ownerId,
          ownerName: ci.item.ownerName,
          ownerPhone: ci.item.ownerPhone,
          itemId: ci.item.id,
          itemName: ci.item.name,
          itemCategory: ci.item.category,
          categoryId: ci.item.categoryId,
          quantity: ci.quantity,
          startDate: startDateTime,
          endDate: endDateTime,
          totalDays: days,
          pricePerDay: ci.item.pricePerDay,
          totalAmount: total,
          status: AppConstants.bookingPending,
          notes: _bookingNotes.isEmpty ? null : _bookingNotes,
          city: ci.item.city,
          selectedSpec: ci.selectedSpec,
          deliveryRequested: ci.wantsDelivery && ci.item.deliveryAvailable,
          deliveryCharge: deliveryCharge,
          orderId: orderId,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _bookingRepository.createBooking(booking);
      }

      _successMessage =
          '${_cart.length} booking request(s) sent! Owners will confirm shortly.';
      clearCart();
      _resetBookingState();
      _isBookingBusy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isBookingBusy = false;
      notifyListeners();
      return false;
    }
  }

  // ── Cancel booking ────────────────────────────────────────────────────────
  /// Returns true if this booking can still be cancelled by the user.
  /// Allows cancellation for pending OR confirmed bookings that haven't started.
  bool canCancelBooking(BookingModel booking) {
    if (booking.status == AppConstants.bookingCancelled ||
        booking.status == AppConstants.bookingCompleted) return false;
    final today = DateTime.now();
    final startDay = DateTime(
        booking.startDate.year, booking.startDate.month, booking.startDate.day);
    final todayDay = DateTime(today.year, today.month, today.day);
    return startDay.isAfter(todayDay); // can cancel if not yet started
  }

  Future<void> cancelMyBooking(String bookingId) async {
    try {
      await _bookingRepository.cancelBooking(bookingId);
      _successMessage = 'Booking cancelled successfully';
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to cancel booking';
      notifyListeners();
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  void _resetBookingState() {
    _selectedStartDate = null;
    _selectedEndDate = null;
    _selectedStartTime = const TimeOfDay(hour: 9, minute: 0);
    _selectedEndTime = const TimeOfDay(hour: 18, minute: 0);
    _bookingQuantity = 1;
    _bookingNotes = '';
    _selectedSpec = '';
    _wantsDelivery = false;
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  List<BookingModel> get activeUserBookings => _myBookings
      .where((b) =>
          b.status == AppConstants.bookingPending ||
          b.status == AppConstants.bookingConfirmed)
      .toList();

  List<BookingModel> get pastUserBookings => _myBookings
      .where((b) =>
          b.status == AppConstants.bookingCompleted ||
          b.status == AppConstants.bookingCancelled)
      .toList();

  @override
  void dispose() {
    _itemsSub?.cancel();
    _bookingsSub?.cancel();
    _bookedDatesSub?.cancel();
    _notifSub?.cancel();
    super.dispose();
  }
}
