import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../data/hotel_repository.dart';
import '../models/models.dart';
import '../services/launcher_service.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

class EventsScreen extends StatefulWidget {
  final AppState state;
  const EventsScreen({super.key, required this.state});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _guestsCtrl = TextEditingController(text: '100');
  String _eventType = 'Wedding / Reception';
  String _catering = 'Veg + Non-Veg';
  DateTime _eventDate = DateTime.now().add(const Duration(days: 14));

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _guestsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickEventDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _eventDate = picked);
    }
  }

  Future<void> _sendEnquiry({required bool viaWhatsApp}) async {
    final fmt = DateFormat('dd MMM yyyy');
    final name = _nameCtrl.text.trim().isEmpty ? 'Guest' : _nameCtrl.text.trim();
    final guests = _guestsCtrl.text.trim().isEmpty ? 'TBD' : _guestsCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    final msg = 'Hello Hotel Sourabh,\n'
        'I would like to enquire about Banquet / Event booking:\n'
        '• Event: $_eventType\n'
        '• Date: ${fmt.format(_eventDate)}\n'
        '• Expected Guests: $guests\n'
        '• Catering: $_catering\n'
        '• Name: $name'
        '${phone.isNotEmpty ? '\n• Phone: $phone' : ''}';

    await widget.state.addRequest(
      SavedRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: RequestType.event,
        title: '$_eventType ($guests guests)',
        summary: '${fmt.format(_eventDate)} • $_catering',
        whatsappMessage: msg,
        createdAt: DateTime.now(),
      ),
    );

    if (!mounted) return;
    if (viaWhatsApp) {
      await LauncherService.openWhatsApp(context, msg);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event enquiry saved under Info → My Requests'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM yyyy');
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: PageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Banquet & Events',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Celebrations, weddings, parties & corporate gatherings in Nanded.',
              style: TextStyle(fontSize: 13.5, color: AppTheme.inkMuted),
            ),
            const SizedBox(height: 18),
            ResponsiveWrapGrid(
              tabletColumns: 2,
              desktopColumns: 2,
              spacing: 16,
              children: HotelRepository.venues
                  .map((v) => _VenueCard(venue: v))
                  .toList(),
            ),
            const SizedBox(height: 24),

            // Clean Enquiry Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Event Enquiry',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Share your date and guest count to receive availability and package quotes.',
                      style: TextStyle(fontSize: 13, color: AppTheme.inkMuted),
                    ),
                    const SizedBox(height: 16),
                    ResponsiveWrapGrid(
                      tabletColumns: 2,
                      desktopColumns: 2,
                      spacing: 12,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _eventType,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Event Type'),
                          items: const [
                            DropdownMenuItem(
                              value: 'Wedding / Reception',
                              child: Text('Wedding / Reception',
                                  overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'Engagement',
                              child: Text('Engagement',
                                  overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'Birthday / Family Party',
                              child: Text('Birthday / Family Party',
                                  overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'Corporate Meeting',
                              child: Text('Corporate Meeting',
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _eventType = v ?? _eventType),
                        ),
                        InkWell(
                          onTap: _pickEventDate,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          child: InputDecorator(
                            decoration:
                                const InputDecoration(labelText: 'Event Date'),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_outlined,
                                    size: 16, color: AppTheme.gold),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(fmt.format(_eventDate),
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ],
                            ),
                          ),
                        ),
                        TextField(
                          controller: _guestsCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Expected Guests'),
                        ),
                        DropdownButtonFormField<String>(
                          initialValue: _catering,
                          isExpanded: true,
                          decoration: const InputDecoration(
                              labelText: 'Catering Preference'),
                          items: const [
                            DropdownMenuItem(
                                value: 'Veg Only',
                                child: Text('Veg Only',
                                    overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(
                                value: 'Veg + Non-Veg',
                                child: Text('Veg + Non-Veg',
                                    overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(
                                value: 'Veg + Non-Veg + Bar',
                                child: Text('Veg + Non-Veg + Bar',
                                    overflow: TextOverflow.ellipsis)),
                          ],
                          onChanged: (v) =>
                              setState(() => _catering = v ?? _catering),
                        ),
                        TextField(
                          controller: _nameCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Your Name'),
                        ),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                              labelText: 'Phone Number (optional)'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _sendEnquiry(viaWhatsApp: false),
                            child: const Text('Save Enquiry'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: () => _sendEnquiry(viaWhatsApp: true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.whatsappGreen,
                            ),
                            icon: const Icon(Icons.chat_rounded, size: 18),
                            label: const Text('Send via WhatsApp'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VenueCard extends StatelessWidget {
  final VenueSpace venue;
  const _VenueCard({required this.venue});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.asset(venue.imageAsset, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        venue.name,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                    SoftPill(
                      label: venue.capacity,
                      backgroundColor: AppTheme.goldSoft,
                      textColor: AppTheme.barAmber,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  venue.description,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.inkMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: venue.idealFor
                      .map((tag) => SoftPill(
                            label: tag,
                            backgroundColor: AppTheme.surfaceTintWarm,
                            textColor: AppTheme.inkMuted,
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
