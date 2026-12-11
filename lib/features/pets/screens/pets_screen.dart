import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/formatters.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/state_views.dart';
import '../model/pet.dart';
import '../view_model/pets_view_model.dart';
import 'add_pet_screen.dart';
import 'pet_details_screen.dart';

IconData speciesIcon(String species) {
  final s = species.toLowerCase();
  if (s.contains('dog')) return Icons.pets;
  if (s.contains('cat')) return Icons.emoji_nature;
  if (s.contains('bird')) return Icons.flutter_dash;
  return Icons.cruelty_free;
}

class PetsScreen extends StatelessWidget {
  const PetsScreen({super.key});

  Future<void> _openAdd(BuildContext context) async {
    final vm = context.read<PetsViewModel>();
    final created = await Navigator.of(context)
        .push<Pet>(MaterialPageRoute(builder: (_) => const AddPetScreen()));
    if (created != null) {
      vm.load(silent: true);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${created.name} was added')));
      }
    }
  }

  Future<void> _openDetails(BuildContext context, Pet pet) async {
    final vm = context.read<PetsViewModel>();
    await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => PetDetailsScreen(petId: pet.id, initial: pet)));
    vm.load(silent: true); // reflect edits or deletion
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PetsViewModel>();
    return Scaffold(
      key: const Key('pets_screen'),
      appBar: AppBar(title: const Text('My pets')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_pet_fab'),
        heroTag: 'add_pet',
        onPressed: () => _openAdd(context),
        icon: const Icon(Icons.add),
        label: const Text('Add pet'),
      ),
      body: RefreshIndicator(
        onRefresh: () => vm.load(silent: true),
        child: StatusSwitcher(
          status: vm.status,
          error: vm.error,
          onRetry: vm.load,
          empty: EmptyView(
            icon: Icons.pets,
            title: 'No pets yet',
            message: 'Add your first pet to book appointments.',
            action: FilledButton(onPressed: () => _openAdd(context), child: const Text('Add pet')),
          ),
          builder: (context) => NotificationListener<ScrollNotification>(
            onNotification: (n) => onScrollNearEnd(n, vm.loadMore),
            child: AdaptiveListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              itemCount: vm.items.length,
              itemBuilder: (context, i) {
                final pet = vm.items[i];
                return Card(
                  key: Key('pet_${pet.id}'),
                  child: ListTile(
                    leading: CircleAvatar(child: Icon(speciesIcon(pet.species))),
                    title: Text(pet.name),
                    subtitle: Text([capitalize(pet.species), pet.breed]
                        .where((s) => s.isNotEmpty)
                        .join(' • ')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openDetails(context, pet),
                  ),
                );
              },
              footer: LoadMoreFooter(
                isLoading: vm.isLoadingMore,
                hasMore: vm.hasMore,
                hasError: vm.loadMoreError != null,
                onLoadMore: vm.loadMore,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
