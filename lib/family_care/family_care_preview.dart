import 'package:flutter/material.dart';

class FamilyCareComingSoonTile extends StatelessWidget {
  const FamilyCareComingSoonTile({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.family_restroom),
      title: const Text('Family Care'),
      subtitle: const Text('Coming soon · Explore six ways we plan to support families'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const FamilyCarePreview(),
      )),
    ),
  );
}

/// Public information only. No network, clinical content, bookings or user data.
class FamilyCarePreview extends StatelessWidget {
  const FamilyCarePreview({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Family Care')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Who needs care?', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text('Coming soon in Family Care. These services and referrals are not available yet.'),
          const SizedBox(height: 16),
          for (final path in _paths)
            Card(
              child: ListTile(
                key: ValueKey('family-care-${path.id}'),
                title: Text(path.title),
                subtitle: Text(path.summary),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(path.title)),
                    body: SafeArea(child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(path.summary, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        Text(path.purpose),
                        const SizedBox(height: 24),
                        const Text('Coming soon. Referrals and bookings are not available yet.'),
                      ],
                    )),
                  ),
                )),
              ),
            ),
        ],
      ),
    ),
  );
}

class _CarePath {
  const _CarePath(this.id, this.title, this.summary, this.purpose);
  final String id;
  final String title;
  final String summary;
  final String purpose;
}

const _paths = [
  _CarePath('pregnancy', 'Pregnancy and birth', 'Antenatal visit planning, birth preparation and finding maternity support.', 'Information for expecting mothers and the people supporting them.'),
  _CarePath('postnatal', 'After birth', 'Postnatal follow-up and support for the mother\'s recovery.', 'Support for mothers as they recover and settle into life after birth.'),
  _CarePath('newborn', 'Newborn care', 'Newborn and neonatal follow-up, plus support for families after discharge.', 'Resources for the people caring for a newborn.'),
  _CarePath('parents', 'New parents and partners', 'Practical guidance for first-time fathers, partners and other family members.', 'Help preparing for appointments and supporting a new parent.'),
  _CarePath('recovery', 'Recovery at home', 'Help after surgery or hospital discharge, with clinical and nonclinical services kept separate.', 'Find the appropriate type of home support when services are available.'),
  _CarePath('older-adults', 'Care for older adults', 'Support for ageing parents, including everyday help and qualified clinical care when needed.', 'Plan care with the person receiving it and respect their choices.'),
];
