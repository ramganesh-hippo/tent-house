// lib/views/owner/add_item_view.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/owner_view_model.dart';
import '../../data/models/item_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../shared/widgets/app_widgets.dart';

class AddItemView extends StatelessWidget {
  final OwnerViewModel vm;
  final bool isEdit;
  final ItemModel? editingItem;

  const AddItemView({
    super.key,
    required this.vm,
    this.isEdit = false,
    this.editingItem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.95,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
            decoration: const BoxDecoration(
              gradient: AppColors.ownerGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Row(
              children: [
                Text(
                  isEdit ? '✏️ Edit Item' : '➕ Add New Item',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () {
                    vm.clearForm();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: ListenableBuilder(
              listenable: vm,
              builder: (context, _) => SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Category ──────────────────────────────────────────
                    _label('Category / श्रेणी *'),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 90,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AppConstants.itemCategories.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 10),
                        itemBuilder: (context, i) {
                          final cat = AppConstants.itemCategories[i];
                          final isSelected =
                              vm.selectedCategoryId == cat['id'];
                          return GestureDetector(
                            onTap: () =>
                                vm.setCategory(cat['id']!, cat['name']!),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 72,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.secondary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.secondary
                                      : Colors.grey.shade200,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(cat['icon']!,
                                      style: const TextStyle(fontSize: 24)),
                                  const SizedBox(height: 4),
                                  Text(
                                    (cat['name'] as String)
                                        .split('/')
                                        .first
                                        .trim(),
                                    style: GoogleFonts.poppins(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Subcategory ───────────────────────────────────────
                    _label('Subcategory / प्रकार *'),
                    const SizedBox(height: 8),
                    Builder(builder: (context) {
                      final cat = AppConstants.itemCategories.firstWhere(
                        (c) => c['id'] == vm.selectedCategoryId,
                        orElse: () => {'subcategories': <String>[]},
                      );
                      final subs =
                          (cat['subcategories'] as List<String>?) ?? [];
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: subs
                            .map((sub) => FilterChip(
                                  label: Text(sub),
                                  selected: vm.selectedSubcategory == sub,
                                  onSelected: (_) =>
                                      vm.setSubcategory(sub),
                                  selectedColor:
                                      AppColors.secondary.withValues(alpha: 0.2),
                                  checkmarkColor: AppColors.secondary,
                                  labelStyle:
                                      GoogleFonts.poppins(fontSize: 12),
                                ))
                            .toList(),
                      );
                    }),

                    const SizedBox(height: 16),

                    // ── Item Name ─────────────────────────────────────────
                    TextField(
                      controller: vm.itemNameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Item Name *',
                        hintText: 'e.g. Large Wedding Tent, Steel Chair Set',
                        prefixIcon: Icon(Icons.label_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ── Description ───────────────────────────────────────
                    TextField(
                      controller: vm.descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Add details about size, condition, etc.',
                        prefixIcon: Icon(Icons.description_outlined),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ── Price & Quantity ──────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: vm.priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Price / Day *',
                              hintText: '500',
                              prefixIcon: Icon(Icons.currency_rupee_rounded),
                              prefixText: '₹ ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: vm.quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Total Qty *',
                              hintText: '10',
                              prefixIcon: Icon(Icons.numbers_rounded),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Unit info
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              size: 14, color: AppColors.info),
                          const SizedBox(width: 8),
                          Text(
                            'Unit: ${vm.selectedUnit}  •  Price is per day basis',
                            style: GoogleFonts.poppins(
                                fontSize: 11, color: AppColors.info),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    _divider('Specifications (Optional)'),
                    const SizedBox(height: 12),

                    // ── Spec Type ─────────────────────────────────────────
                    _label('Does this item have size/weight variants?'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _specTypeChip(context, 'none', 'No Variants', Icons.block_rounded),
                        _specTypeChip(context, 'size', 'Size (ft/m)', Icons.straighten_rounded),
                        _specTypeChip(context, 'weight', 'Weight (kg)', Icons.fitness_center_rounded),
                        _specTypeChip(context, 'volume', 'Volume (litre)', Icons.water_drop_outlined),
                        _specTypeChip(context, 'custom', 'Custom', Icons.tune_rounded),
                      ],
                    ),

                    if (vm.specType != 'none') ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: vm.specLabelController,
                              decoration: const InputDecoration(
                                labelText: 'Label',
                                hintText: 'e.g. Size, Weight',
                                prefixIcon: Icon(Icons.label_outline_rounded),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: vm.specUnitController,
                              decoration: const InputDecoration(
                                labelText: 'Unit',
                                hintText: 'e.g. ft, kg, litre',
                                prefixIcon: Icon(Icons.square_foot_rounded),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _label('Add Options'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: vm.specOptionController,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                hintText: vm.specType == 'size'
                                    ? 'e.g. 10×20, 20×30'
                                    : vm.specType == 'weight'
                                        ? 'e.g. 5kg, 10kg'
                                        : 'e.g. Small, Medium, Large',
                                prefixIcon: const Icon(Icons.add_circle_outline_rounded),
                              ),
                              onSubmitted: (_) => vm.addSpecOption(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: vm.addSpecOption,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                      if (vm.specOptions.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: vm.specOptions
                              .map((opt) => Chip(
                                    label: Text(opt,
                                        style:
                                            GoogleFonts.poppins(fontSize: 12)),
                                    deleteIcon: const Icon(Icons.close_rounded,
                                        size: 16),
                                    onDeleted: () =>
                                        vm.removeSpecOption(opt),
                                    backgroundColor:
                                        AppColors.secondary.withValues(alpha: 0.1),
                                    side: BorderSide(
                                        color: AppColors.secondary
                                            .withValues(alpha: 0.3)),
                                  ))
                              .toList(),
                        ),
                      ],
                    ],

                    const SizedBox(height: 20),
                    _divider('Delivery (Optional)'),
                    const SizedBox(height: 12),

                    // ── Delivery toggle ───────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_shipping_outlined,
                              color: AppColors.secondary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Offer Delivery',
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                                Text('Charge a flat fee for delivery',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Switch(
                            value: vm.deliveryAvailable,
                            activeThumbColor: AppColors.secondary,
                            onChanged: vm.setDeliveryAvailable,
                          ),
                        ],
                      ),
                    ),
                    if (vm.deliveryAvailable) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: vm.deliveryChargeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Delivery Charge (flat fee per booking) *',
                          hintText: '200',
                          prefixIcon: Icon(Icons.currency_rupee_rounded),
                          prefixText: '₹ ',
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    _divider('Location'),
                    const SizedBox(height: 12),

                    // ── City ──────────────────────────────────────────────
                    _label('City / शहर *'),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: vm.itemCityController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              hintText: 'e.g. Hyderabad, Vijayawada',
                              prefixIcon: Icon(Icons.location_city_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: AppColors.ownerGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextButton.icon(
                            onPressed: vm.locationLoading
                                ? null
                                : () => vm.fetchItemLocation(),
                            icon: vm.locationLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.my_location_rounded,
                                    size: 18, color: Colors.white),
                            label: Text(
                              vm.locationLoading ? '...' : 'GPS',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '📍 Tap GPS to auto-fill your current city',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),

                    const SizedBox(height: 24),

                    if (vm.errorMessage != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          vm.errorMessage!,
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.error),
                        ),
                      ),

                    AppButton(
                      label: isEdit ? 'Update Item' : 'Add Item to Inventory',
                      isLoading: vm.isBusy,
                      color: AppColors.secondary,
                      icon: Icons.check_rounded,
                      onTap: () async {
                        final success = isEdit && editingItem != null
                            ? await vm.updateItemFromForm(editingItem!)
                            : await vm.addItem();
                        if (success && context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEdit
                                    ? 'Item updated successfully! ✅'
                                    : 'Item added successfully! ✅',
                                style: GoogleFonts.poppins(),
                              ),
                              backgroundColor: AppColors.success,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _specTypeChip(
      BuildContext context, String type, String label, IconData icon) {
    final isSelected = vm.specType == type;
    return GestureDetector(
      onTap: () => vm.setSpecType(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondary
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.secondary
                : Colors.grey.shade200,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color: isSelected ? Colors.white : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider(String title) => Row(
        children: [
          Expanded(child: Divider(color: Colors.grey.shade200)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              title,
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary),
            ),
          ),
          Expanded(child: Divider(color: Colors.grey.shade200)),
        ],
      );

  Widget _label(String text) => Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      );
}
