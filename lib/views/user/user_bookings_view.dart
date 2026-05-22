// lib/views/user/user_bookings_view.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/user_view_model.dart';
import '../../data/models/booking_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../shared/widgets/app_widgets.dart';

class UserBookingsView extends StatefulWidget {
  final UserViewModel vm;
  const UserBookingsView({super.key, required this.vm});

  @override
  State<UserBookingsView> createState() => _UserBookingsViewState();
}

class _UserBookingsViewState extends State<UserBookingsView>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const GradientHeader(
          title: 'My Bookings',
          subtitle: 'Track your tent house orders',
        ),
        Container(
          color: AppColors.surface,
          child: TabBar(
            controller: _tab,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            labelStyle: GoogleFonts.poppins(
                fontSize: 13, fontWeight: FontWeight.w600),
            tabs: [
              Tab(
                  text:
                      'Active (${widget.vm.activeUserBookings.length})'),
              Tab(text: 'History'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _BookingList(
                bookings: widget.vm.activeUserBookings,
                vm: widget.vm,
                canCancel: true,
              ),
              _BookingList(
                bookings: widget.vm.pastUserBookings,
                vm: widget.vm,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<BookingModel> bookings;
  final UserViewModel vm;
  final bool canCancel;

  const _BookingList({
    required this.bookings,
    required this.vm,
    this.canCancel = false,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const EmptyState(
        icon: '📋',
        title: 'No Bookings',
        subtitle: 'Browse items and book tent house\nequipment for your event',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, i) {
        final booking = bookings[i];
        return _UserBookingCard(
          booking: booking,
          vm: vm,
          canCancel: canCancel && vm.canCancelBooking(booking),
        );
      },
    );
  }
}

class _UserBookingCard extends StatelessWidget {
  final BookingModel booking;
  final UserViewModel vm;
  final bool canCancel;

  const _UserBookingCard({
    required this.booking,
    required this.vm,
    required this.canCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with gradient
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: _statusColor(booking.status).withOpacity(0.08),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              border: Border(
                bottom: BorderSide(
                    color: _statusColor(booking.status).withOpacity(0.15)),
              ),
            ),
            child: Row(
              children: [
                CategoryBadge(categoryId: booking.categoryId, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.itemName,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        booking.itemCategory,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                BookingStatusChip(status: booking.status),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                // Date info
                _infoRow(
                  '📅',
                  '${booking.startDateFormatted}  →  ${booking.endDateFormatted}',
                  '${booking.totalDays} day${booking.totalDays == 1 ? '' : 's'}',
                ),
                const SizedBox(height: 6),
                _infoRow(
                  '🕐',
                  '${booking.startTimeFormatted}  →  ${booking.endTimeFormatted}',
                  '',
                ),
                const SizedBox(height: 6),
                _infoRow(
                  '📦',
                  'Quantity: ${booking.quantity} ${booking.itemCategory.split('/').first.trim()}',
                  '',
                ),
                const SizedBox(height: 6),
                _infoRow(
                  '💰',
                  'Total Amount',
                  '₹${booking.totalAmount.toStringAsFixed(0)}',
                  valueColor: AppColors.primary,
                ),
                if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _infoRow('📝', 'Note: ${booking.notes}', ''),
                ],

                if (canCancel) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmCancel(context, booking),
                      icon: const Icon(Icons.cancel_outlined,
                          size: 16, color: AppColors.error),
                      label: Text(
                        'Cancel Booking',
                        style: GoogleFonts.poppins(
                            fontSize: 13, color: AppColors.error),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],

                // Owner contact for confirmed bookings
                if (booking.status == AppConstants.bookingConfirmed) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.success.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.success, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Confirmed! Contact owner for delivery details.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.success,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (booking.ownerPhone.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    CallButton(
                      phone: booking.ownerPhone,
                      label: booking.ownerName.isNotEmpty
                          ? 'Call ${booking.ownerName}'
                          : 'Call Owner',
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String icon, String label, String value,
      {Color? valueColor}) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
                fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        if (value.isNotEmpty)
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
      ],
    );
  }

  void _confirmCancel(BuildContext context, BookingModel booking) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Cancel Booking?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(
          'Are you sure you want to cancel the booking for "${booking.itemName}"?',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('No',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              vm.cancelMyBooking(booking.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Yes, Cancel',
                style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmed':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.secondary;
    }
  }

}
