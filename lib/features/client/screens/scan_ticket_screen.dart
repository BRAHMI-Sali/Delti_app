import 'package:flutter/material.dart';
import '../../../core/data/dummy_data.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/widgets/app_botnav.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../logic/client_logic.dart';
import 'scan_ticket_screen.dart' ;
import 'ticket_screen.dart';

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

  void _handleScannedCode(String rawValue) {
    if (_isScanned) return;
    setState(() => _isScanned = true);

    // Expected QR format: "DELTI|srv_01|Main Post Office|152"
    final parts = rawValue.split('|');
    final String serviceId = parts.length > 1 ? parts[1] : 'srv_01';
    final int ticketNum = parts.length > 3
        ? (int.tryParse(parts[3]) ?? 152)
        : (150 + AppDummyData.myTicketsToday.length);

    // Find matching service from AppDummyData
    final service = AppDummyData.services.firstWhere(
      (s) => s['id'] == serviceId,
      orElse: () => AppDummyData.services.first,
    );

    final newTicket = {
      'id': 'tkt_${DateTime.now().millisecondsSinceEpoch}',
      'ticketNumber': ticketNum,
      'serviceId': service['id'],
      'serviceName': parts.length > 2 ? parts[2] : service['name'],
      'category': '${service['organization']} • Scanned Pass',
      'categoryIcon': service['categoryIcon'] ?? Icons.send_outlined,
      'imageUrl': service['imageUrl'],
      'closesAt': service['closesAt'] ?? '17:00',
      'queueStatus': 'Active',
      'aheadOfYou': service['waitingCount'] ?? 4,
      'stillInQueue': (service['waitingCount'] ?? 4) + 5,
      'remainingPlaces': 12,
      'estWaitMinutes': service['estWaitMinutes'] ?? 10,
      'expectedTime': '10:45',
      'notifyMe': true,
      'isNextSoon': false,
    };

    // Add the new ticket to the top of today's list
    AppDummyData.myTicketsToday.insert(0, newTicket);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.secondaryColor,
        content: Text(
          'Ticket #$ticketNum (${newTicket['serviceName']}) added!',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );

    // Return true so MyTicketsScreen refreshes its list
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
