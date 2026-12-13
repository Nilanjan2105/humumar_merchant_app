import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

/// Reusable labeled form row matching the uploaded Humumar Merchant reference:
/// - Leading outlined icon aligned beside the label & input field
/// - Label with optional red `*` (required) or muted `(Optional)` tag
/// - Crisp white rounded field with thin `#ECEEF1` border
class MerchantIconFieldRow extends StatelessWidget {
  const MerchantIconFieldRow({
    super.key,
    required this.icon,
    required this.label,
    required this.child,
    this.isRequired = false,
    this.isOptionalBadge = false,
  });

  final IconData icon;
  final String label;
  final Widget child;
  final bool isRequired;
  final bool isOptionalBadge;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 28, right: 12),
          child: Icon(
            icon,
            size: 22,
            color: AppColors.textPrimary.withValues(alpha: 0.78),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text.rich(
                    TextSpan(
                      text: label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                      children: isRequired
                          ? const [
                              TextSpan(
                                text: ' *',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ]
                          : null,
                    ),
                  ),
                  if (isOptionalBadge) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: AppDimensions.roundedFull,
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Text(
                        'Optional',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              child,
            ],
          ),
        ),
      ],
    );
  }
}

/// `+91` Indian flag mobile input box matching the photo & Customer App.
class MerchantPhoneInput extends StatelessWidget {
  const MerchantPhoneInput({
    super.key,
    required this.controller,
    this.hintText = 'Enter 10-digit mobile number',
    this.validator,
  });

  final TextEditingController controller;
  final String hintText;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      validator: validator,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
      decoration: InputDecoration(
        counterText: '',
        hintText: hintText,
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 10, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppDimensions.roundedSm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🇮🇳', style: TextStyle(fontSize: 15)),
                    const SizedBox(width: 4),
                    Text(
                      '+91',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 1,
                height: 22,
                color: AppColors.borderLight,
              ),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}
