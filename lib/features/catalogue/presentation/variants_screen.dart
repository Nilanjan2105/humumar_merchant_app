import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../domain/catalogue_models.dart';
import 'providers/catalogue_provider.dart';

class VariantsScreen extends ConsumerStatefulWidget {
  const VariantsScreen({super.key});

  @override
  ConsumerState<VariantsScreen> createState() => _VariantsScreenState();
}

class _VariantsScreenState extends ConsumerState<VariantsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openAddVariantSheet() {
    final nameCtrl = TextEditingController();
    bool isMultiSelect = false;
    final rows = <({TextEditingController label, TextEditingController price})>[
      (label: TextEditingController(), price: TextEditingController()),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add Variants / Add-ons',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty) return;
                        final parsedOptions = rows
                            .where((r) => r.label.text.trim().isNotEmpty)
                            .map(
                              (r) => VariantOption(
                                label: r.label.text.trim(),
                                price: double.tryParse(r.price.text.trim()) ?? 0,
                              ),
                            )
                            .toList();
                        if (parsedOptions.isEmpty) return;

                        ref.read(catalogueProvider.notifier).addVariantGroup(
                              VariantGroup(
                                id: 'var-${DateTime.now().millisecondsSinceEpoch}',
                                name: nameCtrl.text.trim(),
                                isMultiSelect: isMultiSelect,
                                options: parsedOptions,
                              ),
                            );
                        Navigator.of(sheetCtx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Variant group saved'),
                            backgroundColor: AppColors.emeraldGreen,
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(84, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: const Text('Save'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Variants / Add-on Name *',
                    hintText: 'e.g. Pack Size, Carry Bag',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Selection Type',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.primary,
                        title: const Text('Single Select'),
                        value: false,
                        groupValue: isMultiSelect,
                        onChanged: (v) =>
                            setSheetState(() => isMultiSelect = v ?? false),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.primary,
                        title: const Text('Multi Select'),
                        value: true,
                        groupValue: isMultiSelect,
                        onChanged: (v) =>
                            setSheetState(() => isMultiSelect = v ?? true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (int i = 0; i < rows.length; i++) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: AppDimensions.roundedMd,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: rows[i].label,
                            decoration: const InputDecoration(
                              labelText: 'Option',
                              hintText: 'e.g. 1 KG',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: rows[i].price,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Price (₹)',
                              hintText: '0',
                            ),
                          ),
                        ),
                        if (rows.length > 1)
                          IconButton(
                            onPressed: () =>
                                setSheetState(() => rows.removeAt(i)),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                TextButton.icon(
                  onPressed: () => setSheetState(
                    () => rows.add(
                      (
                        label: TextEditingController(),
                        price: TextEditingController(),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Option Row'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = ref.watch(catalogueProvider);
    final notifier = ref.read(catalogueProvider.notifier);
    final q = _searchCtrl.text.trim().toLowerCase();

    final groups = catalogue.variants.where((g) {
      if (q.isEmpty) return true;
      return g.name.toLowerCase().contains(q) ||
          g.options.any((o) => o.label.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          'Add-ons & Variants',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _openAddVariantSheet,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: AppDimensions.roundedMd,
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Add new',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surfaceContainerLowest,
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search Add-ons & Variants',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: groups.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'No Add-ons To Display',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: _openAddVariantSheet,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(160, 44),
                          ),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add new'),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    itemCount: groups.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: AppDimensions.roundedLg,
                          border: Border.all(color: AppColors.borderLight),
                          boxShadow: AppDimensions.shadowCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    group.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.tertiaryFixed,
                                    borderRadius: AppDimensions.roundedFull,
                                  ),
                                  child: Text(
                                    group.isMultiSelect
                                        ? 'Multi Select'
                                        : 'Single Select',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.tertiary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      notifier.deleteVariantGroup(group.id),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.error,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: group.options.map((opt) {
                                return Chip(
                                  backgroundColor:
                                      AppColors.surfaceContainerLow,
                                  side: const BorderSide(
                                    color: AppColors.borderLight,
                                  ),
                                  label: Text(
                                    '${opt.label} • ₹${opt.price.toStringAsFixed(0)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
