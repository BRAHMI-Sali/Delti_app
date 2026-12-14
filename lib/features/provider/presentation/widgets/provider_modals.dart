import 'package:delti_app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';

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
      final l10n = ctx.l10n;
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.registerWalkInTitle, style: AppTextStyle.sectionTitle),
            const SizedBox(height: 6),
            Text(l10n.walkInSubtitle, style: AppTextStyle.body),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: l10n.visitorNameOptional,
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
                child: Text(l10n.issueTicket, style: AppTextStyle.sectionTitle),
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
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final l10n = ctx.l10n;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.branchQrTitle, style: AppTextStyle.sectionTitle),
            const SizedBox(height: 4),
            Text(
              l10n.branchQrSubtitle,
              style: AppTextStyle.body.copyWith(fontSize: 12.5),
            ),
            const SizedBox(height: 16),

            // Branch QR Display Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primaryColor, width: 1.5),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Builder(
                      builder: (_) {
                        final serviceId =
                            (service['id'] ?? '').toString().trim();
                        final serviceName =
                            (service['name'] ?? '').toString().trim();
                        final organization = (service['organization'] ??
                                service['category'] ??
                                '')
                            .toString()
                            .trim();
                        // Stable branch QR payload (one per service/branch).
                        final qrData =
                            'delti://branch?serviceId=${Uri.encodeComponent(serviceId)}'
                            '&name=${Uri.encodeComponent(serviceName)}'
                            '&org=${Uri.encodeComponent(organization)}';
                        return QrImageView(
                          data: qrData,
                          version: QrVersions.auto,
                          size: 210,
                          padding: const EdgeInsets.all(8),
                          backgroundColor: Colors.white,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: Colors.black,
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: Colors.black,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      l10n.branchId(
                        (service['id'] ?? '').toString().toUpperCase(),
                      ),
                      style: AppTextStyle.button.copyWith(fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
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
                  onAddQr(l10n.qrGuest);
                  Navigator.pop(ctx);
                },
                child: Text(
                  l10n.simulateScan,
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