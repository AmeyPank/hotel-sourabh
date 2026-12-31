import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../data/hotel_repository.dart';
import '../models/models.dart';
import '../services/launcher_service.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final heroHeight = screenW >= 720 ? 300.0 : 230.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: PageContainer(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero card
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: heroHeight,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      HotelConstants.imgHero,
                      fit: BoxFit.cover,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.14),
                            Colors.black.withValues(alpha: 0.72),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      right: 14,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          SoftPill(
                            label: HotelConstants.hoursLabel,
                            backgroundColor:
                                Colors.black.withValues(alpha: 0.55),
                            textColor: Colors.white,
                            icon: Icons.circle,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 15,
                                  color: Color(0xFFF3C669),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  '${HotelConstants.rating} (${HotelConstants.reviewCount})',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      left: 20,
                      right: 20,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            HotelConstants.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              height: 1.1,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            HotelConstants.tagline,
                            style: TextStyle(
                              color: Color(0xFFF3DFB3),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: Colors.white70,
                                size: 15,
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  HotelConstants.shortLocation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Quick Actions row
            Row(
              children: [
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.call_rounded,
                    label: 'Call',
                    onTap: () => LauncherService.call(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.chat_rounded,
                    label: 'WhatsApp',
                    accentColor: AppTheme.whatsappGreen,
                    onTap: () => LauncherService.openWhatsApp(
                      context,
                      'Hello Hotel Sourabh, I would like to enquire about rooms / dining.',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.directions_rounded,
                    label: 'Directions',
                    accentColor: AppTheme.gold,
                    onTap: () => LauncherService.openMaps(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.celebration_rounded,
                    label: 'Banquet',
                    accentColor: AppTheme.nonVegRed,
                    onTap: () => state.setTab(AppTab.events.index),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // Core Offerings
            const SectionHeader(title: 'Everything under one roof'),
            const SizedBox(height: 12),
            ResponsiveWrapGrid(
              tabletColumns: 2,
              desktopColumns: 3,
              children: [
                _OfferingCard(
                  imageAsset: HotelConstants.imgDeluxe,
                  title: 'AC Lodging',
                  subtitle:
                      '${HotelConstants.totalRooms} rooms • From ${HotelConstants.currencySymbol}${HotelRepository.rooms.first.roomOnlyPrice}/night',
                  cta: 'View rooms',
                  onTap: () => state.setTab(AppTab.rooms.index),
                ),
                _OfferingCard(
                  imageAsset: HotelConstants.imgRestaurant,
                  title: 'Restaurant & Bar',
                  subtitle: 'Veg & Non-Veg dining • Separate bar',
                  cta: 'Browse menu',
                  onTap: () => state.setTab(AppTab.dining.index),
                ),
                _OfferingCard(
                  imageAsset: HotelConstants.imgBanquet,
                  title: 'Banquet & Lawn',
                  subtitle: 'Weddings, parties & business meets',
                  cta: 'Plan an event',
                  onTap: () => state.setTab(AppTab.events.index),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // Key amenities strip
            const SectionHeader(title: 'Comfort & Amenities'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HotelRepository.amenities.take(8).map((amenity) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Text(
                    amenity,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 26),

            // Nearby Nanded attractions
            SectionHeader(
              title: 'Nearby in Nanded',
              actionLabel: 'Directions',
              onAction: () => LauncherService.openMaps(context),
            ),
            const SizedBox(height: 12),
            ResponsiveWrapGrid(
              tabletColumns: 2,
              desktopColumns: 2,
              spacing: 10,
              children: HotelRepository.nearbyPlaces.take(6).map((place) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppTheme.goldSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _placeIcon(place.category),
                          size: 18,
                          color: AppTheme.gold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.ink,
                              ),
                            ),
                            Text(
                              place.category,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        place.distance,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  IconData _placeIcon(String category) {
    switch (category) {
      case 'Airport':
        return Icons.flight_rounded;
      case 'Transit':
        return Icons.train_rounded;
      case 'Temple':
      case 'Landmark':
        return Icons.temple_hindu_rounded;
      default:
        return Icons.place_rounded;
    }
  }
}

class _OfferingCard extends StatelessWidget {
  final String imageAsset;
  final String title;
  final String subtitle;
  final String cta;
  final VoidCallback onTap;

  const _OfferingCard({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(color: AppTheme.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(imageAsset, fit: BoxFit.cover),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            cta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.gold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: AppTheme.gold,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
