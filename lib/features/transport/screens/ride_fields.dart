import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repository/transport_repository.dart';

String driverDescription(Map<String, dynamic> driver) => [
  for (final key in [
    'first_name',
    'last_name',
    'vehicle_model',
    'vehicle_color',
    'phone',
    'license_plate',
  ])
    if (driver[key] != null) driver[key],
].join(' · ');

class RideFields extends StatefulWidget {
  const RideFields({super.key, required this.clinic});
  final int clinic;
  @override
  State<RideFields> createState() => RideFieldsState();
}

class RideFieldsState extends State<RideFields> {
  final form = GlobalKey<FormState>();
  final data = <String, dynamic>{};
  late Future<List<Map<String, dynamic>>> options;
  int? selected;
  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    selected = null;
    options = context.read<TransportRepository>().drivers(widget.clinic);
  }

  Map<String, dynamic>? validate() {
    if (!form.currentState!.validate() || selected == null) return null;
    form.currentState!.save();
    return {
      ...data,
      'driver_id': selected,
      'return_address': data['return_address'] == ''
          ? data['pickup_address']
          : data['return_address'],
    };
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Какого водителя вы хотите выбрать?'),
        FutureBuilder(
          future: options,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            final drivers = snapshot.data ?? [];
            if (drivers.isEmpty) {
              return Text(
                snapshot.hasError
                    ? 'Не удалось загрузить водителей'
                    : 'Нет доступных водителей',
              );
            }
            return DropdownButtonFormField<int>(
              key: ObjectKey(options),
              isExpanded: true,
              items: [
                for (final d in drivers)
                  DropdownMenuItem(
                    value: d['id'] as int,
                    child: Text(driverDescription(d)),
                  ),
              ],
              onChanged: (value) => selected = value,
              validator: (value) => value == null ? 'Выберите водителя' : null,
            );
          },
        ),
        TextButton(
          onPressed: () => setState(reload),
          child: const Text('Обновить'),
        ),
        for (final entry in const {
          'pickup_address': 'Your address',
          'return_address': 'Адрес возврата (по умолчанию адрес подачи)',
          'contact_phone': 'Телефон владельца',
          'handling_notes': 'Комментарий',
        }.entries)
          TextFormField(
            decoration: InputDecoration(labelText: entry.value),
            validator: (v) =>
                entry.key != 'handling_notes' &&
                    entry.key != 'return_address' &&
                    v!.trim().isEmpty
                ? (entry.key == 'pickup_address'
                      ? 'Enter your address.'
                      : 'Укажите телефон')
                : null,
            onSaved: (v) => data[entry.key] = v!.trim(),
          ),
      ],
    ),
  );
}
