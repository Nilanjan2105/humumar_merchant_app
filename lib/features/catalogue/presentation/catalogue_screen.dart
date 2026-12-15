import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/merchant_home_header.dart';
import '../../merchant/presentation/providers/merchant_provider.dart';
import 'providers/catalogue_provider.dart';

class CatalogueScreen extends ConsumerWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(merchantAccountProvider);
    final catalogue = ref.watch(catalogueProvider);
    final lowStockItems =
        catalogue.items.where((i) => i.isLowStock || i.isOutOfStock).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          MerchantHomeHeader(
            subtitle: account.address.formattedSummary,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Store Catalogue',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage products, categories, variants & stock levels',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),

                  // 2x2 Catalogue Navigation Grid (adapted from reference)
                  Row(
                    children: [
                      Expanded(
                        child: _CatalogueHubCard(
                          icon: Icons.shopping_bag_outlined,
                          iconBg: AppColors.primaryFixed,
                          iconColor: AppColors.primary,
                          title: 'All Products',
                          subtitle: '${catalogue.items.length} items',
                          onTap: () => context.push('/catalogue/products'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CatalogueHubCard(
                          icon: Icons.category_outlined,
                          iconBg: AppColors.pendingAmberBg,
                          iconColor: AppColors.pendingAmberText,
                          title: 'Categories',
                          subtitle: '${catalogue.categories.length} groups',
                          onTap: () => context.push('/catalogue/categories'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _CatalogueHubCard(
                          icon: Icons.add_circle_outline_rounded,
                          iconBg: AppColors.tertiaryFixed,
                          iconColor: AppColors.tertiary,
                          title: 'Add-ons',
                          subtitle: '${catalogue.variants.length} variant sets',
                          onTap: () => context.push('/catalogue/variants'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CatalogueHubCard(
                          icon: Icons.inventory_2_outlined,
                          iconBg: AppColors.emeraldTint,
                          iconColor: AppColors.emeraldGreen,
                          title: 'Inventory',
                          subtitle: '${catalogue.totalStockUnits} total units',
                          onTap: () => context.push('/catalogue/inventory'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Quick Add Product CTA Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppDimensions.roundedLg,
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppDimensions.shadowCard,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed.withValues(alpha: 0.6),
                            borderRadius: AppDimensions.roundedMd,
                          ),
                          child: const Icon(
                            Icons.add_business_outlined,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add New Catalogue Item',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Set price, unit (Piece/KG/Gram/Litre) & stock',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () =>
                              context.push('/catalogue/products/add'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(84, 40),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: const Text('+ Add'),
                        ),
                      ],
                    ),
                  ),

                  if (lowStockItems.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Stock Alerts (${lowStockItems.length})',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/catalogue/inventory'),
                          child: Text(
                            'Manage Stock →',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Material(
                      color: AppColors.surfaceContainerLowest,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedLg,
                        side: const BorderSide(color: AppColors.borderLight),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (int i = 0; i < lowStockItems.length; i++) ...[
                            ListTile(
                              onTap: () => context.push('/catalogue/inventory'),
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: lowStockItems[i].isOutOfStock
                                      ? AppColors.errorContainer
                                      : AppColors.pendingAmberBg,
                                  borderRadius: AppDimensions.roundedDefault,
                                ),
                                child: Icon(
                                  Icons.warning_amber_rounded,
                                  size: 20,
                                  color: lowStockItems[i].isOutOfStock
                                      ? AppColors.error
                                      : AppColors.pendingAmberText,
                                ),
                              ),
                              title: Text(
                                lowStockItems[i].itemName,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${lowStockItems[i].brandName} • ${lowStockItems[i].itemCategory.label}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: lowStockItems[i].isOutOfStock
                                      ? AppColors.errorContainer
                                      : AppColors.pendingAmberBg,
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                                child: Text(
                                  lowStockItems[i].isOutOfStock
                                      ? 'Out of Stock'
                                      : '${lowStockItems[i].quantity} ${lowStockItems[i].itemUnit.label}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: lowStockItems[i].isOutOfStock
                                            ? AppColors.error
                                            : AppColors.pendingAmberText,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                            ),
                            if (i < lowStockItems.length - 1)
                              const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogueHubCard extends StatelessWidget {
  const _CatalogueHubCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppDimensions.roundedLg,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
