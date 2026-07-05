import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';

/// QR code detail screen with download and share options.
class QrDetailScreen extends ConsumerWidget {
  final String productId;
  const QrDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              // TODO: Share QR code
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // QR Code large preview
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: QrImageView(
                  data: 'smartqr://product/$productId',
                  version: QrVersions.auto,
                  size: 220,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.roundedOuter,
                    color: Color(0xFF4F46E5),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.roundedOutsideCorners,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Product info
              Text(
                'Product Name',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'SKU: PRD-1001',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                    ),
              ),
              const SizedBox(height: 32),

              // Action buttons
              AppButton(
                label: 'Download QR Code',
                icon: Icons.download_outlined,
                onPressed: () {
                  // TODO: Download QR as PNG
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('QR Code downloaded!'),
                      backgroundColor: AppTheme.accentEmerald,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Download as PDF',
                icon: Icons.picture_as_pdf_outlined,
                isOutlined: true,
                onPressed: () {
                  // TODO: Generate single-product PDF
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
