import 'package:material_ui/material_ui.dart';

import '../constants/liceo_info.dart';
import '../constants/theme.dart';
import '../widgets/liceo_logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.brandDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LiceoLogo(size: LiceoLogoSize.large),
              const SizedBox(height: 16),
              Text(
                universityName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.surface,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                tagline,
                style: const TextStyle(color: AppColors.inverseMuted),
              ),
              const SizedBox(height: 5),
              Text(
                '$motto — $mottoTranslation',
                style: const TextStyle(
                  color: AppColors.goldSoft,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Our direction',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...universityStatements.map(
                  (statement) => ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      statement.title,
                      style: const TextStyle(
                        color: AppColors.brandDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          statement.value.isEmpty
                              ? 'Official ${statement.title.toLowerCase()} text will appear here after it is added to the university information constants.'
                              : statement.value,
                          style: const TextStyle(
                            color: AppColors.muted,
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Core values',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: coreValues
                      .map(
                        (value) => Chip(
                          label: Text(value),
                          backgroundColor: AppColors.goldSoft,
                          side: const BorderSide(color: AppColors.gold),
                          labelStyle: const TextStyle(
                            color: AppColors.brandDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Contact & address',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  universityName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  address,
                  style: const TextStyle(color: AppColors.muted, height: 1.5),
                ),
                if (officialPhone.isNotEmpty)
                  _contactLine('Phone', officialPhone),
                if (officialEmail.isNotEmpty)
                  _contactLine('Email', officialEmail),
                if (officialWebsite.isNotEmpty)
                  _contactLine('Website', officialWebsite),
                if (officialPhone.isEmpty &&
                    officialEmail.isEmpty &&
                    officialWebsite.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Official phone, email, and website details can be added when provided.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _contactLine(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text('$label: $value'),
      );
}
