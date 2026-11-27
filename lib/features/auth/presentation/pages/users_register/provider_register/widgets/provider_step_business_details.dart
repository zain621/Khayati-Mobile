import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_radius.dart';
import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:app_mobile/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// UAE emirates with stable English keys + localized labels.
class UaeCity {
  final String value;
  final String en;
  final String ar;

  const UaeCity({required this.value, required this.en, required this.ar});

  String label(Locale locale) =>
      locale.languageCode.toLowerCase().startsWith('ar') ? ar : en;
}

const List<UaeCity> kUaeCities = [
  UaeCity(value: 'Abu Dhabi', en: 'Abu Dhabi', ar: 'أبو ظبي'),
  UaeCity(value: 'Dubai', en: 'Dubai', ar: 'دبي'),
  UaeCity(value: 'Sharjah', en: 'Sharjah', ar: 'الشارقة'),
  UaeCity(value: 'Ajman', en: 'Ajman', ar: 'عجمان'),
  UaeCity(value: 'Umm Al Quwain', en: 'Umm Al Quwain', ar: 'أم القيوين'),
  UaeCity(value: 'Ras Al Khaimah', en: 'Ras Al Khaimah', ar: 'رأس الخيمة'),
  UaeCity(value: 'Fujairah', en: 'Fujairah', ar: 'الفجيرة'),
];

Widget _requiredLabel(String label) {
  final raw = label.trim();
  final hasStar = raw.endsWith('*');
  final text = hasStar ? raw.substring(0, raw.length - 1).trimRight() : raw;
  return RichText(
    text: TextSpan(
      style: getBoldTextStyle(
        fontSize: ManagerFontSize.s13,
        color: ManagerColors.primaryColor,
      ),
      children: [
        TextSpan(text: text),
        const TextSpan(
          text: ' *',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

/// Page 1 — Title, Name, Business, Phone, Email, City, Address, Location (map).
class ProviderStepBusinessDetails extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController ownerNameController;
  final TextEditingController businessNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController addressController;
  final TextEditingController locationController;
  final String? selectedCity;
  final ValueChanged<String?> onCityChanged;
  final ValueChanged<String>? onPhoneCountryCodeChanged;
  final String initialPhoneCountryCode;
  final VoidCallback onPickLocation;
  final bool hasLocation;
  final Set<String> fieldErrors;

  const ProviderStepBusinessDetails({
    super.key,
    required this.titleController,
    required this.ownerNameController,
    required this.businessNameController,
    required this.phoneController,
    required this.emailController,
    required this.addressController,
    required this.locationController,
    required this.selectedCity,
    required this.onCityChanged,
    required this.onPickLocation,
    this.hasLocation = false,
    this.onPhoneCountryCodeChanged,
    this.initialPhoneCountryCode = '+971',
    this.fieldErrors = const {},
  });

  bool _err(String key) => fieldErrors.contains(key);

  @override
  Widget build(BuildContext context) {
    final locale = context.locale;
    final cityValue = _normalizeCityValue(selectedCity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: 'Title *',
          hintText: 'Owner / Manager',
          controller: titleController,
          hasError: _err('title'),
          errorText: 'Please enter your title',
        ),
        SizedBox(height: ManagerHeight.h16),
        CustomTextField(
          label: 'Name *',
          hintText: ManagerStrings.providerOwnerNameHint,
          controller: ownerNameController,
          hasError: _err('ownerName'),
          errorText: ManagerStrings.providerErrorOwnerName,
        ),
        SizedBox(height: ManagerHeight.h16),
        CustomTextField(
          label: 'Business Name *',
          hintText: ManagerStrings.providerBusinessNameHint,
          controller: businessNameController,
          hasError: _err('businessName'),
          errorText: ManagerStrings.providerErrorBusinessName,
        ),
        SizedBox(height: ManagerHeight.h16),
        CustomTextField(
          label: 'Phone *',
          hintText: '50 123 4567',
          controller: phoneController,
          isPhone: true,
          initialCountryCode: initialPhoneCountryCode,
          onCountryCodeChanged: onPhoneCountryCodeChanged,
          hasError: _err('phone'),
          errorText: 'Enter a valid 9-digit mobile number',
        ),
        SizedBox(height: ManagerHeight.h16),
        CustomTextField(
          label: 'Email *',
          hintText: 'name@example.com',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          hasError: _err('email'),
          errorText: 'Please enter a valid email address',
        ),
        SizedBox(height: ManagerHeight.h16),
        _requiredLabel('${ManagerStrings.providerCityLabel} *'),
        SizedBox(height: ManagerHeight.h8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: ManagerWidth.w12),
          decoration: BoxDecoration(
            color: _err('city')
                ? ManagerColors.redNew.withOpacity(0.04)
                : ManagerColors.white,
            borderRadius: BorderRadius.circular(ManagerRadius.r10),
            border: Border.all(
              color: _err('city')
                  ? ManagerColors.redNew
                  : ManagerColors.primaryColor.withOpacity(0.35),
              width: _err('city') ? 1.4 : 1,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: cityValue,
              hint: Text(
                ManagerStrings.providerCityHint,
                style: getRegularTextStyle(
                  fontSize: ManagerFontSize.s12,
                  color: ManagerColors.greyWhiteColor,
                ),
              ),
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: ManagerColors.greyWhiteColor,
              ),
              items: kUaeCities.map((city) {
                return DropdownMenuItem<String>(
                  value: city.value,
                  child: Text(
                    city.label(locale),
                    style: getRegularTextStyle(
                      fontSize: ManagerFontSize.s13,
                      color: ManagerColors.black,
                    ),
                  ),
                );
              }).toList(),
              onChanged: onCityChanged,
            ),
          ),
        ),
        if (_err('city')) ...[
          SizedBox(height: ManagerHeight.h6),
          Text(
            ManagerStrings.providerErrorCity,
            style: getRegularTextStyle(
              fontSize: ManagerFontSize.s11,
              color: ManagerColors.redNew,
            ),
          ),
        ],
        SizedBox(height: ManagerHeight.h16),
        CustomTextField(
          label: 'Address *',
          hintText: ManagerStrings.providerAddressHint,
          controller: addressController,
          hasError: _err('address'),
          errorText: 'Please enter a detailed address (min 5 characters)',
        ),
        SizedBox(height: ManagerHeight.h16),
        CustomTextField(
          label: 'Location on map',
          hintText: ManagerStrings.providerLocationHint,
          controller: locationController,
          readOnly: true,
          onTap: onPickLocation,
          hasError: _err('location'),
          errorText: 'Please choose your location on the map',
          highlightSuccess: hasLocation,
          customSuffixIcon: Icon(
            Icons.location_on_outlined,
            color: hasLocation
                ? ManagerColors.primaryColor
                : ManagerColors.greyWhiteColor,
          ),
        ),
        SizedBox(height: ManagerHeight.h16),
      ],
    );
  }

  String? _normalizeCityValue(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    for (final city in kUaeCities) {
      if (city.value == raw || city.en == raw || city.ar == raw) {
        return city.value;
      }
    }
    return null;
  }
}
