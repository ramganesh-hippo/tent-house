// lib/data/repositories/booking_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';
import '../../core/constants/app_constants.dart';
import 'notification_repository.dart';

class BookingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationRepository _notifRepo = NotificationRepository();

  CollectionReference get _bookingsCollection =>
      _firestore.collection(AppConstants.bookingsCollection);

  CollectionReference get _itemsCollection =>
      _firestore.collection(AppConstants.itemsCollection);

  // ── Create booking ─────────────────────────────────────────────────────────
  // Availability is tracked per-day via booking documents — no global counter.
  Future<String> createBooking(BookingModel booking) async {
    final conflicts = await checkBookingConflict(
      itemId: booking.itemId,
      startDate: booking.startDate,
      endDate: booking.endDate,
      quantity: booking.quantity,
    );
    if (conflicts) {
      throw Exception(
          'Not enough availability for the selected dates and quantity. Please adjust your selection.');
    }

    final bookingRef = _bookingsCollection.doc();
    await bookingRef.set(booking.toMap());

    // Notify owner about the new booking request
    await _notifRepo.sendNotification(
      toUid: booking.ownerId,
      title: '🛎 New Booking Request',
      body: '${booking.userName} wants ${booking.quantity}x ${booking.itemName}',
      type: 'booking_request',
      bookingId: bookingRef.id,
    );

    return bookingRef.id;
  }

  // ── Per-day conflict check ─────────────────────────────────────────────────
  // Checks each individual day in the requested range against totalQuantity.
  // This correctly handles partial-day bookings: e.g. 3/5 booked on May 13
  // and 2/5 booked on May 14 still allows a new booking for May 15+.
  Future<bool> checkBookingConflict({
    required String itemId,
    required DateTime startDate,
    required DateTime endDate,
    required int quantity,
    String? excludeBookingId,
  }) async {
    final snapshot = await _bookingsCollection
        .where('itemId', isEqualTo: itemId)
        .where('status', whereIn: ['pending', 'confirmed']).get();

    final itemDoc = await _itemsCollection.doc(itemId).get();
    if (!itemDoc.exists) return true;
    final totalQty =
        ((itemDoc.data() as Map<String, dynamic>)['totalQuantity'] ?? 0) as int;

    // Build a per-day booked-quantity map from all active bookings
    final Map<DateTime, int> bookedByDay = {};
    for (final doc in snapshot.docs) {
      if (doc.id == excludeBookingId) continue;
      final b =
          BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      DateTime cur = b.startDate;
      while (!cur.isAfter(b.endDate)) {
        final day = DateTime(cur.year, cur.month, cur.day);
        bookedByDay[day] = (bookedByDay[day] ?? 0) + b.quantity;
        cur = cur.add(const Duration(days: 1));
      }
    }

    // Reject only if any single day in the requested range is over capacity
    final startDay =
        DateTime(startDate.year, startDate.month, startDate.day);
    final endDay = DateTime(endDate.year, endDate.month, endDate.day);
    DateTime check = startDay;
    while (!check.isAfter(endDay)) {
      if ((bookedByDay[check] ?? 0) + quantity > totalQty) return true;
      check = check.add(const Duration(days: 1));
    }
    return false;
  }

  // ── Booked dates for calendar blocking ────────────────────────────────────
  Future<Map<DateTime, int>> getBookedQuantityByDate(String itemId) async {
    final snapshot = await _bookingsCollection
        .where('itemId', isEqualTo: itemId)
        .where('status', whereIn: ['pending', 'confirmed']).get();

    final Map<DateTime, int> bookedDates = {};
    for (final doc in snapshot.docs) {
      final b =
          BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      DateTime current = b.startDate;
      while (!current.isAfter(b.endDate)) {
        final day = DateTime(current.year, current.month, current.day);
        bookedDates[day] = (bookedDates[day] ?? 0) + b.quantity;
        current = current.add(const Duration(days: 1));
      }
    }
    return bookedDates;
  }

  // Real-time stream — emits a fresh map whenever any booking for this item
  // is created, confirmed, or cancelled, so other users' calendars auto-update.
  Stream<Map<DateTime, int>> getBookedQuantityStream(String itemId) {
    return _bookingsCollection
        .where('itemId', isEqualTo: itemId)
        .where('status', whereIn: ['pending', 'confirmed'])
        .snapshots()
        .map((snap) {
      final Map<DateTime, int> bookedDates = {};
      for (final doc in snap.docs) {
        final b =
            BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        DateTime current = b.startDate;
        while (!current.isAfter(b.endDate)) {
          final day = DateTime(current.year, current.month, current.day);
          bookedDates[day] = (bookedDates[day] ?? 0) + b.quantity;
          current = current.add(const Duration(days: 1));
        }
      }
      return bookedDates;
    });
  }

  // ── Streams ────────────────────────────────────────────────────────────────
  Stream<List<BookingModel>> getUserBookingsStream(String userId) {
    return _bookingsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Stream<List<BookingModel>> getOwnerBookingsStream(String ownerId) {
    return _bookingsCollection
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Stream<List<BookingModel>> getItemBookingsStream(String itemId) {
    return _bookingsCollection
        .where('itemId', isEqualTo: itemId)
        .orderBy('startDate')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ── Status updates ─────────────────────────────────────────────────────────
  Future<void> confirmBooking(String bookingId) async {
    await _bookingsCollection.doc(bookingId).update({
      'status': AppConstants.bookingConfirmed,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // Called when the USER cancels their own booking → notify the owner.
  Future<void> cancelBooking(String bookingId) async {
    final doc = await _bookingsCollection.doc(bookingId).get();
    final booking =
        BookingModel.fromMap(doc.data() as Map<String, dynamic>, bookingId);

    await _bookingsCollection.doc(bookingId).update({
      'status': AppConstants.bookingCancelled,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });

    await _notifRepo.sendNotification(
      toUid: booking.ownerId,
      title: '❌ Booking Cancelled',
      body:
          '${booking.userName} cancelled the booking for ${booking.itemName}.',
      type: 'booking_cancelled',
      bookingId: bookingId,
    );
  }

  Future<void> completeBooking(String bookingId) async {
    await _bookingsCollection.doc(bookingId).update({
      'status': AppConstants.bookingCompleted,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // Called by the OWNER for confirm / cancel / complete → notify the user.
  Future<void> updateBookingStatus(String bookingId, String status) async {
    final doc = await _bookingsCollection.doc(bookingId).get();
    final booking =
        BookingModel.fromMap(doc.data() as Map<String, dynamic>, bookingId);

    await _bookingsCollection.doc(bookingId).update({
      'status': status,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });

    String title, body, type;
    switch (status) {
      case AppConstants.bookingConfirmed:
        title = '✅ Booking Confirmed!';
        body =
            '${booking.ownerName} confirmed your booking for ${booking.itemName}.';
        type = 'booking_confirmed';
        break;
      case AppConstants.bookingCancelled:
        title = '❌ Booking Declined';
        body =
            '${booking.ownerName} declined your booking for ${booking.itemName}.';
        type = 'booking_cancelled';
        break;
      case AppConstants.bookingCompleted:
        title = '🎉 Booking Completed';
        body = 'Your ${booking.itemName} booking is marked as completed.';
        type = 'booking_completed';
        break;
      default:
        return;
    }

    await _notifRepo.sendNotification(
      toUid: booking.userId,
      title: title,
      body: body,
      type: type,
      bookingId: bookingId,
    );
  }

  // ── Owner stats ────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getOwnerStats(String ownerId) async {
    final snapshot =
        await _bookingsCollection.where('ownerId', isEqualTo: ownerId).get();

    int total = snapshot.docs.length;
    int confirmed = 0, pending = 0, cancelled = 0;
    double revenue = 0;

    for (final doc in snapshot.docs) {
      final d = doc.data() as Map<String, dynamic>;
      final status = (d['status'] ?? '') as String;
      if (status == 'confirmed' || status == 'completed') {
        confirmed++;
        revenue += ((d['totalAmount'] ?? 0) as num).toDouble();
      } else if (status == 'pending') {
        pending++;
      } else if (status == 'cancelled') {
        cancelled++;
      }
    }

    return {
      'total': total,
      'confirmed': confirmed,
      'pending': pending,
      'cancelled': cancelled,
      'revenue': revenue,
    };
  }
}
