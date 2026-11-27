import 'dart:ui' as ui;

import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_radius.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:app_mobile/features/auth/presentation/controller/provider_register_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Agreement step — Licence / EID / Landline / Signature (previous mobile form).
class ProviderStepAgreement extends StatelessWidget {
  final ProviderRegisterController controller;

  const ProviderStepAgreement({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vendor / Tailor Agreement\nاتفاقية مورد / خياط المنصة',
          style: getBoldTextStyle(
            fontSize: ManagerFontSize.s16,
            color: ManagerColors.primaryColor,
          ),
        ),
        SizedBox(height: ManagerHeight.h8),
        Text(
          'Review the agreement, complete Licence / ID, and sign. Platform: Khayati.ae',
          style: getRegularTextStyle(
            fontSize: ManagerFontSize.s12,
            color: ManagerColors.greyWhiteColor,
          ),
        ),
        SizedBox(height: ManagerHeight.h12),
        Container(
          constraints: BoxConstraints(maxHeight: ManagerHeight.h220),
          padding: EdgeInsets.all(ManagerWidth.w12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(ManagerRadius.r12),
            border: Border.all(
              color: ManagerColors.primaryColor.withOpacity(0.35),
            ),
          ),
          child: SingleChildScrollView(
            child: Text(
              controller.agreementDocumentText,
              style: getRegularTextStyle(
                fontSize: ManagerFontSize.s11,
                color: ManagerColors.black,
              ),
            ),
          ),
        ),
        SizedBox(height: ManagerHeight.h16),
        Text(
          'Execution',
          style: getBoldTextStyle(
            fontSize: ManagerFontSize.s13,
            color: ManagerColors.primaryColor,
          ),
        ),
        SizedBox(height: ManagerHeight.h8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(ManagerWidth.w12),
          decoration: BoxDecoration(
            color: ManagerColors.primaryColor.withOpacity(0.06),
            borderRadius: BorderRadius.circular(ManagerRadius.r12),
            border: Border.all(
              color: ManagerColors.primaryColor.withOpacity(0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SIGNED FOR AND ON BEHALF OF PARTY A',
                style: getBoldTextStyle(
                  fontSize: ManagerFontSize.s11,
                  color: ManagerColors.primaryColor,
                ),
              ),
              SizedBox(height: ManagerHeight.h6),
              Text(
                'HAMAD ALADAWI SERVICES BROKERAGE',
                style: getBoldTextStyle(
                  fontSize: ManagerFontSize.s12,
                  color: ManagerColors.black,
                ),
              ),
              Text(
                'Khayati | خيّاطي — Platform: Khayati.ae',
                style: getRegularTextStyle(
                  fontSize: ManagerFontSize.s11,
                  color: ManagerColors.primaryColor,
                ),
              ),
              Text(
                'Licence No.: CN-6580875',
                style: getRegularTextStyle(
                  fontSize: ManagerFontSize.s11,
                  color: ManagerColors.black,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: ManagerHeight.h12),
        Text(
          'SIGNED FOR AND ON BEHALF OF PARTY B',
          style: getBoldTextStyle(
            fontSize: ManagerFontSize.s11,
            color: ManagerColors.primaryColor,
          ),
        ),
        SizedBox(height: ManagerHeight.h6),
        Text(
          'Licence, ID, agreement & signature',
          style: getRegularTextStyle(
            fontSize: ManagerFontSize.s11,
            color: ManagerColors.greyWhiteColor,
          ),
        ),
        SizedBox(height: ManagerHeight.h10),
        Obx(() {
          final errors = controller.agreementFieldErrors;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field(
                label: 'Licence No.',
                controller: controller.agreementLicenceController,
                isRequired: true,
                hasError: errors.contains('licence'),
                errorText: 'Please enter licence number',
              ),
              SizedBox(height: ManagerHeight.h10),
              _field(
                label: 'EID / Passport No.',
                controller: controller.agreementEidController,
                isRequired: true,
                hasError: errors.contains('eid'),
                errorText: 'Please enter EID / Passport (min 5 characters)',
              ),
              SizedBox(height: ManagerHeight.h10),
              _field(
                label: 'Landline (Optional)',
                controller: controller.agreementLandlineController,
                isRequired: false,
                hasError: errors.contains('landline'),
                errorText: 'Landline must be exactly 10 digits',
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
              SizedBox(height: ManagerHeight.h16),
              _requiredLabel('Signature'),
              SizedBox(height: ManagerHeight.h8),
              Container(
                height: ManagerHeight.h140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(ManagerRadius.r12),
                  border: Border.all(
                    color: errors.contains('signature')
                        ? Colors.red
                        : controller.agreementHasSignature.value
                            ? ManagerColors.primaryColor
                            : ManagerColors.greyWhiteColor.withOpacity(0.45),
                    width: errors.contains('signature') ? 1.4 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(ManagerRadius.r12),
                  child: SignaturePad(
                    key: ValueKey(
                      controller.agreementSignaturePadEpoch.value,
                    ),
                    onSigned: controller.setAgreementSignatureBytes,
                  ),
                ),
              ),
              if (errors.contains('signature')) ...[
                SizedBox(height: ManagerHeight.h6),
                Text(
                  'Please draw your signature',
                  style: getRegularTextStyle(
                    fontSize: ManagerFontSize.s11,
                    color: Colors.red,
                  ),
                ),
              ],
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: controller.clearAgreementSignature,
                  child: Text(
                    'Clear signature',
                    style: getRegularTextStyle(
                      fontSize: ManagerFontSize.s12,
                      color: ManagerColors.primaryColor,
                    ),
                  ),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: controller.agreementAccepted.value,
                onChanged: (v) =>
                    controller.agreementAccepted.value = v ?? false,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: ManagerColors.primaryColor,
                side: errors.contains('accepted')
                    ? const BorderSide(color: Colors.red, width: 1.5)
                    : null,
                title: RichText(
                  text: TextSpan(
                    style: getRegularTextStyle(
                      fontSize: ManagerFontSize.s11,
                      color: ManagerColors.black,
                    ),
                    children: const [
                      TextSpan(
                        text: '* ',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text:
                            'I have read all pages of this Vendor / Tailor Agreement and agree to be bound. My account will not be verified until this agreement is completed and signed.',
                      ),
                    ],
                  ),
                ),
              ),
              if (errors.contains('accepted'))
                Text(
                  'Please accept the agreement to continue',
                  style: getRegularTextStyle(
                    fontSize: ManagerFontSize.s11,
                    color: Colors.red,
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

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
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    bool hasError = false,
    String? errorText,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final borderColor = hasError
        ? Colors.red
        : ManagerColors.primaryColor.withOpacity(0.35);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isRequired)
          _requiredLabel(label)
        else
          Text(
            label,
            style: getBoldTextStyle(
              fontSize: ManagerFontSize.s12,
              color: ManagerColors.primaryColor,
            ),
          ),
        SizedBox(height: ManagerHeight.h6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: hasError ? Colors.red.withOpacity(0.04) : Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(ManagerRadius.r10),
              borderSide:
                  BorderSide(color: borderColor, width: hasError ? 1.4 : 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(ManagerRadius.r10),
              borderSide: BorderSide(
                color: hasError ? Colors.red : ManagerColors.primaryColor,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (hasError && errorText != null) ...[
          SizedBox(height: ManagerHeight.h6),
          Text(
            errorText,
            style: getRegularTextStyle(
              fontSize: ManagerFontSize.s11,
              color: Colors.red,
            ),
          ),
        ],
      ],
    );
  }
}

/// Smooth full-area signature pad (pointer-based like website canvas).
class SignaturePad extends StatefulWidget {
  final ValueChanged<Uint8List?> onSigned;

  const SignaturePad({super.key, required this.onSigned});

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  final List<Offset?> _points = <Offset?>[];
  final Set<int> _activePointers = <int>{};
  bool _hasInk = false;
  Size _padSize = const Size(300, 140);

  Future<void> _emitPng() async {
    if (!_hasInk || _points.isEmpty || _padSize.width < 1 || _padSize.height < 1) {
      widget.onSigned(null);
      return;
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, _padSize.width, _padSize.height),
      Paint()..color = Colors.white,
    );
    final stroke = Paint()
      ..color = const Color(0xFF1A1D1F)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < _points.length - 1; i++) {
      final p1 = _points[i];
      final p2 = _points[i + 1];
      if (p1 != null && p2 != null) {
        canvas.drawLine(p1, p2, stroke);
      }
    }
    final picture = recorder.endRecording();
    final w = _padSize.width.round().clamp(1, 2000);
    final h = _padSize.height.round().clamp(1, 2000);
    final image = await picture.toImage(w, h);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (!mounted) return;
    widget.onSigned(bytes?.buffer.asUint8List());
  }

  void _onPointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    _points.add(event.localPosition);
    _hasInk = true;
    setState(() {});
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_activePointers.contains(event.pointer)) return;
    _points.add(event.localPosition);
    setState(() {});
  }

  void _onPointerUp(PointerUpEvent event) {
    if (!_activePointers.remove(event.pointer)) return;
    _points.add(null);
    setState(() {});
    _emitPng();
  }

  void _onPointerCancel(PointerCancelEvent event) {
    if (!_activePointers.remove(event.pointer)) return;
    _points.add(null);
    setState(() {});
    _emitPng();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _padSize = Size(
          constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : 300,
          constraints.maxHeight.isFinite && constraints.maxHeight > 0
              ? constraints.maxHeight
              : 140,
        );
        // Listener gets points even when scroll fights gestures; empty
        // vertical/horizontal drag handlers claim the arena so the page
        // does not scroll while signing (same idea as web touch-action:none).
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: (_) {},
          onVerticalDragUpdate: (_) {},
          onVerticalDragEnd: (_) {},
          onHorizontalDragStart: (_) {},
          onHorizontalDragUpdate: (_) {},
          onHorizontalDragEnd: (_) {},
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _onPointerDown,
            onPointerMove: _onPointerMove,
            onPointerUp: _onPointerUp,
            onPointerCancel: _onPointerCancel,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _SignaturePainter(List<Offset?>.of(_points)),
                isComplex: true,
                willChange: true,
                size: _padSize,
                child: SizedBox(
                  width: _padSize.width,
                  height: _padSize.height,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A1D1F)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      if (p1 != null && p2 != null) {
        canvas.drawLine(p1, p2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) =>
      !identical(oldDelegate.points, points);
}
