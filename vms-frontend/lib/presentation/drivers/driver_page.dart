import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/driver.dart';
import '../blocs/driver_cubit.dart';
import '../widgets/status_badge.dart';
import 'driver_form_dialog.dart';

class DriverPage extends StatefulWidget {
  const DriverPage({super.key});

  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openForm([Driver? driver]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => DriverFormDialog(driver: driver),
    );
  }

  Future<void> _delete(Driver driver) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Driver'),
        content: Text(
          'Are you sure you want to delete ${driver.fullName}? '
          'Any vehicles assigned to this driver will be unassigned.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && driver.id != null && mounted) {
      await context.read<DriverCubit>().deleteDriver(driver.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('yyyy-MM-dd');

    return BlocListener<DriverCubit, DriverState>(
      listenWhen: (prev, curr) =>
          curr.status == DriverLoadStatus.failure &&
          curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage ?? 'Request failed')),
        );
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1250),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 12,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fleet Drivers',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage driver profiles, licenses, and vehicle assignments',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.person_add_outlined),
                      label: const Text('Add Driver'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                BlocBuilder<DriverCubit, DriverState>(
                  builder: (context, state) {
                    final cubit = context.read<DriverCubit>();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 320),
                                  child: TextField(
                                    controller: _searchCtrl,
                                    textInputAction: TextInputAction.search,
                                    onSubmitted: (q) =>
                                        cubit.loadDrivers(query: q, page: 0),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Search by name, license, phone...',
                                      prefixIcon: const Icon(Icons.search),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.arrow_forward),
                                        onPressed: () => cubit.loadDrivers(
                                          query: _searchCtrl.text,
                                          page: 0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 180,
                                  child: DropdownButtonFormField<String?>(
                                    initialValue: state.statusFilter,
                                    decoration: const InputDecoration(
                                        labelText: 'Status'),
                                    items: const [
                                      DropdownMenuItem(
                                          value: null,
                                          child: Text('All Statuses')),
                                      DropdownMenuItem(
                                          value: 'ACTIVE',
                                          child: Text('ACTIVE')),
                                      DropdownMenuItem(
                                          value: 'ON_LEAVE',
                                          child: Text('ON LEAVE')),
                                      DropdownMenuItem(
                                          value: 'INACTIVE',
                                          child: Text('INACTIVE')),
                                    ],
                                    onChanged: (v) => cubit.loadDrivers(
                                      statusFilter: v,
                                      clearStatusFilter: v == null,
                                      page: 0,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Refresh',
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    cubit.loadDrivers(
                                      query: '',
                                      clearStatusFilter: true,
                                      page: 0,
                                    );
                                  },
                                  icon: const Icon(Icons.refresh),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (state.status == DriverLoadStatus.loading &&
                            state.drivers.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(48),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (state.drivers.isEmpty)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(48),
                              child: Center(child: Text('No drivers found')),
                            ),
                          )
                        else
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                columns: const [
                                  DataColumn(label: Text('Full Name')),
                                  DataColumn(label: Text('License No')),
                                  DataColumn(label: Text('Phone')),
                                  DataColumn(label: Text('License Expiry')),
                                  DataColumn(label: Text('Vehicles')),
                                  DataColumn(label: Text('Status')),
                                  DataColumn(label: Text('Actions')),
                                ],
                                rows: state.drivers.map((d) {
                                  return DataRow(cells: [
                                    DataCell(Text(
                                      d.fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    )),
                                    DataCell(Text(d.licenseNumber)),
                                    DataCell(Text(d.phone)),
                                    DataCell(Text(d.licenseExpiryDate != null
                                        ? dateFmt.format(d.licenseExpiryDate!)
                                        : '—')),
                                    DataCell(Text('${d.assignedVehicleCount}')),
                                    DataCell(
                                        StatusBadge.driverStatus(d.status)),
                                    DataCell(Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Edit',
                                          icon:
                                              const Icon(Icons.edit_outlined),
                                          onPressed: () => _openForm(d),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete',
                                          icon: const Icon(
                                              Icons.delete_outline,
                                              color: AppColors.error),
                                          onPressed: () => _delete(d),
                                        ),
                                      ],
                                    )),
                                  ]);
                                }).toList(),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
