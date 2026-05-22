// lib/views/user/item_detail_view.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../viewmodels/user_view_model.dart';
import '../../data/models/item_model.dart';
import '../../core/theme/app_theme.dart';
import '../shared/widgets/app_widgets.dart';
import 'cart_view.dart';

class ItemDetailView extends StatefulWidget {
  final ItemModel item;
  final UserViewModel vm;

  const ItemDetailView({super.key, required this.item, required this.vm});

  @override
  State<ItemDetailView> createState() => _ItemDetailViewState();
}

class _ItemDetailViewState extends State<ItemDetailView> {
  @override
  void initState() {
    super.initState();
    widget.vm.resetItemDetailState(widget.item);
    widget.vm.subscribeToBookedDates(widget.item.id);
    widget.vm.addListener(_onVmChanged);
  }

  @override
  void dispose() {
    widget.vm.removeListener(_onVmChanged);
    widget.vm.unsubscribeBookedDates();
    super.dispose();
  }

  void _onVmChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: (widget.vm.selectedStartDate != null &&
              widget.vm.selectedEndDate != null)
          ? DateTimeRange(
              start: widget.vm.selectedStartDate!,
              end: widget.vm.selectedEndDate!)
          : null,
      helpText: 'SELECT BOOKING DATES',
      saveText: 'CONFIRM',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            secondary: AppColors.secondary,
            onSecondary: Colors.white,
            surface: Colors.white,
            onSurface: AppColors.textPrimary,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          ),
        ),
        child: child!,
      ),
      selectableDayPredicate: (day, start, end) =>
          !widget.vm.isDateBlocked(day, widget.item),
    );
    if (picked != null) {
      widget.vm.setStartDate(picked.start);
      widget.vm.setEndDate(picked.end);
    }
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: widget.vm.selectedStartTime,
      helpText: 'PICK-UP TIME',
      builder: (context, child) => _timeTheme(child!),
    );
    if (picked != null) widget.vm.setStartTime(picked);
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: widget.vm.selectedEndTime,
      helpText: 'RETURN TIME',
      builder: (context, child) => _timeTheme(child!),
    );
    if (picked != null) widget.vm.setEndTime(picked);
  }

  Widget _timeTheme(Widget child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: AppColors.textPrimary,
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: Colors.white,
            hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            dayPeriodShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final vm = widget.vm;
    final hasStart = vm.selectedStartDate != null;
    final hasEnd = vm.selectedEndDate != null;
    final canBook = hasStart && hasEnd;
    final minAvail = canBook ? vm.minAvailableInRange(item) : item.totalQuantity;
    final alreadyInCart = vm.isInCart(item.id);
    final hasSpecs = item.specOptions.isNotEmpty;
    final specRequired = hasSpecs && vm.selectedSpec.isEmpty;
    final specLabel =
        item.specLabel.isNotEmpty ? item.specLabel : 'Option';
    final canProceed = canBook && minAvail > 0 && !specRequired;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppColors.headerGradient),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 56),
                      Text(_categoryIcon(item.categoryId),
                          style: const TextStyle(fontSize: 56)),
                      const SizedBox(height: 4),
                      Text(
                        item.category,
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_ios_rounded,
                    color: Colors.white, size: 16),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (vm.cartCount > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_rounded,
                            color: Colors.white),
                        onPressed: () => _openCart(context),
                      ),
                      Positioned(
                        right: 4,
                        top: 4,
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
                ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Item header ──────────────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineLarge),
                            const SizedBox(height: 4),
                            Text(
                              '${item.category} • ${item.subcategory}',
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${item.pricePerDay.toStringAsFixed(0)}',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          Text('per day',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Owner info ───────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.secondary,
                          child: Text(
                            item.ownerName.isNotEmpty
                                ? item.ownerName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.ownerName,
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                              Text(
                                canBook
                                    ? '📍 ${item.city}  •  $minAvail avail for selected dates'
                                    : '📍 ${item.city}  •  ${item.totalQuantity}/day',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 8),
                              CallButton(
                                  phone: item.ownerPhone,
                                  label: 'Call Owner'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Description',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 6),
                    Text(item.description,
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.textSecondary)),
                  ],

                  // ── Spec selector (Flipkart-style) ───────────────────────
                  if (hasSpecs) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: specRequired
                              ? AppColors.error.withValues(alpha: 0.5)
                              : AppColors.success.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header row
                          Row(
                            children: [
                              Text(
                                specLabel,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (item.specUnit.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Text(
                                  '(${item.specUnit})',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                              const Spacer(),
                              if (specRequired)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.error
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Select one',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              else
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.check_circle_rounded,
                                        size: 14, color: AppColors.success),
                                    const SizedBox(width: 4),
                                    Text(
                                      vm.selectedSpec,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Option chips
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: item.specOptions.map((opt) {
                              final selected = vm.selectedSpec == opt;
                              return GestureDetector(
                                onTap: () => vm.setSelectedSpec(opt),
                                child: AnimatedContainer(
                                  duration:
                                      const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.primary
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.primary
                                          : Colors.grey.shade300,
                                      width: selected ? 2 : 1,
                                    ),
                                    boxShadow: selected
                                        ? [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.25),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            )
                                          ]
                                        : null,
                                  ),
                                  child: Text(
                                    opt,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // ── Delivery option ──────────────────────────────────────
                  if (item.deliveryAvailable) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: vm.wantsDelivery
                              ? AppColors.success.withValues(alpha: 0.4)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            color: vm.wantsDelivery
                                ? AppColors.success
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Delivery Available',
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                                Text(
                                  'Add ₹${item.deliveryCharge.toStringAsFixed(0)} flat delivery charge',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: vm.wantsDelivery,
                            activeThumbColor: AppColors.success,
                            onChanged: vm.setWantsDelivery,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // ── Booking section ──────────────────────────────────────
                  Text('Booking Date & Time 📅',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),

                  GestureDetector(
                    onTap: _pickDates,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: canBook
                              ? AppColors.primary
                              : Colors.grey.shade300,
                          width: canBook ? 1.5 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child:
                          hasStart ? _DateRangeRow(vm: vm) : _DatePlaceholder(),
                    ),
                  ),

                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          size: 13, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Fully-booked dates are not selectable',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasStart) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _pickDates,
                          child: Text(
                            'Change',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  if (hasStart) ...[
                    const SizedBox(height: 16),
                    _TimePickerRow(
                      label: 'Pick-up Time',
                      icon: Icons.login_rounded,
                      time: vm.selectedStartTime,
                      onTap: _pickStartTime,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 10),
                    _TimePickerRow(
                      label: 'Return Time',
                      icon: Icons.logout_rounded,
                      time: vm.selectedEndTime,
                      onTap: _pickEndTime,
                      color: AppColors.secondary,
                    ),
                  ],

                  const SizedBox(height: 20),

                  // No availability warning
                  if (canBook && minAvail == 0)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event_busy_rounded,
                              color: AppColors.error, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Fully booked for these dates. Try different dates.',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ── Quantity ─────────────────────────────────────────────
                  Row(
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Quantity:',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall),
                            if (canBook)
                              Text(
                                'max $minAvail for these dates',
                                style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColors.textSecondary),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_rounded),
                              onPressed: vm.bookingQuantity > 1
                                  ? () =>
                                      vm.setQuantity(vm.bookingQuantity - 1)
                                  : null,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                '${vm.bookingQuantity}',
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_rounded),
                              onPressed: vm.bookingQuantity < minAvail
                                  ? () =>
                                      vm.setQuantity(vm.bookingQuantity + 1)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    onChanged: vm.setNotes,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Special Instructions (optional)',
                      hintText: 'Any specific requirements...',
                      prefixIcon: Icon(Icons.note_outlined),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Price summary ────────────────────────────────────────
                  if (canBook)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${vm.totalBookingDays}d × ${vm.bookingQuantity} qty × ₹${item.pricePerDay.toStringAsFixed(0)}/day'
                                  '${vm.wantsDelivery && item.deliveryAvailable ? ' + ₹${item.deliveryCharge.toStringAsFixed(0)} delivery' : ''}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ),
                              Text(
                                '₹${_computeTotal(vm, item).toStringAsFixed(0)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.schedule_rounded,
                                  size: 13, color: Colors.white70),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${_fmtDT(vm.selectedStartDate!, vm.selectedStartTime)}  →  ${_fmtDT(vm.selectedEndDate!, vm.selectedEndTime)}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.white
                                          .withValues(alpha: 0.85)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  if (vm.errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              size: 16, color: AppColors.error),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(vm.errorMessage!,
                                style: GoogleFonts.poppins(
                                    fontSize: 12, color: AppColors.error)),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // ── Buttons ──────────────────────────────────────────────
                  Row(
                    children: [
                      // Add to Cart
                      Expanded(
                        child: AppButton(
                          label: alreadyInCart ? 'Update Cart' : 'Add to Cart',
                          isLoading: false,
                          icon: alreadyInCart
                              ? Icons.shopping_cart_rounded
                              : Icons.add_shopping_cart_rounded,
                          color: AppColors.secondary,
                          onTap: canProceed
                              ? () {
                                  vm.addToCart(item);
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          alreadyInCart
                                              ? '${item.name} updated in cart'
                                              : '${item.name} added to cart!',
                                          style: GoogleFonts.poppins(),
                                        ),
                                        backgroundColor: AppColors.secondary,
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                }
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Book Directly
                      Expanded(
                        child: AppButton(
                          label: 'Book Now',
                          isLoading: vm.isBookingBusy,
                          icon: Icons.check_circle_rounded,
                          color: AppColors.primary,
                          onTap: (!canProceed || vm.isBookingBusy)
                              ? null
                              : () async {
                                  final success =
                                      await vm.createBooking(item);
                                  if (success && context.mounted) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(SnackBar(
                                        content: Text(
                                          '✅ Booking sent! Waiting for owner.',
                                          style: GoogleFonts.poppins(),
                                        ),
                                        backgroundColor: AppColors.success,
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 3),
                                      ));
                                    if (context.mounted)
                                      Navigator.pop(context);
                                  }
                                },
                        ),
                      ),
                    ],
                  ),

                  // Hint shown below buttons when something blocks booking
                  if (specRequired || !hasStart)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: Text(
                          specRequired
                              ? '⚠ Please select $specLabel above to continue'
                              : 'Select dates above to enable booking',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: specRequired
                                ? AppColors.error
                                : AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openCart(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CartView(vm: widget.vm),
    );
  }

  double _computeTotal(UserViewModel vm, ItemModel item) {
    final base = vm.calculateTotalAmount(item.pricePerDay);
    final delivery = vm.wantsDelivery && item.deliveryAvailable
        ? item.deliveryCharge
        : 0.0;
    return base + delivery;
  }

  String _categoryIcon(String categoryId) {
    final cat = AppConstants.itemCategories
        .firstWhere((c) => c['id'] == categoryId, orElse: () => {'icon': '📦'});
    return cat['icon'] ?? '📦';
  }

  String _fmtDT(DateTime date, TimeOfDay time) {
    final d = DateFormat('d MMM').format(date);
    final h = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final m = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$d  $h:$m $period';
  }

}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _DatePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.calendar_month_rounded,
              color: AppColors.primary, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tap to Select Dates',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              Text('Choose your from and to dates',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
      ],
    );
  }
}

class _DateRangeRow extends StatelessWidget {
  final UserViewModel vm;
  const _DateRangeRow({required this.vm});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMM yy');
    final dayFmt = DateFormat('EEE');
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FROM',
                  style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      letterSpacing: 1)),
              const SizedBox(height: 2),
              Text(dateFmt.format(vm.selectedStartDate!),
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
              Text(dayFmt.format(vm.selectedStartDate!),
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            vm.selectedEndDate != null ? '${vm.totalBookingDays}d' : '→',
            style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('TO',
                  style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      letterSpacing: 1)),
              const SizedBox(height: 2),
              Text(
                vm.selectedEndDate != null
                    ? dateFmt.format(vm.selectedEndDate!)
                    : '—',
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: vm.selectedEndDate != null
                        ? AppColors.primary
                        : AppColors.textSecondary),
              ),
              if (vm.selectedEndDate != null)
                Text(dayFmt.format(vm.selectedEndDate!),
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimePickerRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final TimeOfDay time;
  final VoidCallback onTap;
  final Color color;

  const _TimePickerRow({
    required this.label,
    required this.icon,
    required this.time,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final h = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final m = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final timeStr = '$h:$m $period';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppColors.textSecondary)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(timeStr,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color)),
            ),
            const SizedBox(width: 6),
            Icon(Icons.edit_rounded,
                size: 14, color: color.withValues(alpha: 0.6)),
          ],
        ),
      ),
    );
  }
}
