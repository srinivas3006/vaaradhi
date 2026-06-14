import 'package:flutter/material.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dummyFaqs = [
      {
        'q': 'How can I change my news preferences?',
        'a': 'Go to Profile -> Edit Preferences, and select the categories you are interested in.',
      },
      {
        'q': 'Can I save articles for offline reading?',
        'a': 'Yes, tap the bookmark icon on any article to save it to your Saved list.',
      },
      {
        'q': 'How do I change the app language?',
        'a': 'Go to Profile -> Language Option, and select Telugu, English, or Hindi.',
      },
      {
        'q': 'How to report an issue with an article?',
        'a': 'You can use the Share button to send us a report, or email us at support@varadhiapp.com.',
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
                'Frequently Asked Questions',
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
                'Contact Us',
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
