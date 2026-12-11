import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/offline_banner.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/state_views.dart';
import '../model/clinic.dart';
import '../view_model/clinics_view_model.dart';
import 'clinic_details_screen.dart';

class ClinicsScreen extends StatelessWidget {
  const ClinicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClinicsViewModel>();
    final clinics = vm.clinics;
    return Scaffold(
      key: const Key('clinics_screen'),
      appBar: AppBar(title: const Text('Clinics')),
      body: Column(children: [
        if (vm.fromCache) OfflineBanner(savedAt: vm.savedAt),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            key: const Key('clinic_search'),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search by name, city or address',
            ),
            onChanged: vm.setQuery,
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: vm.load,
            child: StatusSwitcher(
              status: vm.status,
              error: vm.error,
              onRetry: vm.load,
              empty: const EmptyView(
                  icon: Icons.local_hospital, title: 'No clinics available yet'),
              builder: (context) => clinics.isEmpty
                  ? EmptyView(
                      icon: Icons.search_off,
                      title: 'No clinics match "${vm.query}"',
                      message: 'Try another name or city.',
                    )
                  : AdaptiveListView(
                      itemCount: clinics.length,
                      itemBuilder: (context, i) => ClinicCard(clinic: clinics[i]),
                    ),
            ),
          ),
        ),
      ]),
    );
  }
}

class ClinicCard extends StatelessWidget {
  const ClinicCard({super.key, required this.clinic});

  final Clinic clinic;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('clinic_${clinic.id}'),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.local_hospital)),
        title: Text(clinic.name),
        subtitle: Text(clinic.fullAddress),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
            builder: (_) => ClinicDetailsScreen(clinicId: clinic.id, initialName: clinic.name))),
      ),
    );
  }
}
