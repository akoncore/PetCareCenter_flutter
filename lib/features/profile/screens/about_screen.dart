import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_dependencies.dart';
import '../../../core/api/api_config.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/responsive.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fakes = context.read<AppDependencies>().usesFakes;
    return Scaffold(
      key: const Key('about_screen'),
      appBar: AppBar(title: const Text('About')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ResponsiveCenter(
          maxWidth: 640,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Icon(Icons.pets, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text('PetCare',
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
              'PetCare helps pet owners keep their pets\' profiles, find clinics and '
              'services, and book and manage veterinary appointments.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  const InfoRow(icon: Icons.tag, label: 'Version', value: '1.0.0'),
                  InfoRow(
                      icon: Icons.storage,
                      label: 'Data source',
                      value: fakes ? 'Fake repositories (USE_FAKES=true)' : ApiConfig.baseUrl),
                  const InfoRow(
                      icon: Icons.lock,
                      label: 'Security',
                      value: 'Token stored with flutter_secure_storage'),
                  const InfoRow(
                      icon: Icons.cloud_off,
                      label: 'Offline',
                      value: 'Clinic catalogue cached on device'),
                ]),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
