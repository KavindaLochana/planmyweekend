import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';
import 'package:planmyweekend/core/utils/duration_formatter.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';

class ActivityCard extends StatelessWidget {
  final ActivityEntity activity;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onFavouriteTap;
  final VoidCallback onAddToPlan;

  const ActivityCard({
    super.key,
    required this.activity,
    required this.isFavourite,
    required this.onTap,
    required this.onFavouriteTap,
    required this.onAddToPlan,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ActivityImage(url: activity.imageUrl, height: 140),
                Positioned(
                  left: 10,
                  top: 10,
                  child: CategoryPill(activity.category),
                ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: isFavourite
                          ? 'Remove favourite'
                          : 'Add favourite',
                      icon: Icon(
                        isFavourite ? Icons.favorite : Icons.favorite_border,
                        color: AppColors.error,
                      ),
                      onPressed: onFavouriteTap,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    '${DurationFormatter.format(activity.durationMinutes)} · ',
                              ),
                              TextSpan(
                                text: CurrencyFormatter.format(
                                  activity.estimatedCostLkr,
                                ),
                                style: const TextStyle(
                                  color: AppColors.accentDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (!activity.isSynced)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(
                              'Pending sync',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 40),
                    ),
                    onPressed: onAddToPlan,
                    child: const Text(
                      '+ Add to Plan',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryPill extends StatelessWidget {
  final String label;
  const CategoryPill(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFCCFBF1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, color: AppColors.primaryDark),
      ),
    );
  }
}

/// Network image with a teal gradient fallback (loading / offline / error).
class ActivityImage extends StatelessWidget {
  final String url;
  final double height;
  const ActivityImage({super.key, required this.url, required this.height});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF99F6E4), AppColors.primary],
        ),
      ),
      child: const Icon(Icons.landscape, color: Colors.white70, size: 40),
    );
    if (url.isEmpty) return fallback;
    return CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}
