// lib/views/user/cart_view.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/user_view_model.dart';
import '../../core/theme/app_theme.dart';
import '../shared/widgets/app_widgets.dart';

class CartView extends StatefulWidget {
  final UserViewModel vm;
  const CartView({super.key, required this.vm});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  @override
  void initState() {
    super.initState();
    widget.vm.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.vm.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final cart = vm.cart;
    final days = vm.totalBookingDays;
    final total = cart.fold<double>(
        0.0, (sum, ci) => sum + ci.totalForDays(days > 0 ? days : 1));

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // ── Handle ──────────────────────────────────────────────────────
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // ── Header ───────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                const Icon(Icons.shopping_cart_rounded,
                    color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Text(
                  'My Cart  (${cart.length} item${cart.length == 1 ? '' : 's'})',
                  style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
                const Spacer(),
                if (cart.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      vm.clearCart();
                    },
                    child: Text('Clear',
                        style: GoogleFonts.poppins(
                            color: Colors.white70, fontSize: 13)),
                  ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          if (cart.isEmpty)
            const Expanded(
              child: EmptyState(
                icon: '🛒',
                title: 'Cart is Empty',
                subtitle: 'Add items from the browse screen',
              ),
            )
          else ...[
            // ── Cart items ─────────────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                itemCount: cart.length,
                itemBuilder: (context, i) {
                  final ci = cart[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CategoryBadge(
                                categoryId: ci.item.categoryId, size: 42),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ci.item.name,
                                      style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600)),
                                  Text(
                                    '₹${ci.item.pricePerDay.toStringAsFixed(0)}/day × ${ci.quantity} qty',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AppColors.textSecondary),
                                  ),
                                  if (ci.selectedSpec.isNotEmpty)
                                    Text(
                                      '${ci.item.specLabel}: ${ci.selectedSpec}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  if (ci.wantsDelivery &&
                                      ci.item.deliveryAvailable)
                                    Text(
                                      '+ ₹${ci.item.deliveryCharge.toStringAsFixed(0)} delivery',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AppColors.success,
                                          fontWeight: FontWeight.w500),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  days > 0
                                      ? '₹${ci.totalForDays(days).toStringAsFixed(0)}'
                                      : '₹${ci.item.pricePerDay.toStringAsFixed(0)}/d',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                if (days > 0)
                                  Text('$days day${days == 1 ? '' : 's'}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: AppColors.textSecondary)),
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () =>
                                      vm.removeFromCart(ci.item.id),
                                  child: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: AppColors.error),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── Dates summary ─────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: vm.selectedStartDate != null
                      ? AppColors.primary.withValues(alpha: 0.3)
                      : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    color: vm.selectedStartDate != null
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: vm.selectedStartDate != null &&
                            vm.selectedEndDate != null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_fmt(vm.selectedStartDate!)} → ${_fmt(vm.selectedEndDate!)}',
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary),
                              ),
                              Text(
                                '$days day${days == 1 ? '' : 's'} selected',
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          )
                        : Text(
                            'No dates selected — go back and pick dates',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.textSecondary),
                          ),
                  ),
                ],
              ),
            ),

            // ── Total + Checkout ──────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(
                    top: BorderSide(color: Colors.grey.shade100)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total',
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      Text(
                        days > 0
                            ? '₹${total.toStringAsFixed(0)}'
                            : 'Select dates to see total',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (vm.errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              size: 14, color: AppColors.error),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(vm.errorMessage!,
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColors.error)),
                          ),
                        ],
                      ),
                    ),

                  AppButton(
                    label: 'Confirm All Bookings',
                    isLoading: vm.isBookingBusy,
                    icon: Icons.check_circle_rounded,
                    onTap: (vm.selectedStartDate == null ||
                            vm.selectedEndDate == null ||
                            vm.isBookingBusy)
                        ? null
                        : () async {
                            final success = await vm.checkoutCart();
                            if (success && context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '✅ All booking requests sent!',
                                      style: GoogleFonts.poppins(),
                                    ),
                                    backgroundColor: AppColors.success,
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 3),
                                  ),
                                );
                            }
                          },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _fmt(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]}';
  }
}
