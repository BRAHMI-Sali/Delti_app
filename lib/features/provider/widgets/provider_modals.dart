import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/data/dummy_data.dart';


void showWalkInModal(BuildContext context, Function(String) onAdd) {
  final controller = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Register Walk-in Visitor', style: AppTextStyle.sectionTitle),
            const SizedBox(height: 6),
            Text('Issue an instant ticket for an on-site visitor.',
                style: AppTextStyle.body),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Visitor name (optional)',
                filled: true,
                fillColor: AppColors.scaffoldBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                onPressed: () {
                  onAdd(controller.text.trim());
                  Navigator.pop(ctx);
                },
                child: Text('Issue Ticket', style: AppTextStyle.sectionTitle),
              ),
            ),
          ],
        ),
      );
    },
  );
}

void showQrEnrollmentModal(
  BuildContext context,
  Map service,
  Function(String) onAddQr,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Branch QR Code', style: AppTextStyle.sectionTitle),
            const SizedBox(height: 4),
            Text(
              'Let customers scan this QR code to join your queue.',
              style: AppTextStyle.body.copyWith(fontSize: 12.5),
            ),
            const SizedBox(height: 16),

            // Branch QR Display Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primaryColor,
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.qr_code_2_rounded,
                      size: 110,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Branch ID: ${(service['id'] ?? 'srv_01').toString().toUpperCase()}',
                    style: AppTextStyle.button.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Test Button to Simulate a Customer Scanning
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                onPressed: () {
                  onAddQr('QR Guest');
                  Navigator.pop(ctx);
                },
                child: Text(
                  'Simulate Customer Scan',
                  style: AppTextStyle.sectionTitle,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}