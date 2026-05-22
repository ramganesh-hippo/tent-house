// lib/views/owner/owner_items_view.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/owner_view_model.dart';
import '../../data/models/item_model.dart';
import '../../core/theme/app_theme.dart';
import '../shared/widgets/app_widgets.dart';
import 'add_item_view.dart';

class OwnerItemsView extends StatelessWidget {
  final OwnerViewModel vm;

  const OwnerItemsView({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'My Equipment',
            subtitle: '${vm.items.length} items in inventory',
            isOwner: true,
          ),
        ),
        if (vm.items.isEmpty)
          SliverFillRemaining(
            child: EmptyState(
              icon: '📦',
              title: 'No Items Added',
              subtitle:
                  'Tap the + button below\nto add your tent house equipment',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = vm.items[index];
                  return _OwnerItemCard(
                    item: item,
                    vm: vm,
                  );
                },
                childCount: vm.items.length,
              ),
            ),
          ),
      ],
    );
  }
}

class _OwnerItemCard extends StatelessWidget {
  final ItemModel item;
  final OwnerViewModel vm;

  const _OwnerItemCard({required this.item, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: item.isActive
              ? AppColors.success.withValues(alpha:0.2)
              : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CategoryBadge(categoryId: item.categoryId, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${item.category} • ${item.subcategory}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '₹${item.pricePerDay.toStringAsFixed(0)}/day',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Qty: ${item.totalQuantity}',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Spec summary row
                      if (item.specOptions.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.tune_rounded,
                                size: 11, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${item.specLabel.isNotEmpty ? item.specLabel : 'Options'}: '
                                '${item.specOptions.take(3).join(' · ')}'
                                '${item.specOptions.length > 3 ? ' +${item.specOptions.length - 3}' : ''}',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  children: [
                    Switch(
                      value: item.isActive,
                      activeThumbColor: AppColors.success,
                      onChanged: (_) => vm.toggleItemStatus(item),
                    ),
                    Text(
                      item.isActive ? 'Active' : 'Off',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: item.isActive
                            ? AppColors.success
                            : AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Action buttons row
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _showEditItem(context),
                    icon: const Icon(Icons.edit_rounded, size: 15),
                    label: Text('Edit',
                        style: GoogleFonts.poppins(fontSize: 12)),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                Container(width: 1, height: 28, color: Colors.grey.shade100),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _showItemBookings(context),
                    icon: const Icon(Icons.calendar_month_outlined, size: 15),
                    label: Text('Schedule',
                        style: GoogleFonts.poppins(fontSize: 12)),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                Container(width: 1, height: 28, color: Colors.grey.shade100),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline_rounded, size: 15),
                    label: Text('Delete',
                        style: GoogleFonts.poppins(fontSize: 12)),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final hasActive = vm.hasActiveBookings(item.id);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Delete Item?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to permanently delete "${item.name}"?',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            if (hasActive) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha:0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.error.withValues(alpha:0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: AppColors.error, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This item has active/pending bookings. Deleting it will not cancel those bookings.',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              await vm.deleteItem(item.id);
            },
            icon: const Icon(Icons.delete_rounded, size: 16, color: Colors.white),
            label: Text('Delete',
                style: GoogleFonts.poppins(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditItem(BuildContext context) {
    vm.populateForm(item);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddItemView(vm: vm, isEdit: true, editingItem: item),
    );
  }

  void _showItemBookings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemBookingsSheet(vm: vm, item: item),
    );
  }
}

class _ItemBookingsSheet extends StatelessWidget {
  final OwnerViewModel vm;
  final ItemModel item;

  const _ItemBookingsSheet({required this.vm, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(
              children: [
                CategoryBadge(categoryId: item.categoryId, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: GoogleFonts.poppins(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      Text('Booking Schedule',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: vm.getItemBookingsStream(item.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final bookings = snapshot.data!;
                final active =
                    bookings.where((b) => b.status != 'cancelled').toList();
                if (active.isEmpty) {
                  return const EmptyState(
                    icon: '📅',
                    title: 'No Bookings',
                    subtitle: 'No bookings for this item yet',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: active.length,
                  itemBuilder: (context, i) {
                    final b = active[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.userName,
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                                Text(
                                  '${_fmt(b.startDate)} → ${_fmt(b.endDate)}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textSecondary),
                                ),
                                Text(
                                  'Qty: ${b.quantity} • ₹${b.totalAmount.toStringAsFixed(0)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          BookingStatusChip(status: b.status),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
