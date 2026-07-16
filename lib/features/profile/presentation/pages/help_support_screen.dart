import 'package:flutter/material.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final l10n = AppLocalizations.of(context);
    final dummyFaqs = [
      {
        'q': l10n.faq1Q,
        'a': l10n.faq1A,
      },
      {
        'q': l10n.faq2Q,
        'a': l10n.faq2A,
      },
      {
        'q': l10n.faq3Q,
        'a': l10n.faq3A,
      },
      {
        'q': l10n.faq4Q,
        'a': l10n.faq4A,
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).helpSupport),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.faqTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 16),
              ...dummyFaqs.map((faq) => Card(
                    color: isDark ? AppColors.cardDark : AppColors.cardLight,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      title: Text(
                        faq['q']!,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textDark : AppColors.textPrimary,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            faq['a']!,
                            style: TextStyle(
                              color: isDark ? AppColors.textSecondary : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 32),
              Text(
                l10n.contactUs,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.email, color: AppColors.primary),
                title: const Text('support@varadhiapp.com'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.phone, color: AppColors.primary),
                title: const Text('+91 1800 123 4567'),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
