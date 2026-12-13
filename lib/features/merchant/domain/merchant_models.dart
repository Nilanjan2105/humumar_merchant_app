/// Domain models mapped to the Humumar backend database schema (`Hamumar.pdf`):
/// - `merchant_user` (`marchent_user` in diagram)
/// - `shop`
/// - `address`
/// - `user_login_session`
enum ShopCategory {
  grocery('GROCERRY', 'Grocery'),
  clothing('CLOTHING', 'Clothing');

  const ShopCategory(this.dbEnumValue, this.label);

  /// Exact enum value defined in Hamumar.pdf (`SHOP_CATEGORY`).
  final String dbEnumValue;
  final String label;
}

enum VerificationStatus {
  pending('Pending'),
  verified('Verified'),
  rejected('Action Needed');

  const VerificationStatus(this.label);
  final String label;
}

/// Maps to `merchant_user` (`marchent_user`) table.
class MerchantUser {
  const MerchantUser({
    required this.id,
    required this.fullname,
    required this.email,
    required this.mobile,
    this.active = true,
    this.emailVerifiedStatus = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String fullname;
  final String email;
  final String mobile;
  final bool active;
  final bool emailVerifiedStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get initials {
    final parts = fullname.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  MerchantUser copyWith({
    String? fullname,
    String? email,
    String? mobile,
    bool? active,
    bool? emailVerifiedStatus,
    DateTime? updatedAt,
  }) {
    return MerchantUser(
      id: id,
      fullname: fullname ?? this.fullname,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      active: active ?? this.active,
      emailVerifiedStatus: emailVerifiedStatus ?? this.emailVerifiedStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Maps to `shop` table (plus recommended `shop_name`, `shop_description`,
/// `logo_url`, `is_open`, `opening_time`, `closing_time`).
class MerchantShop {
  const MerchantShop({
    required this.id,
    required this.merchantUserId,
    required this.shopName,
    required this.shopCategory,
    this.shopDescription = '',
    this.logoLabel,
    this.shopImageLabel,
    required this.addressId,
    this.isOpen = true,
    this.openingTime = '08:00 AM',
    this.closingTime = '10:00 PM',
  });

  final int id;
  final String merchantUserId;
  final String shopName;
  final ShopCategory shopCategory;
  final String shopDescription;
  final String? logoLabel;
  final String? shopImageLabel;
  final int addressId;
  final bool isOpen;
  final String openingTime;
  final String closingTime;

  MerchantShop copyWith({
    String? shopName,
    ShopCategory? shopCategory,
    String? shopDescription,
    String? logoLabel,
    String? shopImageLabel,
    bool? isOpen,
    String? openingTime,
    String? closingTime,
  }) {
    return MerchantShop(
      id: id,
      merchantUserId: merchantUserId,
      shopName: shopName ?? this.shopName,
      shopCategory: shopCategory ?? this.shopCategory,
      shopDescription: shopDescription ?? this.shopDescription,
      logoLabel: logoLabel ?? this.logoLabel,
      shopImageLabel: shopImageLabel ?? this.shopImageLabel,
      addressId: addressId,
      isOpen: isOpen ?? this.isOpen,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
    );
  }
}

/// Maps to `address` table (`state`, `district`, `city`, `locality`, `pincode`,
/// `digipin`, `landmark`, `point_geom`, `zone_id`, `user_id`).
class MerchantAddress {
  const MerchantAddress({
    required this.id,
    required this.userId,
    required this.state,
    required this.district,
    required this.city,
    required this.locality,
    required this.pincode,
    this.digipin = '',
    this.landmark = '',
    this.latitude = 22.5726,
    this.longitude = 88.3639,
    this.zoneId = 101,
  });

  final int id;
  final String userId;
  final String state;
  final String district;
  final String city;
  final String locality;
  final String pincode;
  final String digipin;
  final String landmark;
  final double latitude;
  final double longitude;
  final int zoneId;

  String get formattedSummary => '$city, $state - $pincode';

  String get formattedFull {
    final parts = <String>[
      locality,
      if (landmark.trim().isNotEmpty) landmark.trim(),
      city,
      district,
      '$state - $pincode',
    ];
    return parts.where((p) => p.trim().isNotEmpty).join(', ');
  }

  MerchantAddress copyWith({
    String? state,
    String? district,
    String? city,
    String? locality,
    String? pincode,
    String? digipin,
    String? landmark,
    double? latitude,
    double? longitude,
    int? zoneId,
  }) {
    return MerchantAddress(
      id: id,
      userId: userId,
      state: state ?? this.state,
      district: district ?? this.district,
      city: city ?? this.city,
      locality: locality ?? this.locality,
      pincode: pincode ?? this.pincode,
      digipin: digipin ?? this.digipin,
      landmark: landmark ?? this.landmark,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      zoneId: zoneId ?? this.zoneId,
    );
  }
}

/// Maps to `user_login_session` table.
class UserLoginSession {
  const UserLoginSession({
    required this.id,
    required this.userId,
    required this.deviceKey,
    required this.refreshToken,
    required this.loginTime,
  });

  final int id;
  final String userId;
  final String deviceKey;
  final int refreshToken;
  final DateTime loginTime;
}

class MerchantAccountState {
  const MerchantAccountState({
    required this.user,
    required this.shop,
    required this.address,
    this.verificationStatus = VerificationStatus.pending,
    this.session,
    this.isAuthenticated = false,
    this.rememberMe = true,
    this.orderNotifications = true,
    this.promoNotifications = false,
    this.unreadAlerts = 1,
  });

  final MerchantUser user;
  final MerchantShop shop;
  final MerchantAddress address;
  final VerificationStatus verificationStatus;
  final UserLoginSession? session;
  final bool isAuthenticated;
  final bool rememberMe;
  final bool orderNotifications;
  final bool promoNotifications;
  final int unreadAlerts;

  MerchantAccountState copyWith({
    MerchantUser? user,
    MerchantShop? shop,
    MerchantAddress? address,
    VerificationStatus? verificationStatus,
    UserLoginSession? session,
    bool? isAuthenticated,
    bool? rememberMe,
    bool? orderNotifications,
    bool? promoNotifications,
    int? unreadAlerts,
  }) {
    return MerchantAccountState(
      user: user ?? this.user,
      shop: shop ?? this.shop,
      address: address ?? this.address,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      session: session ?? this.session,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      rememberMe: rememberMe ?? this.rememberMe,
      orderNotifications: orderNotifications ?? this.orderNotifications,
      promoNotifications: promoNotifications ?? this.promoNotifications,
      unreadAlerts: unreadAlerts ?? this.unreadAlerts,
    );
  }
}
