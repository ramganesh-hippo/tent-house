// lib/views/owner/owner_dashboard_view.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/owner_view_model.dart';
import '../../data/models/user_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/notification_service.dart';
import '../shared/widgets/app_widgets.dart';
import 'add_item_view.dart';
import 'owner_bookings_view.dart';
import 'owner_items_view.dart';
import 'owner_profile_view.dart';
import '../shared/notifications_sheet.dart';

class OwnerDashboardView extends StatefulWidget {
  final UserModel owner;
  final VoidCallback onLogout;

  const OwnerDashboardView({
    super.key,
    required this.owner,
    required this.onLogout,
  });

  @override
  State<OwnerDashboardView> createState() => _OwnerDashboardViewState();
}

class _OwnerDashboardViewState extends State<OwnerDashboardView> {
  int _currentIndex = 0;
  StreamSubscription<Map<String, String>>? _navSub;

  @override
  void initState() {
    super.initState();
    // Navigate to Bookings tab (index 2) whenever any notification is tapped
    _navSub = NotificationService().onNotificationTap.listen((_) {
      if (mounted) setState(() => _currentIndex = 2);
    });
  }

  @override
  void dispose() {
    _navSub?.cancel();
    super.dispose();
  }

  void _goToBookings() => setState(() => _currentIndex = 2);

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<OwnerViewModel>.reactive(
      viewModelBuilder: () => OwnerViewModel(),
      onViewModelReady: (vm) => vm.init(widget.owner),
      builder: (context, vm, child) {
        final pages = [
          _OwnerHome(vm: vm, owner: widget.owner, onNavigateToBookings: _goToBookings),
          OwnerItemsView(vm: vm),
          OwnerBookingsView(vm: vm),
          OwnerProfileView(owner: widget.owner, onLogout: widget.onLogout),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          body: pages[_currentIndex],
          bottomNavigationBar: _buildBottomNav(vm),
          floatingActionButton: _currentIndex == 1
              ? FloatingActionButton.extended(
                  onPressed: () => _showAddItemSheet(context, vm),
                  backgroundColor: AppColors.secondary,
                  icon: const Icon(Icons.add_rounded, color: Colors.white),
                  label: Text('Add Item',
                      style: GoogleFonts.poppins(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                )
              : null,
        );
      },
    );
  }

  Widget _buildBottomNav(OwnerViewModel vm) {
    final pendingCount = vm.pendingBookings.length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.transparent,
        elevation: 0,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'My Items',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.book_online_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.book_online_rounded),
            ),
            label: 'Bookings',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _showAddItemSheet(BuildContext context, OwnerViewModel vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddItemView(vm: vm),
    );
  }
}

// ─── Owner Home Tab ───────────────────────────────────────────────────────────

class _OwnerHome extends StatelessWidget {
  final OwnerViewModel vm;
  final UserModel owner;
  final VoidCallback onNavigateToBookings;

  const _OwnerHome({
    required this.vm,
    required this.owner,
    required this.onNavigateToBookings,
  });

  @override
  Widget build(BuildContext context) {
    final stats = vm.stats;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'Namaste, ${owner.name.split(' ').first}! 🙏',
            subtitle: 'Manage your tent house business',
            isOwner: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Notification bell
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_rounded,
                          color: Colors.white),
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => NotificationsSheet(
                          notifications: vm.notifications,
                          onMarkAllRead: vm.markNotificationsRead,
                          onNotificationTap: onNavigateToBookings,
                          isOwner: true,
                        ),
                      ),
                    ),
                    if (vm.unreadNotificationsCount > 0)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                              color: Colors.red, shape: BoxShape.circle),
                          child: Text(
                            vm.unreadNotificationsCount > 9
                                ? '9+'
                                : '${vm.unreadNotificationsCount}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
                // Avatar
                CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  child: Text(
                    owner.name.isNotEmpty
                        ? owner.name[0].toUpperCase()
                        : '?',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Stats Grid
              Text('Overview', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  StatCard(
                    title: 'Total Items',
                    value: '${vm.items.length}',
                    icon: Icons.inventory_2_rounded,
                    color: AppColors.secondary,
                    subtitle: '${vm.items.where((i) => i.isActive).length} active',
                  ),
                  StatCard(
                    title: 'Total Bookings',
                    value: '${stats['total'] ?? 0}',
                    icon: Icons.book_online_rounded,
                    color: AppColors.primary,
                    subtitle: '${stats['pending'] ?? 0} pending',
                  ),
                  StatCard(
                    title: 'Confirmed',
                    value: '${stats['confirmed'] ?? 0}',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                  ),
                  StatCard(
                    title: 'Revenue',
                    value: '₹${((stats['revenue'] ?? 0) / 1000).toStringAsFixed(1)}K',
                    icon: Icons.currency_rupee_rounded,
                    color: AppColors.accent,
                    subtitle: 'Confirmed bookings',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Pending Bookings
              if (vm.pendingBookings.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Pending Approvals',
                        style: Theme.of(context).textTheme.headlineSmall),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${vm.pendingBookings.length} new',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...vm.pendingBookings.take(3).map(
                      (booking) => _PendingBookingCard(
                        booking: booking,
                        onConfirm: () => vm.confirmBooking(booking.id),
                        onCancel: () => vm.cancelBooking(booking.id),
                      ),
                    ),
              ],

              // Recent Items
              const SizedBox(height: 24),
              Text('My Equipment',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              if (vm.items.isEmpty)
                EmptyState(
                  icon: '📦',
                  title: 'No Items Yet',
                  subtitle: 'Add your tent house equipment\nto start receiving bookings',
                )
              else
                ...vm.items.take(5).map(
                      (item) => ItemCard(
                        name: item.name,
                        category: item.category,
                        categoryId: item.categoryId,
                        pricePerDay: item.pricePerDay,
                        availableQty: item.availableQuantity,
                        totalQty: item.totalQuantity,
                        unit: item.unit,
                        ownerName: item.ownerName,
                        city: item.city,
                        onTap: () {},
                        trailingAction: Switch(
                          value: item.isActive,
                          activeThumbColor: AppColors.success,
                          onChanged: (_) => vm.toggleItemStatus(item),
                        ),
                      ),
                    ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _PendingBookingCard extends StatelessWidget {
  final dynamic booking;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const _PendingBookingCard({
    required this.booking,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.itemName,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              BookingStatusChip(status: booking.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '👤 ${booking.userName} • 📞 ${booking.userPhone}',
            style: GoogleFonts.poppins(
                fontSize: 12, color: AppColors.textSecondary),
          ),
          Text(
            '📅 ${_formatDate(booking.startDate)} → ${_formatDate(booking.endDate)} • Qty: ${booking.quantity}',
            style: GoogleFonts.poppins(
                fontSize: 12, color: AppColors.textSecondary),
          ),
          Text(
            '💰 ₹${booking.totalAmount.toStringAsFixed(0)} (${booking.totalDays} days)',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 8),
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
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(vertical: 8),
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
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
