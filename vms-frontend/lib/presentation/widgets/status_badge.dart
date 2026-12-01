import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
  });

  factory StatusBadge.vehicleStatus(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return const StatusBadge(label: 'ACTIVE', color: AppColors.statusActive);
      case 'MAINTENANCE':
        return const StatusBadge(
            label: 'MAINTENANCE', color: AppColors.statusMaintenance);
      case 'INACTIVE':
      default:
        return const StatusBadge(
            label: 'INACTIVE', color: AppColors.statusInactive);
    }
  }

  factory StatusBadge.driverStatus(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return const StatusBadge(label: 'ACTIVE', color: AppColors.success);
      case 'ON_LEAVE':
        return const StatusBadge(label: 'ON LEAVE', color: AppColors.warning);
      case 'INACTIVE':
      default:
        return const StatusBadge(
            label: 'INACTIVE', color: AppColors.statusInactive);
    }
  }

  factory StatusBadge.documentExpiry(String expiryStatus, int? daysUntilExpiry) {
    switch (expiryStatus.toUpperCase()) {
      case 'EXPIRED':
        final days = daysUntilExpiry != null ? ' (${daysUntilExpiry.abs()}d ago)' : '';
        return StatusBadge(label: 'EXPIRED$days', color: AppColors.error);
      case 'EXPIRING_SOON':
        final days = daysUntilExpiry != null ? ' (${daysUntilExpiry}d left)' : '';
        return StatusBadge(
            label: 'EXPIRING SOON$days', color: AppColors.warning);
      case 'VALID':
        return const StatusBadge(label: 'VALID', color: AppColors.success);
      case 'NO_EXPIRY':
      default:
        return const StatusBadge(
            label: 'NO EXPIRY', color: AppColors.statusInactive);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
