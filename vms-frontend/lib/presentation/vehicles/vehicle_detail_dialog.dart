import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/file_downloader.dart';
import '../../domain/entities/maintenance_record.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_document.dart';
import '../blocs/driver_cubit.dart';
import '../blocs/vehicle_cubit.dart';
import '../blocs/vehicle_detail_cubit.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/status_badge.dart';

class VehicleDetailDialog extends StatefulWidget {
  final Vehicle vehicle;

  const VehicleDetailDialog({super.key, required this.vehicle});

  @override
  State<VehicleDetailDialog> createState() => _VehicleDetailDialogState();
}

class _VehicleDetailDialogState extends State<VehicleDetailDialog>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.vehicle.id != null) {
        context.read<VehicleDetailCubit>().loadDetails(widget.vehicle.id!);
      }
      context.read<DriverCubit>().loadAllDrivers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 650;
    return Dialog(
      insetPadding: EdgeInsets.all(isMobile ? 10 : 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 720),
        child: BlocConsumer<VehicleDetailCubit, VehicleDetailState>(
          listener: (context, state) {
            if (state.status == DetailStatus.failure &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
          builder: (context, state) {
            final vehicle = state.vehicle ?? widget.vehicle;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_car_filled,
                          color: AppColors.primary, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${vehicle.vehicleNumber} — ${vehicle.brand} ${vehicle.model}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${vehicle.year} • ${vehicle.type} • ${vehicle.color}',
                              style: Theme.of(context).textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      StatusBadge.vehicleStatus(vehicle.status),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                TabBar(
                  controller: _tabController,
                  isScrollable: isMobile,
                  tabAlignment: isMobile ? TabAlignment.start : TabAlignment.fill,
                  tabs: [
                    const Tab(icon: Icon(Icons.info_outline), text: 'Overview'),
                    Tab(
                      icon: const Icon(Icons.folder_outlined),
                      text: 'Documents (${state.documents.length})',
                    ),
                    Tab(
                      icon: const Icon(Icons.build_outlined),
                      text:
                          'Maintenance (${state.maintenanceHistory.length})',
                    ),
                  ],
                ),
                const Divider(height: 1),
                Expanded(
                  child: state.status == DetailStatus.loading &&
                          state.vehicle == null
                      ? const Center(child: CircularProgressIndicator())
                      : TabBarView(
                          controller: _tabController,
                          children: [
                            _OverviewTab(vehicle: vehicle),
                            _DocumentsTab(
                              vehicle: vehicle,
                              documents: state.documents,
                            ),
                            _MaintenanceTab(
                              vehicle: vehicle,
                              records: state.maintenanceHistory,
                              totalCost: state.totalMaintenanceCost,
                            ),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final Vehicle vehicle;

  const _OverviewTab({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final drivers = context.watch<DriverCubit>().state.allDrivers;
    final dateFmt = DateFormat('yyyy-MM-dd');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              _infoTile('Vehicle Number', vehicle.vehicleNumber),
              _infoTile('Brand & Model', '${vehicle.brand} ${vehicle.model}'),
              _infoTile('Type', vehicle.type),
              _infoTile('Year', '${vehicle.year}'),
              _infoTile('Color', vehicle.color),
              _infoTile('Owner', vehicle.ownerName),
              _infoTile(
                  'Registration Date', dateFmt.format(vehicle.registrationDate)),
              _infoTile('Assigned Driver', vehicle.driverName ?? 'Unassigned'),
            ],
          ),
          const Divider(height: 32),
          Text(
            'Quick Status Management',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: ['ACTIVE', 'INACTIVE', 'MAINTENANCE'].map((s) {
              final selected = vehicle.status == s;
              return ChoiceChip(
                label: Text(s),
                selected: selected,
                onSelected: selected || vehicle.id == null
                    ? null
                    : (_) async {
                        final ok = await context
                            .read<VehicleCubit>()
                            .updateStatus(vehicle.id!, s);
                        if (ok && context.mounted) {
                          await context
                              .read<VehicleDetailCubit>()
                              .loadDetails(vehicle.id!);
                        }
                      },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text(
            'Driver Assignment',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: DropdownButtonFormField<int?>(
              isExpanded: true,
              initialValue: drivers.any((d) => d.id == vehicle.driverId)
                  ? vehicle.driverId
                  : null,
              decoration: const InputDecoration(
                labelText: 'Assigned Driver',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Unassigned', overflow: TextOverflow.ellipsis),
                ),
                ...drivers.map(
                  (d) => DropdownMenuItem<int?>(
                    value: d.id,
                    child: Text(
                      '${d.fullName} (${d.licenseNumber})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: vehicle.id == null
                  ? null
                  : (newDriverId) async {
                      final ok = await context
                          .read<VehicleCubit>()
                          .assignDriver(vehicle.id!, newDriverId);
                      if (ok && context.mounted) {
                        await context
                            .read<VehicleDetailCubit>()
                            .loadDetails(vehicle.id!);
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _DocumentsTab extends StatelessWidget {
  final Vehicle vehicle;
  final List<VehicleDocument> documents;

  const _DocumentsTab({required this.vehicle, required this.documents});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('yyyy-MM-dd');

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                'Vehicle Compliance Documents',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              FilledButton.icon(
                onPressed: vehicle.id == null
                    ? null
                    : () => _openUploadDialog(context, vehicle.id!),
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Document'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: documents.isEmpty
                ? const Center(
                    child: Text(
                      'No documents uploaded yet. Upload Registration, Tax Token, Insurance, or Fitness Certificate.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.separated(
                    itemCount: documents.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final doc = documents[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        leading: const Icon(Icons.insert_drive_file_outlined),
                        title: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '${doc.documentType.replaceAll('_', ' ')}'
                              '${doc.title != null && doc.title!.isNotEmpty ? ' — ${doc.title}' : ''}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            StatusBadge.documentExpiry(
                              doc.expiryStatus,
                              doc.daysUntilExpiry,
                            ),
                          ],
                        ),
                        subtitle: Text(
                          'File: ${doc.fileName}'
                          '${doc.documentNumber != null ? ' • No: ${doc.documentNumber}' : ''}'
                          '${doc.expiryDate != null ? ' • Expires: ${dateFmt.format(doc.expiryDate!)}' : ''}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Download',
                              icon: const Icon(Icons.download_outlined),
                              onPressed: () async {
                                final bytes = await context
                                    .read<VehicleDetailCubit>()
                                    .downloadDocumentBytes(doc.id);
                                if (bytes != null) {
                                  await saveBytesAsFile(bytes, doc.fileName);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Downloaded ${doc.fileName}')),
                                    );
                                  }
                                }
                              },
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.error),
                              onPressed: () async {
                                final confirmed = await showConfirmDeleteDialog(
                                  context,
                                  title: 'Delete Document',
                                  message:
                                      'Are you sure you want to delete "${doc.fileName}"?',
                                );
                                if (!confirmed || !context.mounted) return;
                                final ok = await context
                                    .read<VehicleDetailCubit>()
                                    .deleteDocument(vehicle.id!, doc.id);
                                if (ok && context.mounted) {
                                  await context
                                      .read<VehicleCubit>()
                                      .loadVehicles();
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openUploadDialog(BuildContext context, int vehicleId) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _UploadDocumentDialog(vehicleId: vehicleId),
    );
    if (context.mounted) {
      await context.read<VehicleCubit>().loadVehicles();
    }
  }
}

class _UploadDocumentDialog extends StatefulWidget {
  final int vehicleId;

  const _UploadDocumentDialog({required this.vehicleId});

  @override
  State<_UploadDocumentDialog> createState() => _UploadDocumentDialogState();
}

class _UploadDocumentDialogState extends State<_UploadDocumentDialog> {
  final _numberCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _docType = 'REGISTRATION';
  DateTime? _issueDate;
  DateTime? _expiryDate = DateTime.now().add(const Duration(days: 365));
  String? _fileName;
  Uint8List? _fileBytes;

  @override
  void dispose() {
    _numberCtrl.dispose();
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'webp', 'doc', 'docx'],
    );
    if (files.isNotEmpty) {
      final file = files.first;
      final bytes = await file.readAsBytes();
      if (mounted) {
        setState(() {
          _fileName = file.name;
          _fileBytes = bytes;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('yyyy-MM-dd');
    final dialogW = (MediaQuery.sizeOf(context).width - 48).clamp(260.0, 460.0);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('Upload Vehicle Document'),
      content: SizedBox(
        width: dialogW,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _docType,
                decoration: const InputDecoration(labelText: 'Document Type'),
                items: const [
                  DropdownMenuItem(
                      value: 'REGISTRATION', child: Text('Registration')),
                  DropdownMenuItem(
                      value: 'TAX_TOKEN', child: Text('Tax Token')),
                  DropdownMenuItem(
                      value: 'INSURANCE', child: Text('Insurance')),
                  DropdownMenuItem(
                      value: 'FITNESS_CERTIFICATE',
                      child: Text('Fitness Certificate')),
                  DropdownMenuItem(
                      value: 'ROUTE_PERMIT', child: Text('Route Permit')),
                  DropdownMenuItem(
                      value: 'POLLUTION_CERTIFICATE',
                      child: Text('Pollution Certificate')),
                  DropdownMenuItem(value: 'OTHER', child: Text('Other')),
                ],
                onChanged: (v) => setState(() => _docType = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _numberCtrl,
                decoration: const InputDecoration(
                    labelText: 'Document Number (Optional)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration:
                    const InputDecoration(labelText: 'Title / Label (Optional)'),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final btnW = constraints.maxWidth >= 340
                      ? (constraints.maxWidth - 10) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: btnW,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _issueDate ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() => _issueDate = picked);
                            }
                          },
                          icon: const Icon(Icons.date_range),
                          label: Text(
                            _issueDate != null
                                ? 'Issue: ${dateFmt.format(_issueDate!)}'
                                : 'Issue Date',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: btnW,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _expiryDate ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() => _expiryDate = picked);
                            }
                          },
                          icon: const Icon(Icons.event_busy),
                          label: Text(
                            _expiryDate != null
                                ? 'Exp: ${dateFmt.format(_expiryDate!)}'
                                : 'Expiry Date',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration:
                    const InputDecoration(labelText: 'Notes (Optional)'),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: Text(
                  _fileName ?? 'Select File (PDF, PNG, JPG, DOC)',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _fileBytes == null || _fileName == null
              ? null
              : () async {
                  final ok = await context
                      .read<VehicleDetailCubit>()
                      .uploadDocument(
                        vehicleId: widget.vehicleId,
                        documentType: _docType,
                        documentNumber: _numberCtrl.text,
                        title: _titleCtrl.text,
                        issueDate: _issueDate,
                        expiryDate: _expiryDate,
                        notes: _notesCtrl.text,
                        fileName: _fileName!,
                        fileBytes: _fileBytes!,
                      );
                  if (ok && context.mounted) Navigator.pop(context);
                },
          child: const Text('Upload'),
        ),
      ],
    );
  }
}

class _MaintenanceTab extends StatelessWidget {
  final Vehicle vehicle;
  final List<MaintenanceRecord> records;
  final double totalCost;

  const _MaintenanceTab({
    required this.vehicle,
    required this.records,
    required this.totalCost,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFmt = DateFormat('yyyy-MM-dd');

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    'Maintenance History',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Total Spend: ${currency.format(totalCost)} (${records.length} records)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: vehicle.id == null
                    ? null
                    : () => _openMaintenanceForm(context, vehicle.id!),
                icon: const Icon(Icons.add),
                label: const Text('Add Service'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: records.isEmpty
                ? const Center(
                    child: Text('No maintenance records for this vehicle yet.'),
                  )
                : ListView.separated(
                    itemCount: records.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final rec = records[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        leading: const Icon(Icons.build_circle_outlined,
                            color: AppColors.statusMaintenance),
                        title: Text(
                          '${rec.maintenanceType.replaceAll('_', ' ')} • ${currency.format(rec.cost)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${dateFmt.format(rec.maintenanceDate)} • ${rec.workshopVendor}'
                          '${rec.odometerReading != null ? ' • ${rec.odometerReading} km' : ''}'
                          '${rec.notes != null && rec.notes!.isNotEmpty ? '\n${rec.notes}' : ''}',
                        ),
                        isThreeLine: rec.notes != null && rec.notes!.isNotEmpty,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _openMaintenanceForm(
                                  context, vehicle.id!,
                                  existing: rec),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.error),
                              onPressed: rec.id == null
                                  ? null
                                  : () async {
                                      final confirmed =
                                          await showConfirmDeleteDialog(
                                        context,
                                        title: 'Delete Maintenance Record',
                                        message:
                                            'Are you sure you want to delete this ${rec.maintenanceType.replaceAll('_', ' ')} record?',
                                      );
                                      if (!confirmed || !context.mounted) return;
                                      final ok = await context
                                          .read<VehicleDetailCubit>()
                                          .deleteMaintenance(
                                              vehicle.id!, rec.id!);
                                      if (ok && context.mounted) {
                                        await context
                                            .read<VehicleCubit>()
                                            .loadVehicles();
                                      }
                                    },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openMaintenanceForm(
    BuildContext context,
    int vehicleId, {
    MaintenanceRecord? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _MaintenanceFormDialog(vehicleId: vehicleId, existing: existing),
    );
    if (context.mounted) {
      await context.read<VehicleCubit>().loadVehicles();
    }
  }
}

class _MaintenanceFormDialog extends StatefulWidget {
  final int vehicleId;
  final MaintenanceRecord? existing;

  const _MaintenanceFormDialog({required this.vehicleId, this.existing});

  @override
  State<_MaintenanceFormDialog> createState() => _MaintenanceFormDialogState();
}

class _MaintenanceFormDialogState extends State<_MaintenanceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _costCtrl;
  late final TextEditingController _vendorCtrl;
  late final TextEditingController _odoCtrl;
  late final TextEditingController _notesCtrl;
  late DateTime _date;
  late String _type;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _costCtrl = TextEditingController(text: e?.cost.toStringAsFixed(2));
    _vendorCtrl = TextEditingController(text: e?.workshopVendor);
    _odoCtrl = TextEditingController(text: e?.odometerReading?.toString());
    _notesCtrl = TextEditingController(text: e?.notes);
    _date = e?.maintenanceDate ?? DateTime.now();
    _type = e?.maintenanceType ?? 'ROUTINE_SERVICE';
  }

  @override
  void dispose() {
    _costCtrl.dispose();
    _vendorCtrl.dispose();
    _odoCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('yyyy-MM-dd');
    final dialogW = (MediaQuery.sizeOf(context).width - 48).clamp(260.0, 440.0);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(widget.existing == null
          ? 'Add Maintenance Record'
          : 'Edit Maintenance Record'),
      content: SizedBox(
        width: dialogW,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _type,
                  decoration:
                      const InputDecoration(labelText: 'Maintenance Type'),
                  items: const [
                    'ROUTINE_SERVICE',
                    'OIL_CHANGE',
                    'TIRE_REPLACEMENT',
                    'BRAKE_SERVICE',
                    'ENGINE_REPAIR',
                    'ELECTRICAL',
                    'BODY_WORK',
                    'INSPECTION',
                    'OTHER',
                  ]
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.replaceAll('_', ' ')),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    'Service Date: ${dateFmt.format(_date)}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _costCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Cost (\$)'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Cost is required';
                    final parsed = double.tryParse(v.trim());
                    if (parsed == null || parsed < 0) {
                      return 'Enter a valid non-negative amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _vendorCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Workshop / Vendor'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Workshop/vendor is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _odoCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Odometer Reading (km, optional)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Notes (Optional)'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final record = MaintenanceRecord(
              id: widget.existing?.id,
              vehicleId: widget.vehicleId,
              maintenanceDate: _date,
              maintenanceType: _type,
              cost: double.parse(_costCtrl.text.trim()),
              workshopVendor: _vendorCtrl.text.trim(),
              odometerReading: int.tryParse(_odoCtrl.text.trim()),
              notes: _notesCtrl.text.trim().isEmpty
                  ? null
                  : _notesCtrl.text.trim(),
            );
            final ok = await context
                .read<VehicleDetailCubit>()
                .saveMaintenance(widget.vehicleId, record);
            if (ok && context.mounted) Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
