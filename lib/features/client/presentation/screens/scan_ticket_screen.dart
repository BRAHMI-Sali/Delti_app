import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../data/models/service_model.dart';
import '../../data/repositories/ticket_repository.dart';
import '../../logic/service_cubit.dart';
import '../../logic/ticket_cubit.dart';

/// Scans a branch QR or paper ticket QR and generates/saves the ticket immediately.
class ScanTicketScreen extends StatefulWidget {
  const ScanTicketScreen({super.key});

  @override
  State<ScanTicketScreen> createState() => _ScanTicketScreenState();
}

class _ScanTicketScreenState extends State<ScanTicketScreen>
    with WidgetsBindingObserver {
  MobileScannerController _scannerController = _createController();
  bool _isScanned = false;
  bool _isStarting = false;
  bool _isCameraRunning = false;
  String? _cameraError;
  int _controllerRevision = 0;
  PermissionStatus _cameraStatus = PermissionStatus.denied;

  static MobileScannerController _createController() {
    return MobileScannerController(
      autoStart: false,
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      formats: const [BarcodeFormat.qrCode],
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    setState(() => _cameraStatus = status);
    if (status.isGranted) {
      await _startCamera();
    }
  }

  Future<void> _refreshPermissionAndStart() async {
    final status = await Permission.camera.status;
    if (!mounted) return;
    if (status != _cameraStatus) {
      setState(() => _cameraStatus = status);
    }
    if (status.isGranted && _cameraError == null) {
      await _startCamera();
    }
  }

  Future<void> _startCamera() async {
    if (!mounted || _isStarting || _isCameraRunning) return;
    if (!_cameraStatus.isGranted) return;

    setState(() {
      _isStarting = true;
      _cameraError = null;
    });

    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    try {
      await _scannerController.start();
      if (!mounted) return;
      setState(() {
        _isStarting = false;
        _isCameraRunning = true;
      });
    } on MobileScannerException catch (error) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      try {
        await _scannerController.stop();
      } catch (_) {}
      try {
        await _scannerController.start();
        if (!mounted) return;
        setState(() {
          _isStarting = false;
          _isCameraRunning = true;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _isStarting = false;
          _isCameraRunning = false;
          _cameraError = _cameraErrorMessage(error);
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isStarting = false;
        _isCameraRunning = false;
        _cameraError =
            'Camera could not start. Close other apps using the camera and try again.';
      });
    }
  }

  Future<void> _stopCamera() async {
    if (!_isCameraRunning && !_isStarting) return;
    try {
      await _scannerController.stop();
    } catch (_) {}
    if (!mounted) return;
    if (_isCameraRunning || _isStarting) {
      setState(() {
        _isCameraRunning = false;
        _isStarting = false;
      });
    }
  }

  Future<void> _retryCamera() async {
    final previousController = _scannerController;
    setState(() {
      _cameraError = null;
      _isStarting = false;
      _isCameraRunning = false;
      _controllerRevision++;
      _scannerController = _createController();
    });
    unawaited(_disposeController(previousController));
    await _startCamera();
  }

  Future<void> _disposeController(MobileScannerController controller) async {
    try {
      await controller.stop();
    } catch (_) {}
    try {
      await controller.dispose();
    } catch (_) {}
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    setState(() => _cameraStatus = status);
    if (status.isGranted) {
      await _startCamera();
    }
  }

  Future<void> _openSettings() async {
    await openAppSettings();
  }

  Future<void> _toggleTorch() async {
    if (!_isCameraRunning || _cameraError != null) return;
    try {
      await _scannerController.toggleTorch();
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _refreshPermissionAndStart();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _stopCamera();
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_disposeController(_scannerController));
    super.dispose();
  }

  String _cameraErrorMessage(MobileScannerException error) {
    return switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied =>
        'Camera permission is required. Enable it in Android Settings.',
      MobileScannerErrorCode.controllerDisposed =>
        'The scanner was closed. Tap Try Again.',
      MobileScannerErrorCode.genericError =>
        'Camera could not start. Close other apps using the camera and try again.',
      _ => 'Camera unavailable. Please try again.',
    };
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 150),
          backgroundColor: AppColors.secondaryColor,
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
  }

  Future<void> _resetScanLockAfterDelay() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _isScanned = false);
    }
  }

  Widget _buildCameraErrorPanel(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.no_photography_rounded,
              color: Colors.white70,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _retryCamera,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Back',
                style: TextStyle(color: AppColors.primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleScannedCode(String rawValue) async {
    if (_isScanned) return;
    setState(() => _isScanned = true);

    try {
      // 1. Provider-generated branch QR: delti://branch?serviceId=...&name=...&org=...
      final scannedBranch = ScannedBranch.parse(rawValue);
      if (scannedBranch != null) {
        final serviceId = scannedBranch.serviceId;
        final serviceCubit = context.read<ServiceCubit>();
        await serviceCubit.loadServices();
        final services = serviceCubit.state.allServices;

        ServiceModel? service;
        for (final candidate in services) {
          if (candidate.id.trim().toLowerCase() ==
              serviceId.trim().toLowerCase()) {
            service = candidate;
            break;
          }
        }

        final orgLabel = scannedBranch.organization.isNotEmpty
            ? scannedBranch.organization
            : 'Delti Branch';
        service ??= ServiceModel(
          id: serviceId,
          name: scannedBranch.name.isNotEmpty
              ? scannedBranch.name
              : 'Branch Service',
          organization: orgLabel,
          category: ServiceCategory.fromString(orgLabel),
        );

        final ticketCubit = context.read<TicketCubit>();
        await ticketCubit.bookTicket(service);
        if (!mounted) return;
        if (ticketCubit.state.hasError) {
          _showFeedback(
            ticketCubit.state.errorMessage ?? 'Could not join this branch.',
          );
          await _resetScanLockAfterDelay();
          return;
        }

        final generatedNumber = ticketCubit.state.lastBookedTicket?.ticketNumber;
        _showFeedback(
          generatedNumber != null
              ? 'Ticket #$generatedNumber generated for ${service.name}!'
              : 'Joined ${service.name}!',
        );
        Navigator.pop(context, true);
        return;
      }

      // 2. Paper ticket QR: serviceId|organization|serviceName|ticketNumber
      final scanned = TicketCubit.parseScannedQr(rawValue);
      if (scanned == null) {
        _showFeedback('Unrecognized QR code: "$rawValue"');
        await _resetScanLockAfterDelay();
        return;
      }

      final services = context.read<ServiceCubit>().state.allServices;
      ServiceModel? service;
      for (final s in services) {
        if (s.id.trim().toLowerCase() ==
            scanned.serviceId.trim().toLowerCase()) {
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
        _showFeedback(
          ticketCubit.state.errorMessage ?? 'Could not add this ticket.',
        );
        await _resetScanLockAfterDelay();
        return;
      }

      _showFeedback(
        'Ticket #${scanned.ticketNumber} (${scanned.serviceName}) added!',
      );
      Navigator.pop(context, true);
    } catch (e) {
      _showFeedback('Scan failed: $e');
      await _resetScanLockAfterDelay();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (!_cameraStatus.isGranted)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white70,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Camera permission is required to scan QR codes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _cameraStatus.isPermanentlyDenied
                          ? _openSettings
                          : _requestCameraPermission,
                      child: Text(
                        _cameraStatus.isPermanentlyDenied
                            ? 'Open Camera Settings'
                            : 'Allow Camera',
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (_cameraError != null)
            _buildCameraErrorPanel(_cameraError!)
          else
            MobileScanner(
              key: ValueKey(_controllerRevision),
              controller: _scannerController,
              onDetect: (capture) {
                if (_isScanned) return;
                for (final barcode in capture.barcodes) {
                  final raw = barcode.rawValue;
                  if (raw != null && raw.trim().isNotEmpty) {
                    _handleScannedCode(raw);
                    break;
                  }
                }
              },
              errorBuilder: (context, error, child) {
                return _buildCameraErrorPanel(_cameraErrorMessage(error));
              },
            ),

          if (_cameraStatus.isGranted && _isStarting && _cameraError == null)
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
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
                      onPressed: _toggleTorch,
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