import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../logic/client_logic.dart';

class ClientBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ClientBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 40,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed ?? () => Navigator.pop(context),
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.secondaryColor,
          size: 18,
        ),
      ),
    );
  }
}

class ClientStatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const ClientStatItem({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            height: 46,
            width: 46,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.decorativeColor1,
            ),
            child: Icon(icon, size: 26, color: AppColors.secondaryColor),
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyle.sectionTitle),
          const SizedBox(height: 3),
          Text(label, style: AppTextStyle.body),
          Text('this week', style: AppTextStyle.body),
        ],
      ),
    );
  }
}

class ClientMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const ClientMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: ListTile(
        leading: Container(
          height: 40,
          width: 40,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.decorativeColor1,
          ),
          child: Icon(icon, color: AppColors.secondaryColor, size: 21),
        ),
        title: Text(title, style: AppTextStyle.button),
        subtitle: Text(subtitle, style: AppTextStyle.body),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: AppColors.secondaryColor,
        ),
        onTap: onTap,
      ),
    );
  }
}

class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const DeleteAccountDialog(),
    );
  }

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isConfirmedStep = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _handleConfirm() {
    if (!_isConfirmedStep) {
      setState(() => _isConfirmedStep = true);
      return;
    }

    final error = ClientLogic.deleteAccount(_passwordController.text);
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);

    Navigator.pop(context);

    messenger.showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.secondaryColor,
        content: Text(
          'Your account has been deleted.',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );

    navigator.pushNamedAndRemoveUntil('Login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: const BoxDecoration(
              color: AppColors.decorativeColor2,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.secondaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _isConfirmedStep ? 'Confirm Password' : 'Delete Account?',
              style: AppTextStyle.sectionTitle,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isConfirmedStep
                ? 'Please enter your account password to permanently delete your Delti account.'
                : 'Are you sure you want to delete your account? All your active tickets and queue history will be permanently removed.',
            style: AppTextStyle.body,
          ),
          if (_isConfirmedStep) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: AppTextStyle.body,
                errorText: _errorMessage,
                errorStyle: const TextStyle(
                  color: AppColors.secondaryColor,
                  fontWeight: FontWeight.w600,
                ),
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.secondaryColor,
                  size: 20,
                ),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.secondaryColor,
                    size: 20,
                  ),
                ),
                filled: true,
                fillColor: AppColors.scaffoldBackground,
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.secondaryColor,
                    width: 1.5,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.secondaryColor,
                    width: 1.5,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.secondaryColor,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: AppTextStyle.body),
        ),
        ElevatedButton(
          onPressed: _handleConfirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondaryColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            _isConfirmedStep ? 'Delete Permanently' : 'Yes, Continue',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

class EmptyTicketsState extends StatelessWidget {
  const EmptyTicketsState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 68,
            width: 68,
            decoration: const BoxDecoration(
              color: AppColors.decorativeColor2,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.confirmation_number_outlined,
              size: 34,
              color: AppColors.secondaryColor,
            ),
          ),
          const SizedBox(height: 12),
          Text('No active tickets today', style: AppTextStyle.sectionTitle),
          const SizedBox(height: 4),
          Text(
            'Scan a kiosk QR code to track your turn.',
            style: AppTextStyle.body,
          ),
        ],
      ),
    );
  }
}

class TicketSummaryCard extends StatelessWidget {
  final Map<String, dynamic> ticket;
  final VoidCallback onTap;

  const TicketSummaryCard({
    super.key,
    required this.ticket,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = ticket['queueStatus'] == 'Active';
    final int ticketNum = ticket['ticketNumber'] ?? 0;
    final int waitMin = ticket['estWaitMinutes'] ?? 0;
    final String serviceName = ticket['serviceName']?.toString() ?? 'Service';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 54,
              width: 54,
              decoration: const BoxDecoration(
                color: AppColors.decorativeColor2,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '#$ticketNum',
                  style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    serviceName,
                    style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 9,
                        color: isActive
                            ? Colors.green
                            : AppColors.secondaryColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isActive ? 'Active • ~$waitMin min' : 'Suspended',
                        style: AppTextStyle.body,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: AppColors.secondaryColor,
            ),
          ],
        ),
      ),
    );
  }
}

class QrScannerFrameCard extends StatelessWidget {
  const QrScannerFrameCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 190,
            width: 190,
            decoration: BoxDecoration(
              color: AppColors.decorativeColor2,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.primaryColor, width: 2.5),
            ),
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              size: 96,
              color: AppColors.secondaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Align the kiosk QR code inside the frame',
            textAlign: TextAlign.center,
            style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Your digital ticket will sync automatically.',
            textAlign: TextAlign.center,
            style: AppTextStyle.body,
          ),
        ],
      ),
    );
  }
}
