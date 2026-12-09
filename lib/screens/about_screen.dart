import 'package:material_ui/material_ui.dart';

import '../app_info.dart';

/// About screen: who made the app, built like the Name Card app
/// with Column, Row, Image and Text.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CircleAvatar(
                radius: 70,
                backgroundImage: const AssetImage(AppInfo.photoPath),
                // If the photo file is missing, show an icon instead.
                onBackgroundImageError: (error, stackTrace) {},
              ),
              const SizedBox(height: 16),
              Text(AppInfo.studentName, style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Student ID: ${AppInfo.studentId}',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              const Divider(),
              _InfoRow(icon: Icons.restaurant_menu, text: AppInfo.appName),
              const _InfoRow(icon: Icons.school, text: AppInfo.courseName),
              const _InfoRow(
                icon: Icons.cloud,
                text: 'Recipe data from TheMealDB (themealdb.com)',
              ),
              const Divider(),
            ],
          ),
        ),
      ),
    );
  }
}

/// An icon and a line of text in a Row.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
