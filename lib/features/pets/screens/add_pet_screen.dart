import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/formatters.dart';
import '../../../shared/widgets/form_error_banner.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/responsive.dart';
import '../model/pet.dart';
import '../model/pet_validators.dart';
import '../repository/pets_repository.dart';
import '../view_model/pet_form_view_model.dart';

/// Add a new pet, or edit [existing]. Pops with the saved [Pet].
class AddPetScreen extends StatelessWidget {
  const AddPetScreen({super.key, this.existing});

  final Pet? existing;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => PetFormViewModel(c.read<PetsRepository>(), existing: existing),
      child: _PetForm(existing: existing),
    );
  }
}

class _PetForm extends StatefulWidget {
  const _PetForm({this.existing});

  final Pet? existing;

  @override
  State<_PetForm> createState() => _PetFormState();
}

class _PetFormState extends State<_PetForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _species = TextEditingController(text: widget.existing?.species);
  late final _breed = TextEditingController(text: widget.existing?.breed);
  late final _weight = TextEditingController(text: widget.existing?.weightKg?.toString());
  late final _color = TextEditingController(text: widget.existing?.color);
  late final _microchip = TextEditingController(text: widget.existing?.microchipNumber);
  late final _allergies = TextEditingController(text: widget.existing?.allergies);
  late final _notes = TextEditingController(text: widget.existing?.notes);
  late String _gender = widget.existing?.gender ?? 'unknown';
  late String _size = widget.existing?.size ?? 'unknown';
  late DateTime? _birth = widget.existing?.dateOfBirth;

  @override
  void dispose() {
    for (final c in [_name, _species, _breed, _weight, _color, _microchip, _allergies, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(1990),
      lastDate: now,
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _save() async {
    final vm = context.read<PetFormViewModel>();
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final weightText = _weight.text.trim().replaceAll(',', '.');
    final saved = await vm.save(PetDraft(
      name: _name.text,
      species: _species.text,
      breed: _breed.text,
      gender: _gender,
      size: _size,
      dateOfBirth: _birth,
      weightKg: weightText.isEmpty ? null : double.parse(weightText),
      color: _color.text,
      microchipNumber: _microchip.text,
      allergies: _allergies.text,
      notes: _notes.text,
    ));
    if (saved != null && mounted) Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PetFormViewModel>();
    final error = vm.error;
    String? server(String field) => error?.fieldError(field);
    const knownFields = {
      'name', 'species', 'breed', 'gender', 'size', 'date_of_birth', 'weight_kg', 'color',
      'microchip_number', 'allergies', 'notes',
    };
    final showBanner = error != null && !error.fieldErrors.keys.any(knownFields.contains);

    return Scaffold(
      key: const Key('add_pet_screen'),
      appBar: AppBar(title: Text(vm.isEdit ? 'Edit pet' : 'Add pet')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ResponsiveCenter(
            maxWidth: 640,
            child: Form(
              key: _formKey,
              onChanged: vm.clearError,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (showBanner) ...[
                  FormErrorBanner(message: error.message),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  key: const Key('pet_name'),
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Name *'),
                  validator: PetValidators.name,
                  forceErrorText: server('name'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('pet_species'),
                  controller: _species,
                  decoration: const InputDecoration(labelText: 'Species *', hintText: 'dog, cat…'),
                  validator: PetValidators.species,
                  forceErrorText: server('species'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('pet_breed'),
                  controller: _breed,
                  decoration: const InputDecoration(labelText: 'Breed'),
                  validator: PetValidators.breed,
                  forceErrorText: server('breed'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: const Key('pet_gender'),
                  initialValue: _gender,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: [
                    for (final g in Pet.genders)
                      DropdownMenuItem(value: g, child: Text(capitalize(g))),
                  ],
                  onChanged: (v) => setState(() => _gender = v ?? 'unknown'),
                  validator: (v) => Pet.genders.contains(v) ? null : 'Choose a gender',
                  forceErrorText: server('gender'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: const Key('pet_size'),
                  initialValue: _size,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Size'),
                  items: [
                    for (final s in Pet.sizes)
                      DropdownMenuItem(value: s, child: Text(capitalize(s))),
                  ],
                  onChanged: (v) => setState(() => _size = v ?? 'unknown'),
                  validator: (v) => Pet.sizes.contains(v) ? null : 'Choose a size',
                  forceErrorText: server('size'),
                ),
                const SizedBox(height: 16),
                FormField<DateTime>(
                  key: ValueKey(_birth),
                  initialValue: _birth,
                  validator: (_) => PetValidators.birthDate(_birth),
                  forceErrorText: server('date_of_birth'),
                  builder: (field) => InkWell(
                    onTap: _pickBirthDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date of birth',
                        errorText: field.errorText,
                        suffixIcon: _birth == null
                            ? const Icon(Icons.calendar_today)
                            : IconButton(
                                tooltip: 'Clear date',
                                icon: const Icon(Icons.clear),
                                onPressed: () => setState(() => _birth = null),
                              ),
                      ),
                      child: Text(_birth == null ? 'Not set' : formatDate(_birth!)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('pet_weight'),
                  controller: _weight,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Weight (kg)'),
                  validator: PetValidators.weight,
                  forceErrorText: server('weight_kg'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('pet_color'),
                  controller: _color,
                  decoration: const InputDecoration(labelText: 'Color'),
                  validator: PetValidators.color,
                  forceErrorText: server('color'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('pet_microchip'),
                  controller: _microchip,
                  decoration: const InputDecoration(labelText: 'Microchip number'),
                  validator: PetValidators.microchip,
                  forceErrorText: server('microchip_number'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('pet_allergies'),
                  controller: _allergies,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Allergies'),
                  validator: PetValidators.longText,
                  forceErrorText: server('allergies'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('pet_notes'),
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  validator: PetValidators.longText,
                  forceErrorText: server('notes'),
                ),
                const SizedBox(height: 24),
                LoadingButton(
                  key: const Key('save_pet'),
                  label: vm.isEdit ? 'Save changes' : 'Add pet',
                  isLoading: vm.isSaving,
                  onPressed: _save,
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
