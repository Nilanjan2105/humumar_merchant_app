import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../domain/catalogue_models.dart';
import 'providers/catalogue_provider.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key, this.existingItem});

  final CatalogueItem? existingItem;

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _brandCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _discountCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _minQtyCtrl;
  late TextEditingController _maxQtyCtrl;
  late TextEditingController _skuCtrl;
  late TextEditingController _prepTimeCtrl;
  late TextEditingController _descCtrl;

  late ItemCategory _category;
  late ItemUnit _unit;
  late DietaryTag _dietaryTag;
  late bool _specialPrice;
  String? _productImageLabel;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameCtrl = TextEditingController(text: item?.itemName ?? '');
    _brandCtrl = TextEditingController(text: item?.brandName ?? '');
    _priceCtrl = TextEditingController(
      text: item != null ? item.unitPrice.toStringAsFixed(0) : '',
    );
    _discountCtrl = TextEditingController(
      text: item != null ? item.discount.toStringAsFixed(0) : '0',
    );
    _qtyCtrl = TextEditingController(
      text: item != null ? '${item.quantity}' : '10',
    );
    _minQtyCtrl = TextEditingController(
      text: item != null ? '${item.minOrderQty}' : '1',
    );
    _maxQtyCtrl = TextEditingController(
      text: item != null ? '${item.maxOrderQty}' : '10',
    );
    _skuCtrl = TextEditingController(text: item?.sku ?? '');
    _prepTimeCtrl = TextEditingController(
      text: item != null ? '${item.prepTimeMinutes}' : '5',
    );
    _descCtrl = TextEditingController(text: item?.itemDescription ?? '');

    _category = item?.itemCategory ?? ItemCategory.grain;
    _unit = item?.itemUnit ?? ItemUnit.piece;
    _dietaryTag = item?.dietaryTag ?? DietaryTag.veg;
    _specialPrice = item?.isSpecialPrice ?? false;
    _productImageLabel = item?.imageLabel;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _priceCtrl.dispose();
    _discountCtrl.dispose();
    _qtyCtrl.dispose();
    _minQtyCtrl.dispose();
    _maxQtyCtrl.dispose();
    _skuCtrl.dispose();
    _prepTimeCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  double get _computedDiscountedPrice {
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final disc = double.tryParse(_discountCtrl.text.trim()) ?? 0;
    return (price - disc).clamp(0, double.infinity);
  }

  void _saveProduct() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final discount = double.tryParse(_discountCtrl.text.trim()) ?? 0;
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final minQty = int.tryParse(_minQtyCtrl.text.trim()) ?? 1;
    final maxQty = int.tryParse(_maxQtyCtrl.text.trim()) ?? 10;
    final prep = int.tryParse(_prepTimeCtrl.text.trim()) ?? 5;

    final newItem = CatalogueItem(
      id: widget.existingItem?.id ?? DateTime.now().millisecondsSinceEpoch,
      inventoryId: 1,
      itemCategory: _category,
      itemName: _nameCtrl.text.trim(),
      brandName: _brandCtrl.text.trim().isEmpty
          ? 'House Brand'
          : _brandCtrl.text.trim(),
      itemDescription: _descCtrl.text.trim(),
      quantity: qty,
      unitPrice: price,
      discount: discount,
      discountedUnitPrice: (price - discount).clamp(0, double.infinity),
      itemUnit: _unit,
      dietaryTag: _dietaryTag,
      sku: _skuCtrl.text.trim(),
      minOrderQty: minQty,
      maxOrderQty: maxQty,
      prepTimeMinutes: prep,
      isAvailable: qty > 0,
      isSpecialPrice: _specialPrice,
      imageLabel: _productImageLabel,
    );

    final notifier = ref.read(catalogueProvider.notifier);
    if (widget.existingItem != null) {
      notifier.updateProduct(newItem);
    } else {
      notifier.addProduct(newItem);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingItem != null
              ? 'Product updated in catalogue'
              : 'Product added to catalogue',
        ),
        backgroundColor: AppColors.emeraldGreen,
        duration: const Duration(seconds: 1),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingItem != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          isEditing ? 'Edit Product' : 'Add Product',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _saveProduct,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: AppDimensions.roundedMd,
                ),
              ),
              child: const Text(
                'Save',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          child: Column(
            children: [
              // Card 1: Product Info
              _FormSectionCard(
                title: 'Product',
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Product Name *',
                      hintText: 'Enter product name',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Product name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _brandCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Brand',
                      hintText: 'e.g. Amul, Tata, Aashirvaad',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ItemCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Product Category *',
                    ),
                    items: ItemCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text('${c.label} (${c.dbEnumValue})'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Dietary / Product Type',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: DietaryTag.values.map((tag) {
                      return Expanded(
                        child: RadioListTile<DietaryTag>(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeColor: AppColors.primary,
                          title: Text(
                            tag.label,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          value: tag,
                          groupValue: _dietaryTag,
                          onChanged: (v) {
                            if (v != null) setState(() => _dietaryTag = v);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Card 2: Pricing
              _FormSectionCard(
                title: 'Price',
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Special Price Offer',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Switch(
                        value: _specialPrice,
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.primary,
                        onChanged: (v) => setState(() => _specialPrice = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Original Price (₹) *',
                            hintText: '0',
                          ),
                          validator: (v) {
                            final p = double.tryParse((v ?? '').trim());
                            if (p == null || p <= 0) {
                              return 'Enter valid price';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _discountCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Discount (₹)',
                            hintText: '0',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldTint,
                      borderRadius: AppDimensions.roundedMd,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Final Discounted Price',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                color: AppColors.emeraldGreen,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        Text(
                          '₹${_computedDiscountedPrice.toStringAsFixed(0)}',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: AppColors.emeraldGreen,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Card 3: Inventory & Units
              _FormSectionCard(
                title: 'Inventory',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _qtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stock Quantity *',
                          ),
                          validator: (v) {
                            if (int.tryParse((v ?? '').trim()) == null) {
                              return 'Required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<ItemUnit>(
                          initialValue: _unit,
                          decoration: const InputDecoration(
                            labelText: 'Unit *',
                          ),
                          items: ItemUnit.values
                              .map(
                                (u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(u.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _unit = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _minQtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Min Qty / Order *',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _maxQtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Max Qty / Order',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _skuCtrl,
                          decoration: const InputDecoration(
                            labelText: 'SKU',
                            hintText: 'Enter SKU',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _prepTimeCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Prep Time (mins)',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Card 4: Description & Image
              _FormSectionCard(
                title: 'Description & Media',
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Description (max 150 chars)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      TextButton.icon(
                        onPressed: () {
                          final name = _nameCtrl.text.trim().isEmpty
                              ? 'Fresh store item'
                              : _nameCtrl.text.trim();
                          setState(() {
                            _descCtrl.text =
                                'High quality $name packed fresh for quick hyperlocal delivery.';
                          });
                        },
                        icon: const Icon(Icons.auto_awesome_outlined, size: 15),
                        label: const Text('Quick Fill'),
                      ),
                    ],
                  ),
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 3,
                    maxLength: 150,
                    decoration: const InputDecoration(
                      hintText: 'Enter product description',
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => setState(() {
                      _productImageLabel = _productImageLabel == null
                          ? 'product_photo_preview.jpg'
                          : null;
                    }),
                    borderRadius: AppDimensions.roundedMd,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      decoration: BoxDecoration(
                        color: _productImageLabel != null
                            ? AppColors.emeraldTint
                            : AppColors.surfaceContainerLow,
                        borderRadius: AppDimensions.roundedMd,
                        border: Border.all(
                          color: _productImageLabel != null
                              ? AppColors.emeraldGreen
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _productImageLabel != null
                                ? Icons.check_circle_outline_rounded
                                : Icons.add_photo_alternate_outlined,
                            size: 28,
                            color: _productImageLabel != null
                                ? AppColors.emeraldGreen
                                : AppColors.primary,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _productImageLabel ?? 'Upload Product Image',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: _productImageLabel != null
                                      ? AppColors.emeraldGreen
                                      : AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveProduct,
                child: Text(isEditing ? 'Update Product' : 'Save Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
