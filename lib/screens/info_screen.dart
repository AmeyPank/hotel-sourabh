import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../data/hotel_repository.dart';
import '../models/models.dart';
import '../services/launcher_service.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';
import 'account_screen.dart';
import 'admin_screen.dart';

class InfoScreen extends StatelessWidget {
  final AppState state;
  const InfoScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final requests = state.requests;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: PageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Info & Contact',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 16),

            // Account, Preferences & Admin shortcut
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.goldSoft,
                  child: Icon(
                    state.isAdmin
                        ? Icons.admin_panel_settings_rounded
                        : Icons.person_outline_rounded,
                    color: AppTheme.gold,
                  ),
                ),
                title: Text(
                  state.currentUser?.displayLabel ?? 'Account & Preferences',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  state.currentUser != null
                      ? 'ID: ${state.currentUser!.uid.length > 12 ? "${state.currentUser!.uid.substring(0, 12)}…" : state.currentUser!.uid}'
                      : 'Sign in to save your name, preferences & requests',
                ),
                trailing: state.isAdmin
                    ? TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AdminScreen(state: state),
                          ),
                        ),
                        child: const Text('Admin'),
                      )
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AccountScreen(state: state),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            ResponsiveWrapGrid(
              tabletColumns: 2,
              desktopColumns: 2,
              spacing: 16,
              children: [
                // Address & Directions card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.location_on_rounded,
                                color: AppTheme.gold, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Location',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          HotelConstants.fullAddress,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppTheme.inkMuted,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => LauncherService.copyText(
                                  context,
                                  HotelConstants.fullAddress,
                                  'Address',
                                ),
                                icon: const Icon(Icons.copy_rounded, size: 16),
                                label: const Text('Copy'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    LauncherService.openMaps(context),
                                icon: const Icon(Icons.directions_rounded,
                                    size: 16),
                                label: const Text('Directions'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Direct contact card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.call_rounded,
                                color: AppTheme.gold, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Direct Contact',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _ContactRow(
                          label: 'Mobile / Reservations',
                          value: HotelConstants.primaryPhoneDisplay,
                          onTap: () => LauncherService.call(context),
                          onCopy: () => LauncherService.copyText(
                            context,
                            HotelConstants.primaryPhoneDisplay,
                            'Phone number',
                          ),
                        ),
                        const Divider(height: 18),
                        _ContactRow(
                          label: 'Landline',
                          value: HotelConstants.landlineDisplay,
                          onTap: () => LauncherService.call(
                            context,
                            HotelConstants.landlineRaw,
                          ),
                          onCopy: () => LauncherService.copyText(
                            context,
                            HotelConstants.landlineDisplay,
                            'Landline number',
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => LauncherService.openWhatsApp(
                              context,
                              'Hello Hotel Sourabh, I have an enquiry.',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.whatsappGreen,
                            ),
                            icon: const Icon(Icons.chat_rounded, size: 17),
                            label: const Text('Chat on WhatsApp'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Guest Policies
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Guest Policies & Timings',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...HotelRepository.policies.map(
                      (policy) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Icon(Icons.circle,
                                  size: 6, color: AppTheme.gold),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                policy,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppTheme.inkMuted,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // My Saved Requests
            SectionHeader(
              title: 'My Requests (${requests.length})',
              actionLabel: requests.isNotEmpty ? 'Clear all' : null,
              onAction:
                  requests.isNotEmpty ? () => state.clearAllRequests() : null,
            ),
            const SizedBox(height: 10),

            if (requests.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Text(
                  'No saved requests yet. Your room bookings, dining orders, table reservations, and event enquiries will appear here.',
                  style: TextStyle(fontSize: 13.5, color: AppTheme.inkMuted),
                ),
              )
            else
              ...requests.map(
                (req) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppTheme.goldSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _requestIcon(req.type),
                              size: 19,
                              color: AppTheme.gold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        req.title,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.ink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    RequestStatusPill(status: req.status),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  req.summary,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppTheme.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd MMM, hh:mm a')
                                      .format(req.createdAt),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.inkSubtle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Send via WhatsApp',
                            onPressed: () => LauncherService.openWhatsApp(
                                context, req.whatsappMessage),
                            icon: const Icon(Icons.chat_outlined,
                                color: AppTheme.whatsappGreen, size: 20),
                          ),
                          IconButton(
                            tooltip: 'Remove',
                            onPressed: () => state.removeRequest(req.id),
                            icon: const Icon(Icons.delete_outline_rounded,
                                color: AppTheme.inkSubtle, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 16),
            const Center(
              child: Text(
                '${HotelConstants.name} • Nanded, Maharashtra\nBuilt for Android & Web',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppTheme.inkSubtle),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _requestIcon(RequestType type) {
    switch (type) {
      case RequestType.room:
        return Icons.bed_rounded;
      case RequestType.dining:
        return Icons.restaurant_rounded;
      case RequestType.table:
        return Icons.event_seat_rounded;
      case RequestType.event:
        return Icons.celebration_rounded;
    }
  }
}

class _ContactRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  const _ContactRow({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.inkMuted)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink)),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: onCopy,
          icon: const Icon(Icons.copy_rounded,
              size: 18, color: AppTheme.inkMuted),
        ),
        IconButton(
          onPressed: onTap,
          icon: const Icon(Icons.call_outlined, size: 19, color: AppTheme.gold),
        ),
      ],
    );
  }
}
