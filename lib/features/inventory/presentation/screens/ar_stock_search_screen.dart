import 'package:flutter/material.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';

class ArStockSearchScreen extends StatelessWidget {
  const ArStockSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Mock Camera Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1553413077-190dd305871c?auto=format&fit=crop&q=80&w=1200'),
                  fit: BoxFit.cover,
                  opacity: 0.7,
                ),
              ),
            ),
          ),
          // AR Overlays
          _buildArTag(
            top: 200,
            left: 50,
            label: 'SKU: AP-IP-15',
            name: 'iPhone 15 Pro',
            stock: '12 units',
          ),
          _buildArTag(
            top: 400,
            right: 80,
            label: 'SKU: AP-MBA-M2',
            name: 'MacBook Air M2',
            stock: '5 units',
            isLow: true,
          ),
          // UI Buttons
          Positioned(
            top: 40,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome, color: AppColors.accent, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'AR Mode Active: Tracking Stock',
                      style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArTag({
    required double top,
    double? left,
    double? right,
    required String label,
    required String name,
    required String stock,
    bool isLow = false,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white .withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: (isLow ? Colors.red : Colors.green) .withValues(alpha: 0.3), blurRadius: 10, spreadRadius: 2),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                Text(label, style: AppTextStyles.caption),
                const Divider(height: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inventory_2, size: 14, color: isLow ? AppColors.error : AppColors.primary),
                    const SizedBox(width: 4),
                    Text(stock, style: AppTextStyles.caption.copyWith(color: isLow ? AppColors.error : AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_drop_down, color: Colors.white, size: 30),
        ],
      ),
    );
  }
}
