import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';

/// One row in a list of meals: a thumbnail on the left and the name.
/// Used by the Meal list, Search and Favorites screens.
class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;

  /// Optional widget on the right side, for example a delete button.
  final Widget? trailing;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    // Search results also know the category and area, so we show them.
    final details = [
      meal.category,
      meal.area,
    ].where((text) => text != null && text.isNotEmpty).join(' • ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            NetworkThumbnail(url: meal.thumbnailUrl, size: 90),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (details.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        details,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
            trailing ?? const Icon(Icons.chevron_right),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

/// A square picture loaded from the internet.
/// While it loads we show a small spinner, and if it fails we show an icon,
/// so a broken image never shows a red error screen.
class NetworkThumbnail extends StatelessWidget {
  final String url;
  final double size;

  const NetworkThumbnail({super.key, required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return const Center(child: Icon(Icons.restaurant, size: 32));
        },
      ),
    );
  }
}
