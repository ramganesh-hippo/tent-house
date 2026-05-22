// lib/views/owner/owner_bookings_view.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/owner_view_model.dart';
import '../../data/models/booking_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../shared/widgets/app_widgets.dart';

class OwnerBookingsView extends StatefulWidget {
  final OwnerViewModel vm;

  const OwnerBookingsView({super.key, required this.vm});

  @override
  State<OwnerBookingsView> createState() => _OwnerBookingsViewState();
}

class _OwnerBookingsViewState extends State<OwnerBookingsView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<BookingModel> _filterByStatus(String status) {
    return widget.vm.bookings
        .where((b) => b.status == status)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GradientHeader(
          title: 'Bookings',
          subtitle: '${widget.vm.bookings.length} total bookings',
          isOwner: true,
        ),

        Container(
          color: AppColors.surface,
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.secondary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.secondary,
            labelStyle: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.w600),
            tabs: [
              Tab(
                  text:
                      'Pending (${_filterByStatus(AppConstants.bookingPending).length})'),
              Tab(
                  text:
                      'Confirmed (${_filterByStatus(AppConstants.bookingConfirmed).length})'),
              const Tab(text: 'Completed'),
              const Tab(text: 'Cancelled'),
            ],
          ),
        ),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _BookingList(
                bookings: _filterByStatus(AppConstants.bookingPending),
                vm: widget.vm,
                showActions: true,
              ),
              _BookingList(
                bookings: _filterByStatus(AppConstants.bookingConfirmed),
                vm: widget.vm,
                showComplete: true,
              ),
              _BookingList(
                  bookings: _filterByStatus(AppConstants.bookingCompleted),
                  vm: widget.vm),
              _BookingList(
                  bookings: _filterByStatus(AppConstants.bookingCancelled),
                  vm: widget.vm),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<BookingModel> bookings;
  final OwnerViewModel vm;
  final bool showActions;
  final bool showComplete;

  const _BookingList({
    required this.bookings,
    required this.vm,
    this.showActions = false,
    this.showComplete = false,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const EmptyState(
        icon: '📋',
        title: 'No Bookings',
        subtitle: 'No bookings in this category',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _BookingDetailCard(
          booking: booking,
          vm: vm,
          showActions: showActions,
          showComplete: showComplete,
        );
      },
    );
  }
}

class _BookingDetailCard extends StatelessWidget {
  final BookingModel booking;
  final OwnerViewModel vm;
  final bool showActions;
  final bool showComplete;

  const _BookingDetailCard({
    required this.booking,
    required this.vm,
    required this.showActions,
    required this.showComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CategoryBadge(categoryId: booking.categoryId, size: 40),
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

            const Divider(height: 20),

            // Customer Info
            _InfoRow(icon: '👤', label: 'Customer', value: booking.userName),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Text('📞', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 70,
                    child: Text('Phone',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ),
                  CallButton(phone: booking.userPhone, compact: true),
                ],
              ),
            ),
            _InfoRow(
              icon: '📅',
              label: 'Dates',
              value:
                  '${booking.startDateFormatted}  →  ${booking.endDateFormatted}  (${booking.totalDays} day${booking.totalDays == 1 ? '' : 's'})',
            ),
            _InfoRow(
              icon: '🕐',
              label: 'Time',
              value:
                  '${booking.startTimeFormatted}  →  ${booking.endTimeFormatted}',
            ),
            _InfoRow(
                icon: '📦', label: 'Quantity', value: '${booking.quantity}'),
            _InfoRow(
              icon: '💰',
              label: 'Amount',
              value: '₹${booking.totalAmount.toStringAsFixed(0)}',
              valueColor: AppColors.primary,
            ),
            if (booking.notes != null && booking.notes!.isNotEmpty)
              _InfoRow(icon: '📝', label: 'Note', value: booking.notes!),

            if (showActions) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => vm.cancelBooking(booking.id),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Decline',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => vm.confirmBooking(booking.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Confirm',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],

            if (showComplete) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => vm.completeBooking(booking.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Mark as Completed',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

}

class _InfoRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 8),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
