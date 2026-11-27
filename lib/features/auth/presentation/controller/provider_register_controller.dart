import 'dart:convert';
import 'dart:typed_data';

import 'package:app_mobile/constants/di/dependency_injection.dart';
import 'package:app_mobile/core/storage/local/app_settings_prefs.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:app_mobile/core/error_handler/failure.dart';
import 'package:app_mobile/core/util/app_snack_bar.dart';
import 'package:app_mobile/core/util/phone_validator.dart';
import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/routes/routes.dart';
import 'package:app_mobile/core/widgets/map_location_picker.dart';
import '../../data/request/provider_register_request.dart';
import '../../domain/model/category_model.dart';
import '../../domain/model/provider_register_model.dart';
import '../../domain/use_case/get_categories_use_case.dart';
import '../../domain/use_case/provider_register_use_case.dart';

class ProviderRegisterController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final ProviderRegisterUseCase _providerRegisterUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;

  ProviderRegisterController(
    this._providerRegisterUseCase,
    this._getCategoriesUseCase,
  );

  // Steps — all vendor roles get a 4th Vendor / Tailor Agreement step
  final RxInt currentStep = 0.obs;

  bool get needsVendorAgreement {
    if (selectedRole.value < 0) return false;
    final role = roleValues[selectedRole.value];
    return role == 'independent_tailor' ||
        role == 'shop_owner' ||
        role == 'comprehensive_tailor';
  }

  /// Business → Bank → Agreement. Role is chosen on the previous screen.
  int get totalSteps => needsVendorAgreement ? 3 : 1;

  /// Field keys with validation errors (business / bank / agreement).
  final RxSet<String> businessFieldErrors = <String>{}.obs;
  final RxSet<String> bankFieldErrors = <String>{}.obs;
  final RxSet<String> agreementFieldErrors = <String>{}.obs;

  // Step 1 state
  final RxInt selectedRole = (-1).obs;

  // Step 2 state
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final Rx<String?> selectedCity = Rx<String?>(null);
  final RxString selectedCountryCode = '+971'.obs;
  final RxString latitude = '0'.obs;
  final RxString longitude = '0'.obs;

  // Step 3 state
  final Rx<String?> selectedYears = Rx<String?>(null);
  final TextEditingController bioController = TextEditingController();
  final RxSet<String> selectedCategoryIds = <String>{}.obs;

  // Step 4 — Vendor agreement (Party B — same fields as website)
  final TextEditingController agreementDateDayController =
      TextEditingController();
  final TextEditingController agreementDateMonthController =
      TextEditingController();
  final TextEditingController agreementDateYearController =
      TextEditingController();
  final TextEditingController agreementFullNameController =
      TextEditingController();
  final TextEditingController agreementTitleController = TextEditingController();
  final TextEditingController agreementTradeNameController =
      TextEditingController();
  final TextEditingController agreementLicenceController =
      TextEditingController();
  final TextEditingController agreementEidController = TextEditingController();
  final TextEditingController agreementPhoneController = TextEditingController();
  final TextEditingController agreementEmailController = TextEditingController();
  final TextEditingController agreementAddressController =
      TextEditingController();
  final TextEditingController agreementLandlineController =
      TextEditingController();
  final RxnString agreementCity = RxnString();
  final RxBool agreementAccepted = false.obs;
  final RxBool agreementHasSignature = false.obs;
  /// Bumped only when clearing so the pad remounts without wiping mid-stroke.
  final RxInt agreementSignaturePadEpoch = 0.obs;
  final Rxn<Uint8List> agreementSignatureBytes = Rxn<Uint8List>();

  // Bank details
  final RxnString selectedBankName = RxnString();
  final TextEditingController accountHolderController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController ibanController = TextEditingController();

  static const String agreementVersion = 'v1-2026';

  String get agreementDocumentText => '''
KHAYATI | خيّاطي
ONLINE TAILORING MARKETPLACE
Platform: Khayati.ae

Vendor / Tailor Agreement | اتفاقية مورد / خياط المنصة

OPERATIVE PROVISIONS
This Marketplace Vendor / Tailor Agreement is made on the Effective Date between Khayati | خيّاطي and the Vendor named. Khayati operates an online marketplace connecting customers with participating tailors, vendors and businesses.
The Vendor agrees to offer its tailoring, clothing, customization and related products/services through the Khayati Platform and to fulfil accepted customer orders in accordance with the agreed specifications.

VENDOR RESPONSIBILITIES
Provide accurate business, product/service, pricing and contact information; keep availability and prices updated; fulfil accepted orders to approved specifications; maintain quality and workmanship; complete orders on time; inform Khayati of delays; cooperate on complaints; comply with UAE laws; do not offer illegal, counterfeit, misleading or prohibited products/services.
The Vendor is responsible for products and services supplied through the Platform.

VENDOR LISTING & MARKETING
The Vendor authorizes Khayati to display and promote business/shop name and logo, products and services, photographs, prices, offers, and other information provided by the Vendor.

ORDERS & CUSTOMER SERVICE
Process orders through Khayati; confirm and fulfil accepted orders; follow approved measurements; complete on time; correct Vendor-attributable issues; cooperate with Khayati on complaints. For made-to-measure orders, confirm requirements before production.

PLATFORM FEE & COMMISSION
Free platform services for the first three (3) months from activation. After that, any commission or platform fee will be communicated and agreed in advance.

PAYMENTS & PAYOUTS
Customer payments may be processed through Khayati payment methods. Payouts follow Khayati and payment-provider procedures, subject to completion, refunds, cancellations, disputes, chargebacks and fees. Khayati may hold or adjust payouts where reasonably required.

RETURNS, REFUNDS & ALTERATIONS
Comply with Khayati Return, Refund and Cancellation Policy. Cooperate on Vendor-attributable defects, incorrect specifications or failure to fulfil.

CUSTOMER INFORMATION
Use customer data only to fulfil orders. Do not sell, misuse, disclose, or bypass Khayati for platform-originated transactions.

COMPLIANCE & VENDOR DOCUMENTS
Provide accurate documents; maintain required licenses; comply with UAE laws. Khayati may request updated documentation.

SUSPENSION & TERMINATION
Khayati may suspend or restrict accounts for serious complaints, failures, fraud, quality issues, payment disputes, breach, invalid documentation or legal requirements. Either party may terminate by written notice.

KHAYATI'S ROLE
Khayati provides the technology marketplace. Unless agreed in writing, Khayati is not the manufacturer or tailor and does not control day-to-day Vendor operations.

GOVERNING LAW & DISPUTES
Attempt amicable resolution first; otherwise UAE law and jurisdiction.

AGREEMENT & ELECTRONIC SIGNATURE
Both parties confirm they have read and accepted these terms. Electronic signature or acceptance may be used as evidence of acceptance.

Party A: HAMAD ALADAWI SERVICES BROKERAGE — Khayati | خيّاطي — Licence No. CN-6580875 — Platform: Khayati.ae
''';

  // Categories from API
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isCategoriesLoading = false.obs;

  // Loading state
  final RxBool isLoading = false.obs;

  // Animation
  late AnimationController animController;
  late Animation<double> fadeAnim;
  late Animation<Offset> slideAnim;

  // Role API values mapped by index
  static const List<String> roleValues = [
    'independent_tailor',
    'shop_owner',
    'comprehensive_tailor',
  ];

  // Years display-to-API mapping
  static const Map<String, String> yearsMapping = {
    'أقل من سنة': '1',
    '1 - 3 سنوات': '3',
    '3 - 5 سنوات': '5',
    '5 - 10 سنوات': '10',
    'أكثر من 10 سنوات': '15',
  };

  @override
  void onInit() {
    super.onInit();
    _applyPreselectedRole();
    _initAnimation();
    fetchCategories();
  }

  void _applyPreselectedRole() {
    final args = Get.arguments;
    int? index;
    if (args is Map && args['preselectedRole'] is int) {
      index = args['preselectedRole'] as int;
    } else {
      try {
        index = instance<AppSettingsPrefs>().getPreferredProviderRoleIndex();
      } catch (_) {}
    }
    if (index != null && index >= 0 && index < roleValues.length) {
      selectedRole.value = index;
    }
  }

  void _initAnimation() {
    animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animController, curve: Curves.easeOut),
    );
    slideAnim =
        Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: animController, curve: Curves.easeOut),
    );
    animController.forward();
  }

  // ──────────────────────────────────────────────
  // Fetch Categories
  // ──────────────────────────────────────────────
  Future<void> fetchCategories() async {
    isCategoriesLoading.value = true;

    final Either<Failure, GetCategoriesModel> result =
        await _getCategoriesUseCase.execute();

    result.fold(
      (failure) {
        AppSnackbar.error(failure.message);
      },
      (data) {
        categories.assignAll(data.categories);
      },
    );

    isCategoriesLoading.value = false;
  }

  // ──────────────────────────────────────────────
  // Step Navigation
  // ──────────────────────────────────────────────
  bool get canProceed {
    switch (currentStep.value) {
      case 0:
        return isBusinessStepValid(markErrors: false);
      case 1:
        return needsVendorAgreement
            ? isBankStepValid(markErrors: false)
            : true;
      case 2:
        return isAgreementStepValid(markErrors: false);
      default:
        return false;
    }
  }

  bool _isValidEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());

  bool _isValidPhone() {
    final raw = phoneController.text.trim();
    if (raw.isEmpty) return false;
    if (PhoneValidator.isDemoInput(raw, selectedCountryCode.value)) {
      return true;
    }
    return PhoneValidator.validate(raw, selectedCountryCode.value) == null;
  }

  bool isBusinessStepValid({bool markErrors = true}) {
    final errors = <String>{};

    // Previous vendor form page 1: Title, Name, Business, Phone, Email, City, Address.
    if (agreementTitleController.text.trim().length < 2) {
      errors.add('title');
    }
    if (ownerNameController.text.trim().isEmpty) {
      errors.add('ownerName');
    }
    if (businessNameController.text.trim().isEmpty) {
      errors.add('businessName');
    }
    if (!_isValidPhone()) {
      errors.add('phone');
    }
    final email = emailController.text.trim();
    if (email.isEmpty || !_isValidEmail(email)) {
      errors.add('email');
    }
    if (selectedCity.value == null || selectedCity.value!.trim().isEmpty) {
      errors.add('city');
    }
    if (addressController.text.trim().length < 5) {
      errors.add('address');
    }

    if (markErrors) {
      businessFieldErrors
        ..clear()
        ..addAll(errors);
      businessFieldErrors.refresh();
    }
    return errors.isEmpty;
  }

  bool isBankStepValid({bool markErrors = true}) {
    final errors = <String>{};
    if ((selectedBankName.value ?? '').trim().isEmpty) {
      errors.add('bankName');
    }
    if (accountHolderController.text.trim().length < 2) {
      errors.add('accountHolder');
    }
    if (accountNumberController.text.trim().length < 4) {
      errors.add('accountNumber');
    }
    final iban =
        ibanController.text.trim().replaceAll(RegExp(r'\s+'), '').toUpperCase();
    // Required — same as website (UAE IBAN = AE + 21 digits).
    if (iban.isEmpty || !RegExp(r'^AE[0-9]{21}$').hasMatch(iban)) {
      errors.add('iban');
    }
    if (markErrors) {
      bankFieldErrors
        ..clear()
        ..addAll(errors);
      bankFieldErrors.refresh();
    }
    return errors.isEmpty;
  }

  bool isAgreementStepValid({bool markErrors = true}) {
    final errors = <String>{};
    if (agreementLicenceController.text.trim().length < 2) {
      errors.add('licence');
    }
    if (agreementEidController.text.trim().length < 5) {
      errors.add('eid');
    }
    final landlineDigits = agreementLandlineController.text
        .trim()
        .replaceAll(RegExp(r'\D'), '');
    // Optional — but if filled, must be exactly 10 digits.
    if (landlineDigits.isNotEmpty && landlineDigits.length != 10) {
      errors.add('landline');
    }
    if (!agreementHasSignature.value ||
        agreementSignatureBytes.value == null) {
      errors.add('signature');
    }
    if (!agreementAccepted.value) {
      errors.add('accepted');
    }
    if (markErrors) {
      agreementFieldErrors
        ..clear()
        ..addAll(errors);
      agreementFieldErrors.refresh();
    }
    return errors.isEmpty;
  }

  String? firstBusinessErrorMessage() {
    if (businessFieldErrors.contains('title')) {
      return 'Please enter your title';
    }
    if (businessFieldErrors.contains('ownerName')) {
      return ManagerStrings.providerErrorOwnerName;
    }
    if (businessFieldErrors.contains('businessName')) {
      return ManagerStrings.providerErrorBusinessName;
    }
    if (businessFieldErrors.contains('phone')) {
      return 'Enter a valid 9-digit mobile number';
    }
    if (businessFieldErrors.contains('email')) {
      return 'Please enter a valid email address';
    }
    if (businessFieldErrors.contains('city')) {
      return ManagerStrings.providerErrorCity;
    }
    if (businessFieldErrors.contains('address')) {
      return 'Please enter a detailed address (min 5 characters)';
    }
    return null;
  }

  String? firstBankErrorMessage() {
    if (bankFieldErrors.contains('bankName')) {
      return 'Please select your bank';
    }
    if (bankFieldErrors.contains('accountHolder')) {
      return 'Enter account holder name';
    }
    if (bankFieldErrors.contains('accountNumber')) {
      return 'Enter account number';
    }
    if (bankFieldErrors.contains('iban')) {
      return 'Enter a valid UAE IBAN (AE + 21 digits)';
    }
    return null;
  }

  String? firstAgreementErrorMessage() {
    if (agreementFieldErrors.contains('licence')) {
      return 'Please enter licence number';
    }
    if (agreementFieldErrors.contains('eid')) {
      return 'Please enter EID / Passport (min 5 characters)';
    }
    if (agreementFieldErrors.contains('landline')) {
      return 'Landline must be exactly 10 digits';
    }
    if (agreementFieldErrors.contains('signature')) {
      return 'Please draw your signature';
    }
    if (agreementFieldErrors.contains('accepted')) {
      return 'Please accept the agreement to continue';
    }
    return null;
  }

  void _syncAgreementFromPage1() {
    final now = DateTime.now();
    if (agreementDateDayController.text.trim().isEmpty) {
      agreementDateDayController.text =
          now.day.toString().padLeft(2, '0');
    }
    if (agreementDateMonthController.text.trim().isEmpty) {
      agreementDateMonthController.text =
          now.month.toString().padLeft(2, '0');
    }
    if (agreementDateYearController.text.trim().isEmpty) {
      agreementDateYearController.text = now.year.toString();
    }
    agreementFullNameController.text = ownerNameController.text.trim();
    agreementTradeNameController.text = businessNameController.text.trim();
    agreementPhoneController.text = phoneController.text.trim();
    agreementEmailController.text = emailController.text.trim();
    agreementCity.value = selectedCity.value;
    agreementAddressController.text = addressController.text.trim();
  }

  void resetRegistrationForm() {
    currentStep.value = 0;
    businessNameController.clear();
    ownerNameController.clear();
    phoneController.clear();
    emailController.clear();
    addressController.clear();
    locationController.clear();
    selectedCity.value = null;
    latitude.value = '0';
    longitude.value = '0';
    agreementDateDayController.clear();
    agreementDateMonthController.clear();
    agreementDateYearController.clear();
    agreementFullNameController.clear();
    agreementTitleController.clear();
    agreementTradeNameController.clear();
    agreementLicenceController.clear();
    agreementEidController.clear();
    agreementPhoneController.clear();
    agreementEmailController.clear();
    agreementAddressController.clear();
    agreementLandlineController.clear();
    agreementCity.value = null;
    agreementAccepted.value = false;
    clearAgreementSignature();
    selectedBankName.value = null;
    accountHolderController.clear();
    accountNumberController.clear();
    ibanController.clear();
    businessFieldErrors.clear();
    bankFieldErrors.clear();
    agreementFieldErrors.clear();
    selectedCategoryIds.clear();
    selectedYears.value = null;
    bioController.clear();
  }

  void showAgreementRequiredDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Vendor agreement required'),
        content: const Text(
          'Your tailor account will not be verified until the Vendor / Tailor Agreement is completed and signed. Please fill the agreement and add your signature.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void setAgreementSignatureBytes(Uint8List? bytes) {
    agreementSignatureBytes.value = bytes;
    agreementHasSignature.value = bytes != null && bytes.isNotEmpty;
    if (agreementHasSignature.value) {
      agreementFieldErrors.remove('signature');
      agreementFieldErrors.refresh();
    }
  }

  void clearAgreementSignature() {
    agreementSignatureBytes.value = null;
    agreementHasSignature.value = false;
    agreementSignaturePadEpoch.value++;
  }

  void nextStep() {
    if (selectedRole.value < 0) {
      AppSnackbar.error(ManagerStrings.providerErrorSelectRole);
      return;
    }

    if (currentStep.value == 0) {
      // Field highlights only — no snackbar toast.
      if (!isBusinessStepValid(markErrors: true)) {
        return;
      }
      businessFieldErrors.clear();
      _syncAgreementFromPage1();
      if (currentStep.value < totalSteps - 1) {
        animController.reset();
        currentStep.value++;
        animController.forward();
      }
      return;
    }

    if (currentStep.value == 1 && needsVendorAgreement) {
      if (!isBankStepValid(markErrors: true)) {
        return;
      }
      bankFieldErrors.clear();
      _syncAgreementFromPage1();
      if (currentStep.value < totalSteps - 1) {
        animController.reset();
        currentStep.value++;
        animController.forward();
      }
      return;
    }

    if (currentStep.value == 2 ||
        (currentStep.value == 1 && !needsVendorAgreement)) {
      if (needsVendorAgreement && !isAgreementStepValid(markErrors: true)) {
        return;
      }
      agreementFieldErrors.clear();
      submitProviderRegister();
      return;
    }

    submitProviderRegister();
  }

  void previousStep() {
    if (currentStep.value > 0) {
      animController.reset();
      currentStep.value--;
      animController.forward();
    }
  }

  void clampStepToRole() {
    if (currentStep.value >= totalSteps) {
      currentStep.value = totalSteps - 1;
    }
  }

  // ──────────────────────────────────────────────
  // Map Picker
  // ──────────────────────────────────────────────
  static const String _googleMapsGeocodeKey =
      'AIzaSyCvseW5w3kbwOJ_tRUi1mDHLMnB1MjGYzE';

  /// Geocode the typed address (+ city) so the map opens near what the user entered.
  Future<LatLng?> _geocodeAddressHint() async {
    final address = addressController.text.trim();
    final city = (selectedCity.value ?? '').trim();
    if (address.isEmpty && city.isEmpty) return null;

    final query = [
      if (address.isNotEmpty) address,
      if (city.isNotEmpty) city,
      'UAE',
    ].join(', ');

    try {
      final dio = Dio();
      final response = await dio.get<Map<String, dynamic>>(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {
          'address': query,
          'key': _googleMapsGeocodeKey,
          'region': 'ae',
        },
      );
      final results = response.data?['results'];
      if (results is List && results.isNotEmpty) {
        final loc = results.first['geometry']?['location'];
        final lat = (loc?['lat'] as num?)?.toDouble();
        final lng = (loc?['lng'] as num?)?.toDouble();
        if (lat != null && lng != null) {
          return LatLng(lat, lng);
        }
      }
    } catch (_) {
      // Fall back to previous pin / default UAE center.
    }
    return null;
  }

  Future<void> openMapPicker(BuildContext context) async {
    // Prefer already-picked pin; else geocode address box; else Abu Dhabi default.
    LatLng? initial;
    if (latitude.value != '0' && longitude.value != '0') {
      initial = LatLng(
        double.tryParse(latitude.value) ?? 24.4539,
        double.tryParse(longitude.value) ?? 54.3773,
      );
    } else {
      initial = await _geocodeAddressHint();
    }

    final result = await MapLocationPicker.show(
      context,
      initialPosition: initial,
    );

    // Unfocus to avoid UI freeze after returning from the map screen.
    FocusManager.instance.primaryFocus?.unfocus();

    if (result != null) {
      latitude.value = result.latitude.toString();
      longitude.value = result.longitude.toString();
      locationController.text = ManagerStrings.mapPickerLocationSelected;
      businessFieldErrors.remove('location');
      businessFieldErrors.refresh();
      // Force Obx rebuild so the location field shows selected state.
      latitude.refresh();
      longitude.refresh();
    }
  }

  // ──────────────────────────────────────────────
  // Toggle Category Selection
  // ──────────────────────────────────────────────
  void toggleCategory(String categoryId) {
    if (selectedCategoryIds.contains(categoryId)) {
      selectedCategoryIds.remove(categoryId);
    } else {
      selectedCategoryIds.add(categoryId);
    }
    // Ensure Obx listeners rebuild chip highlight after Set mutation.
    selectedCategoryIds.refresh();
  }

  // ──────────────────────────────────────────────
  // Submit Provider Registration
  // ──────────────────────────────────────────────
  Future<void> submitProviderRegister() async {
    // Validate all steps
    if (selectedRole.value < 0) {
      AppSnackbar.error(
        ManagerStrings.providerErrorSelectRole,
      );
      return;
    }
    final role = roleValues[selectedRole.value];
    // All vendor roles (including boutique/shop_owner) require email + agreement.
    final needsAgreement = needsVendorAgreement;
    if (!isBusinessStepValid(markErrors: true)) {
      currentStep.value = 0;
      return;
    }

    if (needsAgreement) {
      if (!isBankStepValid(markErrors: true)) {
        currentStep.value = 1;
        return;
      }
      _syncAgreementFromPage1();
      if (!isAgreementStepValid(markErrors: true)) {
        currentStep.value = 2;
        return;
      }
    }

    isLoading.value = true;

    String? signatureDataUrl;
    if (needsAgreement && agreementSignatureBytes.value != null) {
      final b64 = base64Encode(agreementSignatureBytes.value!);
      signatureDataUrl = 'data:image/png;base64,$b64';
    }

    final owner = ownerNameController.text.trim();
    final tradeName = businessNameController.text.trim();
    final applicantEmail = emailController.text.trim().toLowerCase();
    final cityValue = (selectedCity.value ?? '').trim();
    final addressValue = addressController.text.trim();

    final request = ProviderRegisterRequest(
      role: role,
      businessName: tradeName.isNotEmpty ? tradeName : owner,
      ownerName: owner,
      phone: PhoneValidator.toE164(
        phoneController.text,
        selectedCountryCode.value,
      ),
      email: needsAgreement ? applicantEmail : null,
      city: cityValue,
      latitude: latitude.value,
      longitude: longitude.value,
      detailedAddress: addressValue,
      // Experience / specialties step removed — API still expects these fields.
      yearsOfExperience: '0',
      bio: 'Tailor applying via Khayati platform.',
      categoryIds: <String>[],
      agreementSignerName: needsAgreement ? owner : null,
      agreementSignatureDataUrl: signatureDataUrl,
      agreementVersion: needsAgreement ? agreementVersion : null,
      agreementPayload: needsAgreement
          ? {
              'dateDay': agreementDateDayController.text.trim(),
              'dateMonth': agreementDateMonthController.text.trim(),
              'dateYear': agreementDateYearController.text.trim(),
              'fullName': owner,
              'title': agreementTitleController.text.trim(),
              'tradeName': tradeName.isNotEmpty ? tradeName : owner,
              'licenceNo': agreementLicenceController.text.trim(),
              'eidPassport': agreementEidController.text.trim(),
              'phone': PhoneValidator.toE164(
                phoneController.text,
                selectedCountryCode.value,
              ),
              'email': applicantEmail,
              'city': cityValue,
              'address': addressValue,
              'landline': agreementLandlineController.text.trim(),
              'bankName': (selectedBankName.value ?? '').trim(),
              'accountHolderName': accountHolderController.text.trim(),
              'accountNumber': accountNumberController.text.trim(),
              'iban': ibanController.text
                  .trim()
                  .replaceAll(RegExp(r'\s+'), '')
                  .toUpperCase(),
              'accepted': true,
              'partyA': {
                'entity': 'HAMAD ALADAWI SERVICES BROKERAGE',
                'brand': 'Khayati | خيّاطي',
                'licenceNo': 'CN-6580875',
                'platform': 'Khayati.ae',
              },
            }
          : null,
    );

    final Either<Failure, ProviderRegisterModel> result =
        await _providerRegisterUseCase.execute(request);

    result.fold(
      (failure) {
        AppSnackbar.error(failure.message);
      },
      (data) {
        AppSnackbar.success(
          ManagerStrings.providerRegisterSuccess,
        );
        resetRegistrationForm();
        Get.offNamed(Routes.providerRegisterSuccess);
      },
    );

    isLoading.value = false;
  }

  @override
  void onClose() {
    animController.dispose();
    businessNameController.dispose();
    ownerNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    locationController.dispose();
    bioController.dispose();
    agreementDateDayController.dispose();
    agreementDateMonthController.dispose();
    agreementDateYearController.dispose();
    agreementFullNameController.dispose();
    agreementTitleController.dispose();
    agreementTradeNameController.dispose();
    agreementLicenceController.dispose();
    agreementEidController.dispose();
    agreementPhoneController.dispose();
    agreementEmailController.dispose();
    agreementAddressController.dispose();
    agreementLandlineController.dispose();
    accountHolderController.dispose();
    accountNumberController.dispose();
    ibanController.dispose();
    super.onClose();
  }
}
