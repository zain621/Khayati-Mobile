import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/features/auth/presentation/pages/users_register/provider_register/uae_banks.dart';
import 'package:app_mobile/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';

Widget _requiredLabel(String label) {
  return RichText(
    text: TextSpan(
      style: getBoldTextStyle(
        fontSize: ManagerFontSize.s13,
        color: ManagerColors.primaryColor,
      ),
      children: [
        TextSpan(text: label),
        const TextSpan(
          text: ' *',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

/// Bank account details for vendor registration (UAE partner banks).
class ProviderStepBankDetails extends StatelessWidget {
  final String? selectedBankName;
  final ValueChanged<String?> onBankChanged;
  final TextEditingController accountHolderController;
  final TextEditingController accountNumberController;
  final TextEditingController ibanController;
  final Set<String> fieldErrors;

  const ProviderStepBankDetails({
    super.key,
    required this.selectedBankName,
    required this.onBankChanged,
    required this.accountHolderController,
    required this.accountNumberController,
    required this.ibanController,
    required this.fieldErrors,
  });

  InputDecoration _decoration({
    required String hint,
    required bool hasError,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: getRegularTextStyle(
        fontSize: ManagerFontSize.s13,
        color: ManagerColors.greyWhiteColor,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: hasError ? Colors.red : const Color(0xFFE5E5E5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: hasError ? Colors.red : ManagerColors.primaryColor,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bankError = fieldErrors.contains('bankName');
    final holderError = fieldErrors.contains('accountHolder');
    final numberError = fieldErrors.contains('accountNumber');
    final ibanError = fieldErrors.contains('iban');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Partner bank account',
          style: getBoldTextStyle(
            fontSize: ManagerFontSize.s20,
            color: ManagerColors.black,
          ),
        ),
        SizedBox(height: ManagerHeight.h8),
        Text(
          'Add the bank account that will receive your payouts.',
          style: getRegularTextStyle(
            fontSize: ManagerFontSize.s13,
            color: ManagerColors.greyWhiteColor,
          ),
        ),
        SizedBox(height: ManagerHeight.h24),
        _requiredLabel('Bank name'),
        SizedBox(height: ManagerHeight.h8),
        DropdownButtonFormField<String>(
          value: selectedBankName,
          isExpanded: true,
          decoration: _decoration(
            hint: 'Select your bank',
            hasError: bankError,
          ),
          items: kUaePartnerBanks
              .map(
                (bank) => DropdownMenuItem<String>(
                  value: bank,
                  child: Text(
                    bank,
                    overflow: TextOverflow.ellipsis,
                    style: getRegularTextStyle(
                      fontSize: ManagerFontSize.s13,
                      color: ManagerColors.black,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onBankChanged,
        ),
        if (bankError)
          Padding(
            padding: EdgeInsets.only(top: ManagerHeight.h6),
            child: Text(
              'Please select your bank',
              style: getRegularTextStyle(
                fontSize: ManagerFontSize.s12,
                color: Colors.red,
              ),
            ),
          ),
        SizedBox(height: ManagerHeight.h20),
        CustomTextField(
          label: 'Account holder name *',
          hintText: 'Name on the bank account',
          controller: accountHolderController,
          hasError: holderError,
          errorText: holderError ? 'Enter account holder name' : null,
        ),
        SizedBox(height: ManagerHeight.h20),
        CustomTextField(
          label: 'Account number *',
          hintText: 'Bank account number',
          controller: accountNumberController,
          keyboardType: TextInputType.number,
          hasError: numberError,
          errorText: numberError ? 'Enter account number' : null,
        ),
        SizedBox(height: ManagerHeight.h20),
        CustomTextField(
          label: 'IBAN *',
          hintText: 'AE070331234567890123456',
          controller: ibanController,
          hasError: ibanError,
          errorText: ibanError ? 'Enter a valid UAE IBAN (AE + 21 digits)' : null,
        ),
        SizedBox(height: ManagerHeight.h12),
        Text(
          'Use an active UAE bank account in your business or personal name.',
          style: getRegularTextStyle(
            fontSize: ManagerFontSize.s12,
            color: ManagerColors.greyWhiteColor,
          ),
        ),
        SizedBox(height: ManagerHeight.h24),
      ],
    );
  }
}
