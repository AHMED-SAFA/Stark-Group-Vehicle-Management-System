import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/driver.dart';
import '../blocs/driver_cubit.dart';

class DriverFormDialog extends StatefulWidget {
  final Driver? driver;

  const DriverFormDialog({super.key, this.driver});

  @override
  State<DriverFormDialog> createState() => _DriverFormDialogState();
}

class _DriverFormDialogState extends State<DriverFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _licenseCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  DateTime? _licenseExpiry;
  late String _status;

  @override
  void initState() {
    super.initState();
    final d = widget.driver;
    _nameCtrl = TextEditingController(text: d?.fullName);
    _licenseCtrl = TextEditingController(text: d?.licenseNumber);
    _phoneCtrl = TextEditingController(text: d?.phone);
    _emailCtrl = TextEditingController(text: d?.email);
    _addressCtrl = TextEditingController(text: d?.address);
    _licenseExpiry = d?.licenseExpiryDate;
    _status = d?.status ?? 'ACTIVE';
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _licenseCtrl,
      _phoneCtrl,
      _emailCtrl,
      _addressCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final driver = Driver(
      id: widget.driver?.id,
      fullName: _nameCtrl.text.trim(),
      licenseNumber: _licenseCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      licenseExpiryDate: _licenseExpiry,
      address:
          _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      status: _status,
    );
    final ok = await context.read<DriverCubit>().saveDriver(driver);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.driver != null;
    final dateFmt = DateFormat('yyyy-MM-dd');
    final dialogW = (MediaQuery.sizeOf(context).width - 48).clamp(260.0, 480.0);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(editing ? 'Edit Driver' : 'Add Driver'),
      content: SizedBox(
        width: dialogW,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Full name is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _licenseCtrl,
                  decoration:
                      const InputDecoration(labelText: 'License Number'),
                  validator: (v) => v == null || v.trim().length < 3
                      ? 'Valid license number is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Phone number is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Email (Optional)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Address (Optional)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: 'ACTIVE', child: Text('ACTIVE')),
                    DropdownMenuItem(
                        value: 'ON_LEAVE', child: Text('ON LEAVE')),
                    DropdownMenuItem(
                        value: 'INACTIVE', child: Text('INACTIVE')),
                  ],
                  onChanged: (v) => setState(() => _status = v!),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _licenseExpiry ??
                            DateTime.now().add(const Duration(days: 365)),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _licenseExpiry = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      _licenseExpiry != null
                          ? 'License Expiry: ${dateFmt.format(_licenseExpiry!)}'
                          : 'Select License Expiry (Optional)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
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
        BlocBuilder<DriverCubit, DriverState>(
          builder: (context, state) {
            final saving = state.status == DriverLoadStatus.saving;
            return FilledButton(
              onPressed: saving ? null : _save,
              child: Text(editing ? 'Update' : 'Save'),
            );
          },
        ),
      ],
    );
  }
}
