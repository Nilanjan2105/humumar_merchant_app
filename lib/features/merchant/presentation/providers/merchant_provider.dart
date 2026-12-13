import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/merchant_models.dart';

class MerchantAccountNotifier extends StateNotifier<MerchantAccountState> {
  MerchantAccountNotifier() : super(_initialDemoState());

  static MerchantAccountState _initialDemoState() {
    final now = DateTime.now();
    const userId = 'm-user-9f8e-4a2b-8101';
    return MerchantAccountState(
      user: MerchantUser(
        id: userId,
        fullname: 'Rahul Sharma',
        email: 'rahul@freshmart.in',
        mobile: '+91 98765 43210',
        active: true,
        emailVerifiedStatus: true,
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now,
      ),
      shop: const MerchantShop(
        id: 1042,
        merchantUserId: userId,
        shopName: 'Fresh Mart',
        shopCategory: ShopCategory.grocery,
        shopDescription:
            'Daily fresh vegetables, staples, dairy & hyperlocal essentials delivered in 15 mins.',
        logoLabel: 'fresh_mart_logo.png',
        shopImageLabel: 'fresh_mart_storefront.jpg',
        addressId: 501,
        isOpen: true,
        openingTime: '07:00 AM',
        closingTime: '10:30 PM',
      ),
      address: const MerchantAddress(
        id: 501,
        userId: userId,
        state: 'West Bengal',
        district: 'Kolkata',
        city: 'Kolkata',
        locality: 'Park Street, Sector 3',
        pincode: '700001',
        digipin: '4P2-8K9-W3L',
        landmark: 'Near Metro Gate No. 2',
        latitude: 22.5535,
        longitude: 88.3526,
        zoneId: 101,
      ),
      verificationStatus: VerificationStatus.pending,
      session: UserLoginSession(
        id: 1,
        userId: userId,
        deviceKey: 'flutter-merchant-device-01',
        refreshToken: 847291,
        loginTime: now,
      ),
    );
  }

  /// Registers a new merchant across all 3 database-mapped entities
  /// (`merchant_user`, `shop`, `address`) and sets status to Pending verification.
  void registerMerchant({
    required String fullname,
    required String email,
    required String mobile,
    required String shopName,
    required ShopCategory shopCategory,
    required String shopDescription,
    String? logoLabel,
    String? shopImageLabel,
    required String stateName,
    required String district,
    required String city,
    required String locality,
    required String pincode,
    String digipin = '',
    String landmark = '',
    double latitude = 22.5726,
    double longitude = 88.3639,
  }) {
    final now = DateTime.now();
    final newUserId = 'm-user-${now.millisecondsSinceEpoch}';
    final cleanMobile = mobile.startsWith('+91') ? mobile : '+91 $mobile';

    state = state.copyWith(
      user: MerchantUser(
        id: newUserId,
        fullname: fullname.trim(),
        email: email.trim(),
        mobile: cleanMobile.trim(),
        active: true,
        emailVerifiedStatus: false,
        createdAt: now,
        updatedAt: now,
      ),
      shop: MerchantShop(
        id: now.millisecondsSinceEpoch % 100000,
        merchantUserId: newUserId,
        shopName: shopName.trim(),
        shopCategory: shopCategory,
        shopDescription: shopDescription.trim(),
        logoLabel: logoLabel,
        shopImageLabel: shopImageLabel,
        addressId: 502,
        isOpen: true,
      ),
      address: MerchantAddress(
        id: 502,
        userId: newUserId,
        state: stateName.trim(),
        district: district.trim(),
        city: city.trim(),
        locality: locality.trim(),
        pincode: pincode.trim(),
        digipin: digipin.trim(),
        landmark: landmark.trim(),
        latitude: latitude,
        longitude: longitude,
        zoneId: 102,
      ),
      verificationStatus: VerificationStatus.pending,
      isAuthenticated: false,
      unreadAlerts: 1,
    );
  }

  void login({required String identifier, bool rememberMe = true}) {
    final now = DateTime.now();
    state = state.copyWith(
      isAuthenticated: true,
      rememberMe: rememberMe,
      session: UserLoginSession(
        id: (state.session?.id ?? 0) + 1,
        userId: state.user.id,
        deviceKey: 'flutter-merchant-device-01',
        refreshToken: now.millisecondsSinceEpoch % 999999,
        loginTime: now,
      ),
    );
  }

  void logout() {
    state = state.copyWith(
      isAuthenticated: false,
      session: null,
    );
  }

  void toggleStoreOpen() {
    state = state.copyWith(
      shop: state.shop.copyWith(isOpen: !state.shop.isOpen),
    );
  }

  void updatePersonalDetails({
    required String fullname,
    required String email,
    required String mobile,
  }) {
    state = state.copyWith(
      user: state.user.copyWith(
        fullname: fullname.trim(),
        email: email.trim(),
        mobile: mobile.trim(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  void updateShopDetails({
    required String shopName,
    required ShopCategory shopCategory,
    required String shopDescription,
    String? logoLabel,
    String? shopImageLabel,
    String? openingTime,
    String? closingTime,
  }) {
    state = state.copyWith(
      shop: state.shop.copyWith(
        shopName: shopName.trim(),
        shopCategory: shopCategory,
        shopDescription: shopDescription.trim(),
        logoLabel: logoLabel,
        shopImageLabel: shopImageLabel,
        openingTime: openingTime,
        closingTime: closingTime,
      ),
    );
  }

  void updateAddressDetails({
    required String stateName,
    required String district,
    required String city,
    required String locality,
    required String pincode,
    required String digipin,
    required String landmark,
    required double latitude,
    required double longitude,
  }) {
    state = state.copyWith(
      address: state.address.copyWith(
        state: stateName.trim(),
        district: district.trim(),
        city: city.trim(),
        locality: locality.trim(),
        pincode: pincode.trim(),
        digipin: digipin.trim(),
        landmark: landmark.trim(),
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }

  void updateNotifications({bool? orders, bool? promos}) {
    state = state.copyWith(
      orderNotifications: orders ?? state.orderNotifications,
      promoNotifications: promos ?? state.promoNotifications,
    );
  }

  void clearUnreadAlerts() {
    state = state.copyWith(unreadAlerts: 0);
  }
}

final merchantAccountProvider =
    StateNotifierProvider<MerchantAccountNotifier, MerchantAccountState>(
  (ref) => MerchantAccountNotifier(),
);
