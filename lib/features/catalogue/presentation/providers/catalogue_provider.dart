import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/catalogue_models.dart';

class CatalogueState {
  const CatalogueState({
    required this.items,
    required this.categories,
    required this.variants,
  });

  final List<CatalogueItem> items;
  final List<StoreCategoryEntry> categories;
  final List<VariantGroup> variants;

  int get totalStockUnits =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get lowStockCount => items.where((i) => i.isLowStock).length;

  int get outOfStockCount => items.where((i) => i.isOutOfStock).length;

  CatalogueState copyWith({
    List<CatalogueItem>? items,
    List<StoreCategoryEntry>? categories,
    List<VariantGroup>? variants,
  }) {
    return CatalogueState(
      items: items ?? this.items,
      categories: categories ?? this.categories,
      variants: variants ?? this.variants,
    );
  }
}

class CatalogueNotifier extends StateNotifier<CatalogueState> {
  CatalogueNotifier() : super(_initialState());

  static CatalogueState _initialState() {
    return const CatalogueState(
      items: [
        CatalogueItem(
          id: 101,
          inventoryId: 1,
          itemCategory: ItemCategory.grain,
          itemName: 'Aashirvaad Shudh Chakki Atta',
          brandName: 'Aashirvaad',
          itemDescription: '100% whole wheat chakki atta, 5 KG family pack.',
          quantity: 28,
          unitPrice: 290,
          discount: 25,
          discountedUnitPrice: 265,
          itemUnit: ItemUnit.kg,
          dietaryTag: DietaryTag.veg,
          sku: 'HM-GRN-101',
          prepTimeMinutes: 3,
        ),
        CatalogueItem(
          id: 102,
          inventoryId: 1,
          itemCategory: ItemCategory.dairy,
          itemName: 'Amul Taaza Toned Milk',
          brandName: 'Amul',
          itemDescription: 'Fresh pasteurised toned milk tetra pack.',
          quantity: 6,
          unitPrice: 60,
          discount: 4,
          discountedUnitPrice: 56,
          itemUnit: ItemUnit.litre,
          dietaryTag: DietaryTag.veg,
          sku: 'HM-DRY-102',
          prepTimeMinutes: 2,
        ),
        CatalogueItem(
          id: 103,
          inventoryId: 1,
          itemCategory: ItemCategory.spices,
          itemName: 'MDH Deggi Mirch & Garam Masala',
          brandName: 'MDH',
          itemDescription: 'Aromatic pure spice blend for Indian curries.',
          quantity: 19,
          unitPrice: 90,
          discount: 8,
          discountedUnitPrice: 82,
          itemUnit: ItemUnit.gram,
          dietaryTag: DietaryTag.veg,
          sku: 'HM-SPC-103',
          prepTimeMinutes: 2,
        ),
        CatalogueItem(
          id: 104,
          inventoryId: 1,
          itemCategory: ItemCategory.oil,
          itemName: 'Fortune Sunlite Refined Oil',
          brandName: 'Fortune',
          itemDescription: 'Light & healthy sunflower oil pouch 1 Litre.',
          quantity: 14,
          unitPrice: 165,
          discount: 17,
          discountedUnitPrice: 148,
          itemUnit: ItemUnit.litre,
          dietaryTag: DietaryTag.veg,
          sku: 'HM-OIL-104',
          prepTimeMinutes: 3,
        ),
        CatalogueItem(
          id: 105,
          inventoryId: 1,
          itemCategory: ItemCategory.softDrinks,
          itemName: 'Real Fruit Power Mango Juice',
          brandName: 'Real',
          itemDescription: 'Rich Alphonso mango nectar beverage pack.',
          quantity: 4,
          unitPrice: 120,
          discount: 10,
          discountedUnitPrice: 110,
          itemUnit: ItemUnit.litre,
          dietaryTag: DietaryTag.veg,
          sku: 'HM-BEV-105',
          prepTimeMinutes: 2,
        ),
        CatalogueItem(
          id: 106,
          inventoryId: 1,
          itemCategory: ItemCategory.iceCream,
          itemName: 'Kwality Wall\'s Belgian Chocolate Tub',
          brandName: 'Kwality Wall\'s',
          itemDescription: 'Rich Belgian chocolate frozen dessert tub.',
          quantity: 0,
          unitPrice: 270,
          discount: 25,
          discountedUnitPrice: 245,
          itemUnit: ItemUnit.piece,
          dietaryTag: DietaryTag.veg,
          sku: 'HM-ICE-106',
          prepTimeMinutes: 2,
          isAvailable: false,
        ),
      ],
      categories: [
        StoreCategoryEntry(
          id: 'cat-1',
          name: 'Grains & Atta',
          description: 'Wheat flour, basmati rice, pulses & daily staples',
          linkedEnum: ItemCategory.grain,
        ),
        StoreCategoryEntry(
          id: 'cat-2',
          name: 'Dairy & Bread',
          description: 'Milk, butter, paneer, curd & fresh bakery items',
          linkedEnum: ItemCategory.dairy,
        ),
        StoreCategoryEntry(
          id: 'cat-3',
          name: 'Spices & Masalas',
          description: 'Whole spices, powders & regional curry masalas',
          linkedEnum: ItemCategory.spices,
        ),
        StoreCategoryEntry(
          id: 'cat-4',
          name: 'Cooking Oil',
          description: 'Mustard, sunflower, rice bran & cold-pressed oils',
          linkedEnum: ItemCategory.oil,
        ),
        StoreCategoryEntry(
          id: 'cat-5',
          name: 'Beverages',
          description: 'Juices, soft drinks, energy & hydration packs',
          linkedEnum: ItemCategory.softDrinks,
        ),
        StoreCategoryEntry(
          id: 'cat-6',
          name: 'Ice Cream',
          description: 'Family tubs, cones & frozen desserts',
          linkedEnum: ItemCategory.iceCream,
        ),
      ],
      variants: [
        VariantGroup(
          id: 'var-1',
          name: 'Pack Weight',
          isMultiSelect: false,
          options: [
            VariantOption(label: '500 Gram', price: 65),
            VariantOption(label: '1 KG', price: 120),
            VariantOption(label: '5 KG', price: 290),
          ],
        ),
        VariantGroup(
          id: 'var-2',
          name: 'Gift / Eco Carry Bag',
          isMultiSelect: true,
          options: [
            VariantOption(label: 'Cloth Carry Bag', price: 15),
            VariantOption(label: 'Ice Pack Insulation', price: 10),
          ],
        ),
      ],
    );
  }

  void addProduct(CatalogueItem item) {
    state = state.copyWith(items: [item, ...state.items]);
  }

  void updateProduct(CatalogueItem updatedItem) {
    state = state.copyWith(
      items: state.items
          .map((i) => i.id == updatedItem.id ? updatedItem : i)
          .toList(),
    );
  }

  void deleteProduct(int id) {
    state = state.copyWith(
      items: state.items.where((i) => i.id != id).toList(),
    );
  }

  void toggleProductAvailability(int id) {
    state = state.copyWith(
      items: state.items
          .map((i) => i.id == id ? i.copyWith(isAvailable: !i.isAvailable) : i)
          .toList(),
    );
  }

  void adjustStock(int id, int delta) {
    state = state.copyWith(
      items: state.items.map((item) {
        if (item.id != id) return item;
        final nextQty = (item.quantity + delta).clamp(0, 9999);
        return item.copyWith(
          quantity: nextQty,
          isAvailable: nextQty > 0 ? item.isAvailable : false,
        );
      }).toList(),
    );
  }

  void addCategory({required String name, required String description}) {
    final entry = StoreCategoryEntry(
      id: 'cat-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim(),
      linkedEnum: ItemCategory.other,
    );
    state = state.copyWith(categories: [entry, ...state.categories]);
  }

  void toggleCategoryActive(String id) {
    state = state.copyWith(
      categories: state.categories
          .map((c) => c.id == id ? c.copyWith(isActive: !c.isActive) : c)
          .toList(),
    );
  }

  void addVariantGroup(VariantGroup group) {
    state = state.copyWith(variants: [group, ...state.variants]);
  }

  void deleteVariantGroup(String id) {
    state = state.copyWith(
      variants: state.variants.where((v) => v.id != id).toList(),
    );
  }
}

final catalogueProvider =
    StateNotifierProvider<CatalogueNotifier, CatalogueState>((ref) {
  return CatalogueNotifier();
});
