import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_status.dart';
import '../../../shared/formatters.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/state_views.dart';
import '../model/pet.dart';
import '../repository/pets_repository.dart';
import '../view_model/pet_details_view_model.dart';
import 'add_pet_screen.dart';
import 'pets_screen.dart';

class PetDetailsScreen extends StatelessWidget {
  const PetDetailsScreen({super.key, required this.petId, this.initial});

  final String petId;
  final Pet? initial;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => PetDetailsViewModel(c.read<PetsRepository>(), petId)..load(),
      child: _PetDetailsView(initialName: initial?.name),
    );
  }
}

class _PetDetailsView extends StatelessWidget {
  const _PetDetailsView({this.initialName});

  final String? initialName;

  Future<void> _edit(BuildContext context, Pet pet) async {
    final vm = context.read<PetDetailsViewModel>();
    final updated = await Navigator.of(context)
        .push<Pet>(MaterialPageRoute(builder: (_) => AddPetScreen(existing: pet)));
    if (updated != null) vm.replace(updated);
  }

  Future<void> _delete(BuildContext context, Pet pet) async {
    final vm = context.read<PetDetailsViewModel>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete ${pet.name}?',
      message: 'This permanently removes the pet profile. This cannot be undone.',
    );
    if (!confirmed || !context.mounted) return;
    final ok = await vm.delete();
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      Navigator.of(context).pop(true);
      messenger.showSnackBar(SnackBar(content: Text('${pet.name} was deleted')));
    } else {
      messenger.showSnackBar(
          SnackBar(content: Text(vm.deleteError?.message ?? 'Could not delete pet')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PetDetailsViewModel>();
    final pet = vm.pet;
    return Scaffold(
      key: const Key('pet_details_screen'),
      appBar: AppBar(
        title: Text(pet?.name ?? initialName ?? 'Pet'),
        actions: [
          if (pet != null) ...[
            IconButton(
              key: const Key('edit_pet'),
              tooltip: 'Edit',
              onPressed: vm.isDeleting ? null : () => _edit(context, pet),
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              key: const Key('delete_pet'),
              tooltip: 'Delete',
              onPressed: vm.isDeleting ? null : () => _delete(context, pet),
              icon: vm.isDeleting
                  ? const SizedBox(
                      width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: StatusSwitcher(
        status: vm.status == ViewStatus.empty ? ViewStatus.error : vm.status,
        error: vm.error,
        onRetry: vm.load,
        empty: const SizedBox(),
        builder: (context) => _PetInfo(pet: pet!),
      ),
    );
  }
}

class _PetInfo extends StatelessWidget {
  const _PetInfo({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final header = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          CircleAvatar(radius: 40, child: Icon(speciesIcon(pet.species), size: 40)),
          const SizedBox(height: 12),
          Text(pet.name,
              style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          Text([capitalize(pet.species), pet.breed].where((s) => s.isNotEmpty).join(' • '),
              textAlign: TextAlign.center),
        ]),
      ),
    );
    final details = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          InfoRow(icon: Icons.wc, label: 'Gender', value: capitalize(pet.gender)),
          InfoRow(icon: Icons.straighten, label: 'Size', value: capitalize(pet.size)),
          InfoRow(
              icon: Icons.cake,
              label: 'Date of birth',
              value: pet.dateOfBirth == null ? '' : formatDate(pet.dateOfBirth!)),
          InfoRow(
              icon: Icons.monitor_weight,
              label: 'Weight',
              value: pet.weightKg == null ? '' : '${pet.weightKg} kg'),
          InfoRow(icon: Icons.palette, label: 'Color', value: pet.color),
          InfoRow(icon: Icons.memory, label: 'Microchip', value: pet.microchipNumber ?? ''),
          InfoRow(icon: Icons.warning_amber, label: 'Allergies', value: pet.allergies),
          InfoRow(icon: Icons.notes, label: 'Notes', value: pet.notes),
        ]),
      ),
    );
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= kWideBreakpoint) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 2, child: header),
            const SizedBox(width: 16),
            Expanded(flex: 3, child: details),
          ]),
        );
      }
      return ListView(
          padding: const EdgeInsets.all(16),
          children: [header, const SizedBox(height: 12), details]);
    });
  }
}
