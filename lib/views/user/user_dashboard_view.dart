// lib/views/user/user_dashboard_view.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/user_view_model.dart';
import '../../data/models/user_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/notification_service.dart';
import '../shared/widgets/app_widgets.dart';
import 'item_detail_view.dart';
import 'cart_view.dart';
import 'user_bookings_view.dart';
import 'user_profile_view.dart';
import '../shared/notifications_sheet.dart';

class UserDashboardView extends StatefulWidget {
  final UserModel user;
  final VoidCallback onLogout;

  const UserDashboardView({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<UserDashboardView> createState() => _UserDashboardViewState();
}

class _UserDashboardViewState extends State<UserDashboardView> {
  int _currentIndex = 0;
  StreamSubscription<Map<String, String>>? _navSub;

  @override
  void initState() {
    super.initState();
    // Navigate to My Bookings tab whenever any notification is tapped
    // (foreground local tap, background FCM tap, or terminated-app tap).
    _navSub = NotificationService().onNotificationTap.listen((_) {
      if (mounted) setState(() => _currentIndex = 1);
    });
  }

  @override
  void dispose() {
    _navSub?.cancel();
    super.dispose();
  }

  void _goToBookings() => setState(() => _currentIndex = 1);

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<UserViewModel>.reactive(
      viewModelBuilder: () => UserViewModel(),
      onViewModelReady: (vm) => vm.init(widget.user),
      builder: (context, vm, child) {
        final pages = [
          _UserHome(
            vm: vm,
            user: widget.user,
            onNavigateToBookings: _goToBookings,
          ),
          UserBookingsView(vm: vm),
          UserProfileView(user: widget.user, onLogout: widget.onLogout),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          body: pages[_currentIndex],
          floatingActionButton: vm.cartCount > 0
              ? FloatingActionButton.extended(
                  heroTag: 'cart_fab',
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => CartView(vm: vm),
                  ),
                  backgroundColor: AppColors.secondary,
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.shopping_cart_rounded,
                          color: Colors.white),
                      Positioned(
                        right: -6,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${vm.cartCount}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  label: Text('Cart',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                )
              : null,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha:0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              backgroundColor: Colors.transparent,
              elevation: 0,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search_rounded),
                  label: 'Browse',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: vm.activeUserBookings.isNotEmpty,
                    label: Text('${vm.activeUserBookings.length}'),
                    child: const Icon(Icons.receipt_long_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: vm.activeUserBookings.isNotEmpty,
                    label: Text('${vm.activeUserBookings.length}'),
                    child: const Icon(Icons.receipt_long_rounded),
                  ),
                  label: 'My Bookings',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── User Home / Browse Tab ───────────────────────────────────────────────────

class _UserHome extends StatelessWidget {
  final UserViewModel vm;
  final UserModel user;
  final VoidCallback onNavigateToBookings;

  const _UserHome({
    required this.vm,
    required this.user,
    required this.onNavigateToBookings,
  });

  @override
  Widget build(BuildContext context) {
    final displayCity = vm.filterCity ?? 'All Cities';

    return CustomScrollView(
      slivers: [
        // ── Header ─────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'Namaste, ${user.name.split(' ').first}! 🙏',
            subtitle: vm.locationLoading
                ? 'Detecting your location...'
                : 'Showing items in $displayCity',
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
                // Location refresh button
                vm.locationLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : IconButton(
                        icon: const Icon(Icons.my_location_rounded,
                            color: Colors.white),
                        tooltip: 'Refresh location',
                        onPressed: vm.refreshLocation,
                      ),
              ],
            ),
          ),
        ),

        // ── Search bar ──────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: vm.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search tent, chair, generator...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: vm.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () => vm.setSearchQuery(''),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ),

        // ── Location chip ───────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded,
                    size: 15, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  displayCity,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _showCityPicker(context, vm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha:0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Change',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                if (vm.filterCity != null) ...[
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => vm.setFilterCity(null),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Show All',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // ── Category filter ─────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: SizedBox(
            height: 84,
            child: ListView.separated(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.itemCategories.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return _CategoryFilterChip(
                    icon: '🔍',
                    label: 'All',
                    isSelected: vm.selectedCategoryId.isEmpty,
                    onTap: () => vm.setCategory(''),
                  );
                }
                final cat = AppConstants.itemCategories[i - 1];
                return _CategoryFilterChip(
                  icon: cat['icon']!,
                  label: (cat['name'] as String).split('/').first.trim(),
                  isSelected: vm.selectedCategoryId == cat['id'],
                  onTap: () => vm.setCategory(cat['id']!),
                );
              },
            ),
          ),
        ),

        // ── Items count ─────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              '${vm.filteredItems.length} item${vm.filteredItems.length == 1 ? '' : 's'} found',
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
        ),

        // ── Items list ──────────────────────────────────────────────────────
        if (vm.filteredItems.isEmpty)
          const SliverFillRemaining(
            child: EmptyState(
              icon: '🔍',
              title: 'No Items Found',
              subtitle:
                  'Try a different category, search term,\nor tap "Show All" to browse all cities.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final item = vm.filteredItems[i];
                  return ItemCard(
                    name: item.name,
                    category: item.category,
                    categoryId: item.categoryId,
                    pricePerDay: item.pricePerDay,
                    availableQty: item.availableQuantity,
                    totalQty: item.totalQuantity,
                    unit: item.unit,
                    ownerName: item.ownerName,
                    city: item.city,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ItemDetailView(item: item, vm: vm),
                      ),
                    ),
                  );
                },
                childCount: vm.filteredItems.length,
              ),
            ),
          ),

        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }

  void _showCityPicker(BuildContext context, UserViewModel vm) {
    final controller =
        TextEditingController(text: vm.filterCity ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Select City',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: 'e.g. Hyderabad, Vijayawada',
                prefixIcon: const Icon(Icons.location_city_rounded),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  vm.refreshLocation();
                },
                icon: const Icon(Icons.my_location_rounded, size: 16),
                label: Text('Use GPS Location',
                    style: GoogleFonts.poppins(fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style:
                    GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final city = controller.text.trim();
              vm.setFilterCity(city.isEmpty ? null : city);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Apply',
                style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─── Category chip widget ─────────────────────────────────────────────────────

class _CategoryFilterChip extends StatelessWidget {
  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryFilterChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade200,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha:0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color:
                    isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
