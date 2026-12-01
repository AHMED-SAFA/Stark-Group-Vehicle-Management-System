import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/entities/driver.dart';
import '../blocs/dashboard_cubit.dart';
import '../blocs/driver_cubit.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/status_badge.dart';

class DashboardPage extends StatelessWidget {
  final VoidCallback onNavigateToVehicles;
  final VoidCallback onNavigateToDrivers;

  const DashboardPage({
    super.key,
    required this.onNavigateToVehicles,
    required this.onNavigateToDrivers,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFmt = DateFormat('yyyy-MM-dd');

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state.status == DashboardStatus.loading && state.summary == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final summary = state.summary;
        if (summary == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.errorMessage ?? 'Unable to load dashboard summary'),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    context.read<DashboardCubit>().loadSummary();
                    context.read<DriverCubit>().loadAllDrivers();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final isMobile = MediaQuery.sizeOf(context).width < 650;

        return RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              context.read<DashboardCubit>().loadSummary(),
              context.read<DriverCubit>().loadAllDrivers(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1250),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Stark Group Fleet Overview',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Real-time fleet status, document compliance, drivers & maintenance analytics',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                context.read<DashboardCubit>().loadSummary();
                                context.read<DriverCubit>().loadAllDrivers();
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                            ),
                            FilledButton.icon(
                              onPressed: onNavigateToVehicles,
                              icon: const Icon(Icons.directions_car),
                              label: const Text('Manage Fleet'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildKpiGrid(context, summary, currency),
                    const SizedBox(height: 20),
                    DashboardChartsSection(summary: summary),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final twoCols = constraints.maxWidth >= 900;
                        final docCard = _buildDocumentAlertsCard(
                            context, summary, dateFmt);
                        final maintCard = _buildMaintenanceStatsCard(
                            context, summary, currency, dateFmt);
                        if (twoCols) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: docCard),
                              const SizedBox(width: 20),
                              Expanded(child: maintCard),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            docCard,
                            const SizedBox(height: 20),
                            maintCard,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildDriversOverviewCard(context, summary, dateFmt),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildKpiGrid(
    BuildContext context,
    DashboardSummary summary,
    NumberFormat currency,
  ) {
    final cards = [
      _KpiData(
        title: 'Total Vehicles',
        value: '${summary.totalVehicles}',
        subtitle: '${summary.assignedVehicles} assigned to drivers',
        icon: Icons.directions_car_filled,
        color: AppColors.primary,
      ),
      _KpiData(
        title: 'Active Vehicles',
        value: '${summary.activeVehicles}',
        subtitle: '${summary.inactiveVehicles} inactive',
        icon: Icons.check_circle_outline,
        color: AppColors.statusActive,
      ),
      _KpiData(
        title: 'Under Maintenance',
        value: '${summary.maintenanceVehicles}',
        subtitle: '${summary.totalMaintenanceRecords} total service logs',
        icon: Icons.build_circle_outlined,
        color: AppColors.statusMaintenance,
      ),
      _KpiData(
        title: 'Document Alerts',
        value: '${summary.expiredDocuments + summary.expiringSoonDocuments}',
        subtitle:
            '${summary.expiredDocuments} expired • ${summary.expiringSoonDocuments} expiring soon',
        icon: Icons.warning_amber_rounded,
        color: summary.expiredDocuments > 0
            ? AppColors.error
            : AppColors.warning,
      ),
      _KpiData(
        title: 'Total Drivers',
        value: '${summary.totalDrivers}',
        subtitle: '${summary.activeDrivers} active drivers',
        icon: Icons.badge_outlined,
        color: AppColors.info,
      ),
      _KpiData(
        title: 'Total Maintenance Cost',
        value: currency.format(summary.totalMaintenanceCost),
        subtitle:
            '${currency.format(summary.currentMonthMaintenanceCost)} this month',
        icon: Icons.payments_outlined,
        color: AppColors.accentDark,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final cols = maxW >= 900 ? 3 : (maxW >= 560 ? 2 : 1);
        const spacing = 16.0;
        final cardWidth = (maxW - (cols - 1) * spacing) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((c) => SizedBox(
                    width: cardWidth,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: c.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(c.icon, color: c.color, size: 26),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    c.value,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    c.subtitle,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildDocumentAlertsCard(
    BuildContext context,
    DashboardSummary summary,
    DateFormat dateFmt,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'Document Expiry Tracking',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${summary.totalDocuments} total (${summary.validDocuments} valid)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const Divider(height: 24),
            if (summary.documentAlerts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('No expired or expiring-soon documents.'),
                ),
              )
            else
              ...summary.documentAlerts.map(
                (doc) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.description_outlined,
                    color: doc.expiryStatus == 'EXPIRED'
                        ? AppColors.error
                        : AppColors.warning,
                  ),
                  title: Text(
                    '${doc.vehicleNumber ?? 'Vehicle #${doc.vehicleId}'} • ${doc.documentType.replaceAll('_', ' ')}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'File: ${doc.fileName}'
                        '${doc.expiryDate != null ? ' • Expires ${dateFmt.format(doc.expiryDate!)}' : ''}',
                      ),
                      const SizedBox(height: 4),
                      StatusBadge.documentExpiry(
                        doc.expiryStatus,
                        doc.daysUntilExpiry,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceStatsCard(
    BuildContext context,
    DashboardSummary summary,
    NumberFormat currency,
    DateFormat dateFmt,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'Recent Maintenance Logs',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${summary.totalMaintenanceRecords} records',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const Divider(height: 24),
            if (summary.recentMaintenance.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('No maintenance records logged yet.'),
                ),
              )
            else
              ...summary.recentMaintenance.map(
                (rec) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.build_outlined,
                    color: AppColors.statusMaintenance,
                  ),
                  title: Text(
                    '${rec.vehicleNumber ?? 'Vehicle #${rec.vehicleId}'} • ${rec.maintenanceType.replaceAll('_', ' ')}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${rec.workshopVendor} • ${dateFmt.format(rec.maintenanceDate)}',
                  ),
                  trailing: Text(
                    currency.format(rec.cost),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriversOverviewCard(
    BuildContext context,
    DashboardSummary summary,
    DateFormat dateFmt,
  ) {
    final drivers = context.watch<DriverCubit>().state.allDrivers;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Driver Details & Directory',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${summary.totalDrivers} drivers • ${summary.activeDrivers} active • ${summary.assignedVehicles} vehicles assigned',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: onNavigateToDrivers,
                  icon: const Icon(Icons.badge_outlined),
                  label: const Text('Manage Drivers'),
                ),
              ],
            ),
            const Divider(height: 24),
            if (drivers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text('No drivers registered yet.')),
              )
            else
              ...drivers.take(6).map(
                    (d) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () => _showDriverDetailsDialog(context, d, dateFmt),
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.12),
                        child: Text(
                          d.fullName.isNotEmpty
                              ? d.fullName[0].toUpperCase()
                              : 'D',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        d.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'License: ${d.licenseNumber} • Phone: ${d.phone} • ${d.assignedVehicleCount} vehicle(s)',
                      ),
                      trailing: StatusBadge.driverStatus(d.status),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  void _showDriverDetailsDialog(
    BuildContext context,
    Driver driver,
    DateFormat dateFmt,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.badge_outlined, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(driver.fullName)),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Status', driver.status),
              _detailRow('License Number', driver.licenseNumber),
              _detailRow(
                'License Expiry',
                driver.licenseExpiryDate != null
                    ? dateFmt.format(driver.licenseExpiryDate!)
                    : 'Not specified',
              ),
              _detailRow('Phone', driver.phone),
              _detailRow('Email', driver.email ?? 'Not specified'),
              _detailRow('Address', driver.address ?? 'Not specified'),
              _detailRow(
                  'Assigned Vehicles', '${driver.assignedVehicleCount}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              onNavigateToDrivers();
            },
            child: const Text('Go to Drivers'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiData {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _KpiData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
