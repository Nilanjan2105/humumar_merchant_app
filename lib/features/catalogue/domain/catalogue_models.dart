// Domain models mapped to `inventory` and `items` tables in Hamumar.pdf,
// including `ITEM_CATEGORY` and `UNITS` enums, plus catalogue categories and
// variant/add-on groups.

enum ItemCategory {
  spices('GROCERY.SPICES', 'Spices'),
  grain('GROCERY.GRAIN', 'Grains & Atta'),
  oil('GROCERY.OIL', 'Cooking Oil'),
  softDrinks('GROCERY.SOFT_DRINKS', 'Beverages'),
  iceCream('GROCERY.ICE_CREAM', 'Ice Cream'),
  dairy('GROCERY.DAIRY', 'Dairy & Bread'),
  other('GROCERY.*', 'General Grocery');

  const ItemCategory(this.dbEnumValue, this.label);
  final String dbEnumValue;
  final String label;
}

enum ItemUnit {
  piece('PIECE', 'Piece'),
  kg('KG', 'KG'),
  gram('GRAM', 'Gram'),
  litre('LITRE', 'Litre');

  const ItemUnit(this.dbEnumValue, this.label);
  final String dbEnumValue;
  final String label;
}

enum DietaryTag {
  veg('Veg'),
  nonVeg('Non-Veg'),
  none('None');

  const DietaryTag(this.label);
  final String label;
}

/// Maps to `items` joined with `inventory` in Hamumar.pdf.
class CatalogueItem {
  const CatalogueItem({
    required this.id,
    required this.inventoryId,
    required this.itemCategory,
    required this.itemName,
    required this.brandName,
    required this.itemDescription,
    required this.quantity,
    required this.unitPrice,
    required this.discount,
    required this.discountedUnitPrice,
    required this.itemUnit,
    this.dietaryTag = DietaryTag.veg,
    this.sku = '',
    this.minOrderQty = 1,
    this.maxOrderQty = 10,
    this.prepTimeMinutes = 5,
    this.isAvailable = true,
    this.isSpecialPrice = false,
    this.imageLabel,
  });

  final int id;
  final int inventoryId;
  final ItemCategory itemCategory;
  final String itemName;
  final String brandName;
  final String itemDescription;
  final int quantity;
  final double unitPrice;
  final double discount;
  final double discountedUnitPrice;
  final ItemUnit itemUnit;
  final DietaryTag dietaryTag;
  final String sku;
  final int minOrderQty;
  final int maxOrderQty;
  final int prepTimeMinutes;
  final bool isAvailable;
  final bool isSpecialPrice;
  final String? imageLabel;

  bool get isOutOfStock => quantity <= 0;
  bool get isLowStock => quantity > 0 && quantity <= 8;

  CatalogueItem copyWith({
    ItemCategory? itemCategory,
    String? itemName,
    String? brandName,
    String? itemDescription,
    int? quantity,
    double? unitPrice,
    double? discount,
    double? discountedUnitPrice,
    ItemUnit? itemUnit,
    DietaryTag? dietaryTag,
    String? sku,
    int? minOrderQty,
    int? maxOrderQty,
    int? prepTimeMinutes,
    bool? isAvailable,
    bool? isSpecialPrice,
    String? imageLabel,
  }) {
    return CatalogueItem(
      id: id,
      inventoryId: inventoryId,
      itemCategory: itemCategory ?? this.itemCategory,
      itemName: itemName ?? this.itemName,
      brandName: brandName ?? this.brandName,
      itemDescription: itemDescription ?? this.itemDescription,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      discountedUnitPrice: discountedUnitPrice ?? this.discountedUnitPrice,
      itemUnit: itemUnit ?? this.itemUnit,
      dietaryTag: dietaryTag ?? this.dietaryTag,
      sku: sku ?? this.sku,
      minOrderQty: minOrderQty ?? this.minOrderQty,
      maxOrderQty: maxOrderQty ?? this.maxOrderQty,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      isAvailable: isAvailable ?? this.isAvailable,
      isSpecialPrice: isSpecialPrice ?? this.isSpecialPrice,
      imageLabel: imageLabel ?? this.imageLabel,
    );
  }
}

class StoreCategoryEntry {
  const StoreCategoryEntry({
    required this.id,
    required this.name,
    required this.description,
    this.linkedEnum,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String description;
  final ItemCategory? linkedEnum;
  final bool isActive;

  StoreCategoryEntry copyWith({
    String? name,
    String? description,
    bool? isActive,
  }) {
    return StoreCategoryEntry(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      linkedEnum: linkedEnum,
      isActive: isActive ?? this.isActive,
    );
  }
}

class VariantOption {
  const VariantOption({
    required this.label,
    required this.price,
  });

  final String label;
  final double price;
}

class VariantGroup {
  const VariantGroup({
    required this.id,
    required this.name,
    required this.isMultiSelect,
    required this.options,
  });

  final String id;
  final String name;
  final bool isMultiSelect;
  final List<VariantOption> options;
}
