import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/formatters.dart';
import '../../../shared/widgets/form_error_banner.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/responsive.dart';
import '../../bookings/model/booking.dart';
import '../model/transport_request.dart';
import '../repository/transport_repository.dart';
import '../view_model/request_transport_view_model.dart';

class RequestTransportScreen extends StatelessWidget {
  const RequestTransportScreen({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        RequestTransportViewModel(context.read<TransportRepository>()),
    child: _RequestForm(booking: booking),
  );
}

class _RequestForm extends StatefulWidget {
  const _RequestForm({required this.booking});

  final Booking booking;

  @override
  State<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<_RequestForm> {
  final _form = GlobalKey<FormState>();
  final _pickup = TextEditingController();

  Future<void> _submit(RequestTransportViewModel vm) async {
    if (!_form.currentState!.validate()) return;
    final submitted = await vm.submit(
      TransportDraft(
        appointmentId: widget.booking.id,
        pickupAddress: _pickup.text.trim(),
      ),
    );
    if (submitted && mounted) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _pickup.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RequestTransportViewModel>();
    final error = vm.error;
    final booking = widget.booking;

    return PopScope(
      canPop: !vm.isSubmitting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Request transport')),
        body: SafeArea(
          child: ResponsiveCenter(
            child: Form(
              key: _form,
              onChanged: vm.clearError,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('${booking.petName} • ${booking.clinicName}'),
                  Text(formatDateTime(booking.startsAt)),
                  InfoRow(
                    icon: Icons.local_hospital_outlined,
                    label: 'Clinic address',
                    value: booking.clinicAddress,
                  ),
                  const SizedBox(height: 16),
                  if (error != null) ...[
                    FormErrorBanner(
                      message: error.fieldError('appointment') ?? error.message,
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _pickup,
                    enabled: !vm.isSubmitting,
                    maxLength: 255,
                    keyboardType: TextInputType.streetAddress,
                    decoration: const InputDecoration(
                      labelText: 'Your address',
                    ),
                    validator: (value) =>
                        value!.trim().isEmpty ? 'Enter your address.' : null,
                    forceErrorText: error?.fieldError('pickup_address'),
                  ),
                  const Text('Pickup and return use this address.'),
                  const SizedBox(height: 16),
                  LoadingButton(
                    label: 'Send request',
                    isLoading: vm.isSubmitting,
                    onPressed: () => _submit(vm),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
