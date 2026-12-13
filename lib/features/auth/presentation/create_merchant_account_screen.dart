import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../merchant/domain/merchant_models.dart';
import '../../merchant/presentation/providers/merchant_provider.dart';
import 'widgets/merchant_auth_header.dart';
import 'widgets/merchant_form_field.dart';

class CreateMerchantAccountScreen extends ConsumerStatefulWidget {
  const CreateMerchantAccountScreen({super.key});

  @override
  ConsumerState<CreateMerchantAccountScreen> createState() =>
      _CreateMerchantAccountScreenState();
}

class _CreateMerchantAccountScreenState
    extends ConsumerState<CreateMerchantAccountScreen> {
  int _currentStep = 0;

  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  // Step 1: Personal Details (`merchant_user`)
  final _fullNameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Step 2: Shop Details (`shop`)
  final _shopNameCtrl = TextEditingController();
  ShopCategory _selectedCategory = ShopCategory.grocery;
  final _shopDescCtrl = TextEditingController();
  String? _selectedLogoLabel;
  String? _selectedShopImageLabel;

  // Step 3: Address Details (`address`)
  final _stateCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _localityCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _digipinCtrl = TextEditingController();
  bool _mapPinConfirmed = false;
  double _latitude = 22.5726;
  double _longitude = 88.3639;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _shopNameCtrl.dispose();
    _shopDescCtrl.dispose();
    _stateCtrl.dispose();
    _districtCtrl.dispose();
    _cityCtrl.dispose();
    _localityCtrl.dispose();
    _pincodeCtrl.dispose();
    _landmarkCtrl.dispose();
    _digipinCtrl.dispose();
    super.dispose();
  }

  void _goNextStep() {
    if (_currentStep == 0) {
      if (_step1FormKey.currentState?.validate() ?? false) {
        setState(() => _currentStep = 1);
      }
    } else if (_currentStep == 1) {
      if (_step2FormKey.currentState?.validate() ?? false) {
        setState(() => _currentStep = 2);
      }
    } else if (_currentStep == 2) {
      if (_step3FormKey.currentState?.validate() ?? false) {
        _submitRegistration();
      }
    }
  }

  void _goPreviousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    } else {
      context.go('/login');
    }
  }

  void _submitRegistration() {
    ref.read(merchantAccountProvider.notifier).registerMerchant(
          fullname: _fullNameCtrl.text,
          email: _emailCtrl.text,
          mobile: _mobileCtrl.text,
          shopName: _shopNameCtrl.text,
          shopCategory: _selectedCategory,
          shopDescription: _shopDescCtrl.text,
          logoLabel: _selectedLogoLabel,
          shopImageLabel: _selectedShopImageLabel,
          stateName: _stateCtrl.text,
          district: _districtCtrl.text,
          city: _cityCtrl.text,
          locality: _localityCtrl.text,
          pincode: _pincodeCtrl.text,
          digipin: _digipinCtrl.text,
          landmark: _landmarkCtrl.text,
          latitude: _latitude,
          longitude: _longitude,
        );

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.roundedLg,
            side: const BorderSide(color: AppColors.borderLight),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.emeraldTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.emeraldGreen,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Registration Submitted',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                'Your merchant account has been created successfully. Please wait for admin verification.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.pendingAmberBg,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.hourglass_top_rounded,
                      size: 16,
                      color: AppColors.pendingAmberText,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Admin Verification: Pending',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.pendingAmberText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  context.go('/login');
                },
                child: const Text('Go to Login'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  context.go('/profile');
                },
                child: const Text('View Merchant Profile'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            MerchantAuthHeader(
              showBackButton: true,
              showCornerStore: true,
              onBack: _goPreviousStep,
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                children: [
                  // Centered Screen Title
                  Text(
                    'Create Merchant\nAccount',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.18,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Start managing your store with Humumar',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 20),

                  // 3-Step Horizontal Stepper
                  _ThreeStepIndicator(
                    currentStep: _currentStep,
                    onStepTap: (index) {
                      if (index < _currentStep) {
                        setState(() => _currentStep = index);
                      }
                    },
                  ),
                  const SizedBox(height: 22),

                  // Active Step Form
                  if (_currentStep == 0) _buildStep1PersonalDetails(context),
                  if (_currentStep == 1) _buildStep2ShopDetails(context),
                  if (_currentStep == 2) _buildStep3AddressDetails(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1PersonalDetails(BuildContext context) {
    return Form(
      key: _step1FormKey,
      child: Column(
        children: [
          MerchantIconFieldRow(
            icon: Icons.person_outline_rounded,
            label: 'Full Name',
            isRequired: true,
            child: TextFormField(
              controller: _fullNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Enter your full name',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Full name is required';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.phone_outlined,
            label: 'Mobile Number',
            isRequired: true,
            child: MerchantPhoneInput(
              controller: _mobileCtrl,
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length != 10) {
                  return 'Enter a valid 10-digit mobile number';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.mail_outline_rounded,
            label: 'Email Address',
            isRequired: true,
            child: TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'Enter your email address',
              ),
              validator: (v) {
                final val = (v ?? '').trim();
                if (val.isEmpty || !val.contains('@')) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.lock_outline_rounded,
            label: 'Password',
            isRequired: true,
            child: TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                hintText: 'Create a password',
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              validator: (v) {
                if (v == null || v.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.lock_outline_rounded,
            label: 'Confirm Password',
            isRequired: true,
            child: TextFormField(
              controller: _confirmPasswordCtrl,
              obscureText: _obscureConfirmPassword,
              decoration: InputDecoration(
                hintText: 'Re-enter your password',
                suffixIcon: IconButton(
                  onPressed: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Please confirm your password';
                }
                if (v != _passwordCtrl.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _goNextStep,
            child: const Text('Continue'),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => context.go('/login'),
            child: Text.rich(
              TextSpan(
                text: 'Already have an account? ',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                children: const [
                  TextSpan(
                    text: 'Log in',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2ShopDetails(BuildContext context) {
    return Form(
      key: _step2FormKey,
      child: Column(
        children: [
          MerchantIconFieldRow(
            icon: Icons.storefront_outlined,
            label: 'Shop Name',
            isRequired: true,
            child: TextFormField(
              controller: _shopNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g. Fresh Mart',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Shop name is required';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.category_outlined,
            label: 'Shop Category',
            isRequired: true,
            child: Row(
              children: ShopCategory.values.map((category) {
                final isSelected = _selectedCategory == category;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: category == ShopCategory.grocery ? 8 : 0,
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategory = category),
                      borderRadius: AppDimensions.roundedMd,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryFixed.withValues(alpha: 0.35)
                              : AppColors.surfaceContainerLowest,
                          borderRadius: AppDimensions.roundedMd,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.borderLight,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              category == ShopCategory.grocery
                                  ? Icons.shopping_basket_outlined
                                  : Icons.checkroom_outlined,
                              size: 18,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              category.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.image_outlined,
            label: 'Shop Logo',
            isOptionalBadge: true,
            child: _UploadPlaceholderCard(
              title: _selectedLogoLabel ?? 'Upload store logo (PNG / JPG)',
              subtitle: _selectedLogoLabel != null
                  ? 'Tap to replace logo'
                  : 'Square 1:1 recommended',
              icon: Icons.add_a_photo_outlined,
              isSelected: _selectedLogoLabel != null,
              onTap: () {
                setState(() {
                  _selectedLogoLabel = _selectedLogoLabel == null
                      ? 'shop_logo_preview.png'
                      : null;
                });
              },
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.description_outlined,
            label: 'Shop Description',
            isOptionalBadge: true,
            child: TextFormField(
              controller: _shopDescCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Briefly describe what your store sells...',
              ),
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.add_photo_alternate_outlined,
            label: 'Shop Image',
            isOptionalBadge: true,
            child: _UploadPlaceholderCard(
              title: _selectedShopImageLabel ?? 'Upload storefront photo',
              subtitle: _selectedShopImageLabel != null
                  ? 'Tap to replace storefront image'
                  : 'Helps customers recognize your shop',
              icon: Icons.store_mall_directory_outlined,
              isSelected: _selectedShopImageLabel != null,
              onTap: () {
                setState(() {
                  _selectedShopImageLabel = _selectedShopImageLabel == null
                      ? 'storefront_banner.jpg'
                      : null;
                });
              },
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: _goPreviousStep,
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  onPressed: _goNextStep,
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep3AddressDetails(BuildContext context) {
    return Form(
      key: _step3FormKey,
      child: Column(
        children: [
          MerchantIconFieldRow(
            icon: Icons.map_outlined,
            label: 'State',
            isRequired: true,
            child: TextFormField(
              controller: _stateCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. West Bengal'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'State is required'
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.location_city_outlined,
            label: 'District',
            isRequired: true,
            child: TextFormField(
              controller: _districtCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. Kolkata'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'District is required'
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.apartment_outlined,
            label: 'City',
            isRequired: true,
            child: TextFormField(
              controller: _cityCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. Kolkata'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'City is required' : null,
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.place_outlined,
            label: 'Locality',
            isRequired: true,
            child: TextFormField(
              controller: _localityCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Street, Sector, or Area name',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Locality is required'
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.pin_drop_outlined,
            label: 'PIN Code',
            isRequired: true,
            child: TextFormField(
              controller: _pincodeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                counterText: '',
                hintText: '6-digit PIN code (e.g. 700001)',
              ),
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length != 6) {
                  return 'Enter a valid 6-digit PIN code';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.flag_outlined,
            label: 'Landmark',
            isOptionalBadge: true,
            child: TextFormField(
              controller: _landmarkCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g. Opposite Metro Gate 2',
              ),
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.grid_3x3_outlined,
            label: 'DIGIPIN',
            isOptionalBadge: true,
            child: TextFormField(
              controller: _digipinCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'e.g. 4P2-8K9-W3L',
              ),
            ),
          ),
          const SizedBox(height: 14),
          MerchantIconFieldRow(
            icon: Icons.location_on_outlined,
            label: 'Shop Location on Map',
            child: InkWell(
              onTap: () {
                setState(() {
                  _mapPinConfirmed = true;
                  _latitude = 22.5535;
                  _longitude = 88.3526;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Shop coordinates pinned for delivery zone mapping',
                    ),
                    backgroundColor: AppColors.emeraldGreen,
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              borderRadius: AppDimensions.roundedMd,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _mapPinConfirmed
                      ? AppColors.emeraldTint
                      : AppColors.surfaceContainerLowest,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(
                    color: _mapPinConfirmed
                        ? AppColors.emeraldGreen
                        : AppColors.borderLight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: _mapPinConfirmed
                            ? AppColors.emeraldGreen
                            : AppColors.primaryFixed,
                        borderRadius: AppDimensions.roundedDefault,
                      ),
                      child: Icon(
                        _mapPinConfirmed
                            ? Icons.my_location_rounded
                            : Icons.add_location_alt_outlined,
                        color:
                            _mapPinConfirmed ? Colors.white : AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                _mapPinConfirmed
                                    ? 'Location Pinned'
                                    : 'Pin Shop on Map',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.tertiaryFixed,
                                  borderRadius: AppDimensions.roundedSm,
                                ),
                                child: Text(
                                  'Recommended',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: AppColors.tertiary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _mapPinConfirmed
                                ? 'Lat ${_latitude.toStringAsFixed(4)}, Lon ${_longitude.toStringAsFixed(4)} • Zone #102'
                                : 'Tap to capture coordinates (point_geom & zone_id)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: _goPreviousStep,
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 4,
                child: ElevatedButton(
                  onPressed: _goNextStep,
                  child: const Text('Submit Registration'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThreeStepIndicator extends StatelessWidget {
  const _ThreeStepIndicator({
    required this.currentStep,
    required this.onStepTap,
  });

  final int currentStep;
  final ValueChanged<int> onStepTap;

  @override
  Widget build(BuildContext context) {
    const labels = [
      'Personal\nDetails',
      'Shop\nDetails',
      'Address\nDetails',
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < 3; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onStepTap(i),
              child: Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: i < currentStep
                          ? AppColors.emeraldGreen
                          : i == currentStep
                              ? AppColors.primary
                              : AppColors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i < currentStep
                            ? AppColors.emeraldGreen
                            : i == currentStep
                                ? AppColors.primary
                                : AppColors.surfaceDim,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: i < currentStep
                          ? const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            )
                          : Text(
                              '${i + 1}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: i == currentStep
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: i == currentStep
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight: i == currentStep
                              ? FontWeight.w700
                              : FontWeight.w500,
                          height: 1.25,
                        ),
                  ),
                ],
              ),
            ),
          ),
          if (i < 2)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Container(
                width: 36,
                height: 1.5,
                color: i < currentStep
                    ? AppColors.emeraldGreen
                    : AppColors.surfaceDim,
              ),
            ),
        ],
      ],
    );
  }
}

class _UploadPlaceholderCard extends StatelessWidget {
  const _UploadPlaceholderCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.roundedMd,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.emeraldTint
              : AppColors.surfaceContainerLowest,
          borderRadius: AppDimensions.roundedMd,
          border: Border.all(
            color: isSelected ? AppColors.emeraldGreen : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.emeraldGreen
                    : AppColors.surfaceContainerLow,
                borderRadius: AppDimensions.roundedDefault,
              ),
              child: Icon(
                isSelected ? Icons.check_rounded : icon,
                size: 20,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
