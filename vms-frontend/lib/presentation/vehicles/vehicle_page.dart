import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../domain/entities/vehicle.dart';
import '../blocs/driver_cubit.dart';
import '../blocs/vehicle_cubit.dart';
import '../widgets/status_badge.dart';
import 'vehicle_detail_dialog.dart';
import 'vehicle_form_dialog.dart';

class VehiclePage extends StatefulWidget {
  const VehiclePage({super.key});

  @override
  State<VehiclePage> createState() => _VehiclePageState();
}

class _VehiclePageState extends State<VehiclePage> {
  final _searchController = TextEditingController();
  static const _pageSizes = [10, 20, 30, 50];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm([Vehicle? vehicle]) async {
    await context.read<DriverCubit>().loadAllDrivers();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => VehicleFormDialog(vehicle: vehicle),
    );
  }

  Future<void> _openDetails(Vehicle vehicle) async {
    await showDialog<void>(
      context: context,
      builder: (_) => VehicleDetailDialog(vehicle: vehicle),
    );
  }

  Future<void> _delete(Vehicle vehicle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.confirmDeleteTitle),
        content: Text(
          'Are you sure you want to delete ${vehicle.vehicleNumber}? '
          'This will also remove its documents and maintenance history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && vehicle.id != null && mounted) {
      await context.read<VehicleCubit>().deleteVehicle(vehicle.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VehicleCubit, VehicleState>(
      listenWhen: (previous, current) =>
          current.status == VehicleLoadStatus.failure &&
          current.errorMessage != previous.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage ?? 'Request failed')),
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 750;
          final horizontalPadding = isMobile ? 16.0 : 24.0;
          return SingleChildScrollView(
            padding: EdgeInsets.all(horizontalPadding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1250),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _pageHeader(isMobile),
                    const SizedBox(height: 16),
                    _filtersBar(context),
                    const SizedBox(height: 16),
                    _vehicleList(isMobile),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _pageHeader(bool isMobile) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fleet Vehicles',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Search, filter, assign drivers, and manage documents & maintenance',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        FilledButton.icon(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text(AppStrings.registerVehicle),
        ),
      ],
    );
  }

  Widget _filtersBar(BuildContext context) {
    final state = context.watch<VehicleCubit>().state;
    final cubit = context.read<VehicleCubit>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (query) => cubit.loadVehicles(
                  query: query,
                  page: 0,
                ),
                decoration: InputDecoration(
                  hintText: 'Search vehicle no, brand, model, driver...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Search',
                    onPressed: () => cubit.loadVehicles(
                      query: _searchController.text,
                      page: 0,
                    ),
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 170,
              child: DropdownButtonFormField<String?>(
                initialValue: state.statusFilter,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('All Statuses')),
                  DropdownMenuItem(value: 'ACTIVE', child: Text('ACTIVE')),
                  DropdownMenuItem(value: 'INACTIVE', child: Text('INACTIVE')),
                  DropdownMenuItem(
                      value: 'MAINTENANCE', child: Text('MAINTENANCE')),
                ],
                onChanged: (val) => cubit.loadVehicles(
                  statusFilter: val,
                  clearStatusFilter: val == null,
                  page: 0,
                ),
              ),
            ),
            SizedBox(
              width: 150,
              child: DropdownButtonFormField<String?>(
                initialValue: state.typeFilter,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('All Types')),
                  DropdownMenuItem(value: 'CAR', child: Text('CAR')),
                  DropdownMenuItem(value: 'SUV', child: Text('SUV')),
                  DropdownMenuItem(value: 'TRUCK', child: Text('TRUCK')),
                  DropdownMenuItem(value: 'VAN', child: Text('VAN')),
                  DropdownMenuItem(value: 'BIKE', child: Text('BIKE')),
                ],
                onChanged: (val) => cubit.loadVehicles(
                  typeFilter: val,
                  clearTypeFilter: val == null,
                  page: 0,
                ),
              ),
            ),
            SizedBox(
              width: 210,
              child: DropdownButtonFormField<String>(
                initialValue: '${state.sortBy}:${state.sortDir}',
                decoration: const InputDecoration(labelText: 'Sort By'),
                items: const [
                  DropdownMenuItem(
                      value: 'id:desc', child: Text('Newest First')),
                  DropdownMenuItem(
                      value: 'vehicleNumber:asc',
                      child: Text('Vehicle No (A-Z)')),
                  DropdownMenuItem(
                      value: 'brand:asc', child: Text('Brand (A-Z)')),
                  DropdownMenuItem(
                      value: 'year:desc', child: Text('Year (Newest)')),
                  DropdownMenuItem(
                      value: 'registrationDate:desc',
                      child: Text('Reg. Date (Newest)')),
                ],
                onChanged: (val) {
                  if (val == null) return;
                  final parts = val.split(':');
                  cubit.loadVehicles(
                    sortBy: parts[0],
                    sortDir: parts[1],
                    page: 0,
                  );
                },
              ),
            ),
            IconButton(
              tooltip: 'Reset filters & refresh',
              onPressed: () {
                _searchController.clear();
                cubit.loadVehicles(
                  query: '',
                  clearStatusFilter: true,
                  clearTypeFilter: true,
                  sortBy: 'id',
                  sortDir: 'desc',
                  page: 0,
                );
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vehicleList(bool isMobile) {
    return BlocBuilder<VehicleCubit, VehicleState>(
      builder: (context, state) {
        if (state.status == VehicleLoadStatus.loading &&
            state.vehicles.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.vehicles.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                children: [
                  const Icon(Icons.directions_car_outlined,
                      size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.noVehiclesFound,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isMobile)
              ...state.vehicles.map((v) => _mobileCard(v))
            else
              _desktopTable(state.vehicles),
            const SizedBox(height: 12),
            _paginationBar(state),
          ],
        );
      },
    );
  }

  Widget _desktopTable(List<Vehicle> vehicles) {
    final dateFmt = DateFormat('yyyy-MM-dd');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: false,
          columns: const [
            DataColumn(label: Text('Vehicle No')),
            DataColumn(label: Text('Vehicle')),
            DataColumn(label: Text('Type')),
            DataColumn(label: Text('Driver')),
            DataColumn(label: Text('Compliance')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Reg. Date')),
            DataColumn(label: Text('Actions')),
          ],
          rows: vehicles.map((v) {
            return DataRow(
              onSelectChanged: (_) => _openDetails(v),
              cells: [
                DataCell(Text(
                  v.vehicleNumber,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                )),
                DataCell(Text('${v.brand} ${v.model} (${v.year})')),
                DataCell(Text(v.type)),
                DataCell(
                  Text(
                    v.driverName ?? 'Unassigned',
                    style: TextStyle(
                      color: v.driverName == null ? Colors.grey : null,
                    ),
                  ),
                ),
                DataCell(_complianceCell(v)),
                DataCell(StatusBadge.vehicleStatus(v.status)),
                DataCell(Text(dateFmt.format(v.registrationDate))),
                DataCell(Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Details, Docs & Maintenance',
                      icon: const Icon(Icons.folder_open_outlined,
                          color: AppColors.primary),
                      onPressed: () => _openDetails(v),
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _openForm(v),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.error),
                      onPressed: () => _delete(v),
                    ),
                  ],
                )),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _complianceCell(Vehicle v) {
    if (v.expiredDocumentsCount > 0) {
      return StatusBadge(
        label: '${v.expiredDocumentsCount} EXPIRED',
        color: AppColors.error,
      );
    }
    if (v.expiringSoonDocumentsCount > 0) {
      return StatusBadge(
        label: '${v.expiringSoonDocumentsCount} EXPIRING',
        color: AppColors.warning,
      );
    }
    return const Text('OK', style: TextStyle(color: AppColors.success));
  }

  Widget _mobileCard(Vehicle v) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openDetails(v),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    v.vehicleNumber,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  StatusBadge.vehicleStatus(v.status),
                ],
              ),
              const SizedBox(height: 6),
              Text('${v.brand} ${v.model} (${v.year}) • ${v.type}'),
              const SizedBox(height: 4),
              Text('Driver: ${v.driverName ?? 'Unassigned'}'),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _complianceCell(v),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.folder_open_outlined),
                        onPressed: () => _openDetails(v),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openForm(v),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.error),
                        onPressed: () => _delete(v),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paginationBar(VehicleState state) {
    final cubit = context.read<VehicleCubit>();
    final totalPages = state.totalPages == 0 ? 1 : state.totalPages;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              'Showing ${state.vehicles.length} of ${state.totalElements} vehicles',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Rows: '),
                DropdownButton<int>(
                  value: state.size,
                  underline: const SizedBox.shrink(),
                  items: _pageSizes
                      .map((s) => DropdownMenuItem(value: s, child: Text('$s')))
                      .toList(),
                  onChanged: (newSize) {
                    if (newSize != null) {
                      cubit.loadVehicles(size: newSize, page: 0);
                    }
                  },
                ),
                const SizedBox(width: 16),
                IconButton(
                  tooltip: 'Previous page',
                  onPressed: state.first
                      ? null
                      : () => cubit.loadVehicles(page: state.page - 1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('Page ${state.page + 1} of $totalPages'),
                IconButton(
                  tooltip: 'Next page',
                  onPressed: state.last
                      ? null
                      : () => cubit.loadVehicles(page: state.page + 1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
