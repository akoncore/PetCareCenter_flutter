import '../../transport/screens/ride_fields.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_status.dart';
import '../../../shared/formatters.dart';
import '../../../shared/widgets/form_error_banner.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/state_views.dart';
import '../../clinics/repository/clinics_repository.dart';
import '../../pets/model/pet.dart';
import '../../pets/repository/pets_repository.dart';
import '../../pets/screens/add_pet_screen.dart';
import '../repository/bookings_repository.dart';
import '../view_model/create_booking_view_model.dart';

/// Pops with the created Booking.
class CreateBookingScreen extends StatelessWidget {
  const CreateBookingScreen({
    super.key,
    required this.clinicId,
    this.serviceId,
    this.clock,
  });

  final int clinicId;
  final int? serviceId;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => CreateBookingViewModel(
        clinics: c.read<ClinicsRepository>(),
        pets: c.read<PetsRepository>(),
        bookings: c.read<BookingsRepository>(),
        clinicId: clinicId,
        serviceId: serviceId,
        clock: clock,
      )..load(),
      child: const _CreateBookingView(),
    );
  }
}

class _CreateBookingView extends StatefulWidget {
  const _CreateBookingView();
  @override
  State<_CreateBookingView> createState() => _CreateBookingViewState();
}

class _CreateBookingViewState extends State<_CreateBookingView> {
  bool withRide = false;
  final ride = GlobalKey<RideFieldsState>();

  Future<void> _pickDate(BuildContext context) async {
    final vm = context.read<CreateBookingViewModel>();
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.date,
      firstDate: vm.firstDate,
      lastDate: vm.firstDate.add(const Duration(days: 90)),
    );
    if (picked != null) vm.selectDate(picked);
  }

  Future<void> _addPet(BuildContext context) async {
    final vm = context.read<CreateBookingViewModel>();
    final pet = await Navigator.of(context)
        .push<Pet>(MaterialPageRoute(builder: (_) => const AddPetScreen()));
    if (pet != null) {
      vm.selectPet(pet.id);
      await vm.load();
    }
  }

  Future<void> _submit(BuildContext context) async {
    final vm = context.read<CreateBookingViewModel>();
    final data = ride.currentState?.validate();
    if (withRide && data == null) return;
    final booking = await vm.submit(transport: data);
    if (booking != null && context.mounted) Navigator.of(context).pop(booking);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CreateBookingViewModel>();
    return Scaffold(
      key: const Key('create_booking_screen'),
      appBar: AppBar(
        title: Text('Book at ${vm.details?.clinic.name ?? 'clinic'}'),
      ),
      body: StatusSwitcher(
        status: vm.status,
        error: vm.error,
        onRetry: vm.load,
        empty: const SizedBox(),
        builder: (context) {
          final services = vm.details!.services;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ResponsiveCenter(
              maxWidth: 640,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (vm.submitError != null) ...[
                    FormErrorBanner(message: vm.submitError!.message),
                    const SizedBox(height: 16),
                  ],
                  if (vm.pets.isEmpty)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.pets),
                        title: const Text('You have no pets yet'),
                        subtitle: const Text(
                          'Add a pet to book an appointment.',
                        ),
                        trailing: FilledButton(
                          onPressed: () => _addPet(context),
                          child: const Text('Add'),
                        ),
                      ),
                    )
                  else
                    DropdownButtonFormField<String>(
                      key: const Key('booking_pet'),
                      initialValue: vm.selectedPetId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Pet',
                        errorText: vm.selectedPetId == null
                            ? 'Choose a pet'
                            : null,
                      ),
                      items: [
                        for (final p in vm.pets)
                          DropdownMenuItem(
                            value: p.id,
                            child: Text('${p.name} (${p.species})'),
                          ),
                      ],
                      onChanged: vm.isSubmitting ? null : vm.selectPet,
                    ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    key: const Key('booking_service'),
                    initialValue: vm.selectedServiceId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Service',
                      errorText: vm.selectedServiceId == null
                          ? 'Choose a service'
                          : null,
                    ),
                    items: [
                      for (final s in services)
                        DropdownMenuItem(
                          value: s.id,
                          child: Text(
                            '${s.name} • ${s.durationMinutes} min • ${formatPrice(s.price)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: vm.isSubmitting ? null : vm.selectService,
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    key: const Key('booking_date'),
                    onTap: vm.isSubmitting ? null : () => _pickDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(formatDate(vm.date)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Time (clinic local time)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  _Slots(vm: vm),
                  if (vm.slotsStatus == ViewStatus.success &&
                      vm.selectedSlot == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Choose a time slot',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  SwitchListTile(
                    title: const Text('Добавить перевозку'),
                    value: withRide,
                    onChanged: (v) => setState(() => withRide = v),
                  ),
                  if (withRide) RideFields(key: ride, clinic: vm.clinicId),
                  LoadingButton(
                    key: const Key('submit_booking'),
                    label: 'Confirm booking',
                    isLoading: vm.isSubmitting,
                    onPressed: vm.canSubmit ? () => _submit(context) : null,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Slots extends StatelessWidget {
  const _Slots({required this.vm});

  final CreateBookingViewModel vm;

  @override
  Widget build(BuildContext context) {
    switch (vm.slotsStatus) {
      case ViewStatus.initial:
      case ViewStatus.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      case ViewStatus.error:
        return Column(
          children: [
            Text(vm.slotsError?.message ?? 'Could not load slots'),
            TextButton.icon(
              onPressed: vm.loadSlots,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        );
      case ViewStatus.empty:
        return const EmptyView(
          icon: Icons.event_busy,
          title: 'No free slots on this day',
          message: 'Pick another date.',
        );
      case ViewStatus.success:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final slot in vm.slots)
              ChoiceChip(
                key: Key('slot_${slot.label}'),
                label: Text(slot.label),
                selected: vm.selectedSlot?.startsAt == slot.startsAt,
                onSelected: slot.available && !vm.isSubmitting
                    ? (_) => vm.selectSlot(slot)
                    : null,
              ),
          ],
        );
    }
  }
}
