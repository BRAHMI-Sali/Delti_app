import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../data/models/service_model.dart';
import '../../logic/service_cubit.dart';
import '../../logic/ticket_cubit.dart';

/// Scans a paper ticket QR and saves it to the account.
class ScanTicketScreen extends StatefulWidget {
  const ScanTicketScreen({super.key});

  @override
  State<ScanTicketScreen> createState() => _ScanTicketScreenState();
}

class _ScanTicketScreenState extends State<ScanTicketScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isScanned = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _handleScannedCode(String rawValue) async {
    if (_isScanned) return;
    setState(() => _isScanned = true);

    final scanned = TicketCubit.parseScannedQr(rawValue);
    if (scanned == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: Text(
            'This QR code is not a Delti ticket.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
      setState(() => _isScanned = false);
      return;
    }

    // Use the branch data if we have it.
    final services = context.read<ServiceCubit>().state.allServices;
    ServiceModel? service;
    for (final s in services) {
      if (s.id == scanned.serviceId) {
        service = s;
        break;
      }
    }
    final aheadOfYou = service == null
        ? 0
        : math.max(0, scanned.ticketNumber - service.nowServing - 1);

    final ticketCubit = context.read<TicketCubit>();
    await ticketCubit.bookScannedTicket(
      scanned,
      aheadOfYou: aheadOfYou,
      estWaitMinutes: service?.estWaitMinutes ?? 10,
      closesAt: service?.closesAt ?? '17:00',
    );

    if (!mounted) return;
    if (ticketCubit.state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: Text(
            ticketCubit.state.errorMessage ?? 'Could not add this ticket.',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
      setState(() => _isScanned = false);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.secondaryColor,
        content: Text(
          'Ticket #${scanned.ticketNumber} (${scanned.serviceName}) added!',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );

    // Cubit state is already updated.
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Live Camera Viewfinder
          MobileScanner(
            controller: _scannerController,
            onDetect: (capture) {
              final barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                _handleScannedCode(barcodes.first.rawValue!);
              }
            },
          ),

          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.primaryColor, width: 3),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    height: 42,
                    width: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Scan Ticket QR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 42,
                    width: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _scannerController.toggleTorch(),
                      icon: const Icon(
                        Icons.flash_on_rounded,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            left: 20,
            right: 20,
            bottom: 36,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Align the kiosk QR code inside the frame',
                    textAlign: TextAlign.center,
                    style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your physical paper ticket will be linked to your Delti account.',
                    textAlign: TextAlign.center,
                    style: AppTextStyle.body,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
