import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../domain/entities/vehicle.dart';
import '../blocs/driver_cubit.dart';
import '../blocs/vehicle_cubit.dart';

class VehicleFormDialog extends StatefulWidget {
  final Vehicle? vehicle;

  const VehicleFormDialog({super.key, this.vehicle});

  @override
  State<VehicleFormDialog> createState() => _VehicleFormDialogState();
}

class _VehicleFormDialogState extends State<VehicleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _number;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _color;
  late final TextEditingController _year;
  late final TextEditingController _owner;
  late DateTime _registrationDate;
  late String _type;
  late String _status;
  int? _driverId;

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _number = TextEditingController(text: vehicle?.vehicleNumber);
    _brand = TextEditingController(text: vehicle?.brand);
    _model = TextEditingController(text: vehicle?.model);
    _color = TextEditingController(text: vehicle?.color);
    _year = TextEditingController(text: vehicle?.year.toString());
    _owner = TextEditingController(text: vehicle?.ownerName);
    _registrationDate = vehicle?.registrationDate ?? DateTime.now();
    _type = vehicle?.type ?? 'CAR';
    _status = vehicle?.status ?? 'ACTIVE';
    _driverId = vehicle?.driverId;
  }

  @override
  void dispose() {
    for (final controller in [_number, _brand, _model, _color, _year, _owner]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _registrationDate,
      firstDate: DateTime(1886),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _registrationDate = date);
  }

  Future<void> _pickManufacturingYear() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(int.tryParse(_year.text) ?? DateTime.now().year),
      firstDate: DateTime(1886),
      lastDate: DateTime(2100),
      helpText: 'Select manufacturing year',
    );
    if (selected != null) {
      setState(() => _year.text = selected.year.toString());
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vehicle = Vehicle(
      id: widget.vehicle?.id,
      vehicleNumber: _number.text.trim(),
      brand: _brand.text.trim(),
      model: _model.text.trim(),
      type: _type,
      color: _color.text.trim(),
      year: int.parse(_year.text.trim()),
      ownerName: _owner.text.trim(),
      status: _status,
      registrationDate: _registrationDate,
      driverId: _driverId,
      createdAt: widget.vehicle?.createdAt,
      updatedAt: widget.vehicle?.updatedAt,
    );
    final success = await context.read<VehicleCubit>().saveVehicle(vehicle);
    if (success && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.vehicle != null;
    final allDrivers = context.watch<DriverCubit>().state.allDrivers;
    final screenW = MediaQuery.sizeOf(context).width;
    final dialogW = (screenW - 48).clamp(260.0, 560.0);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(editing ? AppStrings.editVehicle : AppStrings.registerVehicle),
      content: SizedBox(
        width: dialogW,
        child: Form(
          key: _formKey,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fieldW = constraints.maxWidth >= 500
                  ? (constraints.maxWidth - 14) / 2
                  : constraints.maxWidth;
              return SingleChildScrollView(
                child: Wrap(
                  runSpacing: 14,
                  spacing: 14,
                  children: [
                    _field(_number, AppStrings.fieldVehicleNumber,
                        Validators.validateVehicleNumber, fieldW),
                    _field(_brand, AppStrings.fieldBrand,
                        Validators.validateBrand, fieldW),
                    _field(_model, AppStrings.fieldModel,
                        Validators.validateModel, fieldW),
                    _field(_color, AppStrings.fieldColor,
                        Validators.validateColor, fieldW),
                    SizedBox(
                      width: fieldW,
                      child: TextFormField(
                        controller: _year,
                        readOnly: true,
                        validator: Validators.validateYear,
                        onTap: _pickManufacturingYear,
                        decoration: const InputDecoration(
                          labelText: AppStrings.fieldYear,
                          prefixIcon: Icon(Icons.event_outlined),
                          suffixIcon: Icon(Icons.calendar_month_outlined),
                        ),
                      ),
                    ),
                    _field(_owner, AppStrings.fieldOwnerName,
                        Validators.validateOwnerName, fieldW),
                    _dropdown(
                      'Type',
                      _type,
                      ['CAR', 'TRUCK', 'BIKE', 'SUV', 'VAN'],
                      (value) => setState(() => _type = value!),
                      fieldW,
                    ),
                    _dropdown(
                      'Status',
                      _status,
                      ['ACTIVE', 'INACTIVE', 'MAINTENANCE'],
                      (value) => setState(() => _status = value!),
                      fieldW,
                    ),
                    SizedBox(
                      width: fieldW,
                      child: DropdownButtonFormField<int?>(
                        isExpanded: true,
                        initialValue: allDrivers.any((d) => d.id == _driverId)
                            ? _driverId
                            : null,
                        decoration: const InputDecoration(
                          labelText: 'Assigned Driver (Optional)',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Unassigned',
                                overflow: TextOverflow.ellipsis),
                          ),
                          ...allDrivers.map(
                            (driver) => DropdownMenuItem<int?>(
                              value: driver.id,
                              child: Text(
                                '${driver.fullName} (${driver.licenseNumber})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) => setState(() => _driverId = value),
                      ),
                    ),
                    SizedBox(
                      width: fieldW,
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          'Reg: ${DateFormat('yyyy-MM-dd').format(_registrationDate)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        BlocBuilder<VehicleCubit, VehicleState>(
          builder: (context, state) {
            final saving = state.status == VehicleLoadStatus.saving;
            return FilledButton(
              onPressed: saving ? null : _save,
              child: saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(editing ? AppStrings.update : AppStrings.save),
            );
          },
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String?) validator,
    double width,
  ) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: controller,
        validator: validator,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
    double width,
  ) {
    return SizedBox(
      width: width,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
