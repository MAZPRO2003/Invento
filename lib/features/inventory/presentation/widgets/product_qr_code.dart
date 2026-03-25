import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/features/inventory/domain/product.dart';

class ProductQRCode extends StatelessWidget {
  final Product product;
  final double size;

  const ProductQRCode({
    super.key,
    required this.product,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: QrImageView(
        data: product.sku,
        version: QrVersions.auto,
        size: size,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: AppColors.primary,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
