import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../data/hotel_repository.dart';
import '../models/models.dart';
import '../services/launcher_service.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

class RoomsScreen extends StatelessWidget {
  final AppState state;
  const RoomsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: PageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rooms & Lodging',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '${HotelConstants.totalRooms} AC rooms across ${HotelConstants.totalFloors} floors  •  '
              'Check-in ${HotelConstants.checkInTime}  •  Check-out ${HotelConstants.checkOutTime}',
              style: TextStyle(fontSize: 13.5, color: AppTheme.inkMuted),
            ),
            const SizedBox(height: 18),
            ResponsiveWrapGrid(
              tabletColumns: 2,
              desktopColumns: 2,
              spacing: 16,
              children: HotelRepository.rooms
                  .map(
                    (room) => _RoomCard(
                      room: room,
                      onOpenBooking: () => _openBookingSheet(context, room),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceTintWarm,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 18, color: AppTheme.inkMuted),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Indicative starting tariffs shown (+ applicable taxes). '
                      'Tap "Request Stay" to send your dates directly via WhatsApp or call the front desk.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.inkMuted,
                        height: 1.4,
                      ),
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

  void _openBookingSheet(BuildContext context, RoomType room) {
    showCleanSheet<void>(
      context,
      builder: (_) => _BookingRequestSheet(room: room, state: state),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final RoomType room;
  final VoidCallback onOpenBooking;

  const _RoomCard({required this.room, required this.onOpenBooking});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(room.imageAsset, fit: BoxFit.cover),
                Positioned(
                  top: 12,
                  left: 12,
                  child: SoftPill(
                    label: room.viewLabel,
                    backgroundColor: Colors.black.withValues(alpha: 0.58),
                    textColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            room.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${room.bedType} • ${room.sizeLabel} • Up to ${room.maxAdults} guests',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  room.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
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
                  children: room.amenities.take(5).map((a) {
                    return SoftPill(
                      label: a,
                      backgroundColor: AppTheme.surfaceTintWarm,
                      textColor: AppTheme.inkMuted,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: room.isEnquiryOnly
                          ? const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Custom Rate',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.ink,
                                  ),
                                ),
                                Text(
                                  'Enquire for availability',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.inkMuted,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${HotelConstants.currencySymbol}${NumberFormat('#,##,###').format(room.roomOnlyPrice)}',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.ink,
                                  ),
                                ),
                                const Text(
                                  'per night + taxes',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    ElevatedButton(
                      onPressed: onOpenBooking,
                      child: Text(room.isEnquiryOnly ? 'Enquire' : 'Request Stay'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingRequestSheet extends StatefulWidget {
  final RoomType room;
  final AppState state;

  const _BookingRequestSheet({required this.room, required this.state});

  @override
  State<_BookingRequestSheet> createState() => _BookingRequestSheetState();
}

class _BookingRequestSheetState extends State<_BookingRequestSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  late DateTime _checkIn;
  late DateTime _checkOut;
  int _roomsCount = 1;
  int _adults = 2;
  bool _includeMeals = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _checkIn = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    _checkOut = _checkIn.add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  int get _nights => _checkOut.difference(_checkIn).inDays.clamp(1, 30);

  int get _nightlyRate {
    if (widget.room.isEnquiryOnly) return 0;
    if (_includeMeals && widget.room.mapPlanPrice != null) {
      return widget.room.mapPlanPrice!;
    }
    return widget.room.roomOnlyPrice;
  }

  int get _estimatedTotal => _nightlyRate * _nights * _roomsCount;

  Future<void> _pickDate({required bool isCheckIn}) async {
    final now = DateTime.now();
    final initial = isCheckIn ? _checkIn : _checkOut;
    final first = isCheckIn
        ? DateTime(now.year, now.month, now.day)
        : _checkIn.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isCheckIn) {
        _checkIn = picked;
        if (!_checkOut.isAfter(_checkIn)) {
          _checkOut = _checkIn.add(const Duration(days: 1));
        }
      } else {
        _checkOut = picked;
      }
    });
  }

  Future<void> _submit({required bool viaWhatsApp}) async {
    final fmt = DateFormat('dd MMM yyyy');
    final guestName = _nameCtrl.text.trim().isEmpty
        ? 'Guest'
        : _nameCtrl.text.trim();
    final guestPhone = _phoneCtrl.text.trim();
    final plan = _includeMeals && widget.room.mapPlanPrice != null
        ? 'MAP (with meals)'
        : 'Room Only';
    final estText = widget.room.isEnquiryOnly
        ? 'Rate on enquiry'
        : 'Est. ${HotelConstants.currencySymbol}${NumberFormat('#,##,###').format(_estimatedTotal)} + taxes';

    final message = StringBuffer()
      ..writeln('Hello Hotel Sourabh,')
      ..writeln('I would like to request a room booking:')
      ..writeln('• Room: ${widget.room.name} ($_roomsCount room${_roomsCount > 1 ? 's' : ''})')
      ..writeln('• Plan: $plan')
      ..writeln('• Check-in: ${fmt.format(_checkIn)} (${HotelConstants.checkInTime})')
      ..writeln('• Check-out: ${fmt.format(_checkOut)} (${HotelConstants.checkOutTime})')
      ..writeln('• Nights: $_nights | Guests: $_adults adults')
      ..writeln('• $estText')
      ..writeln('• Name: $guestName')
      ..write(guestPhone.isNotEmpty ? '• Phone: $guestPhone' : '');

    final request = SavedRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: RequestType.room,
      title: '${widget.room.name} ($_roomsCount×$_nights nights)',
      summary: '${fmt.format(_checkIn)} – ${fmt.format(_checkOut)} • $plan • $estText',
      whatsappMessage: message.toString().trim(),
      createdAt: DateTime.now(),
    );
    await widget.state.addRequest(request);

    if (!mounted) return;
    Navigator.pop(context);
    if (viaWhatsApp) {
      await LauncherService.openWhatsApp(context, request.whatsappMessage);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking request saved under Info → My Requests'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Text(
            'Request ${widget.room.name}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: 'Check-in',
                  value: fmt.format(_checkIn),
                  onTap: () => _pickDate(isCheckIn: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateField(
                  label: 'Check-out',
                  value: fmt.format(_checkOut),
                  onTap: () => _pickDate(isCheckIn: false),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CounterTile(
                  label: 'Rooms',
                  value: _roomsCount,
                  onMinus: _roomsCount > 1
                      ? () => setState(() => _roomsCount--)
                      : null,
                  onPlus: _roomsCount < 5
                      ? () => setState(() => _roomsCount++)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CounterTile(
                  label: 'Adults',
                  value: _adults,
                  onMinus:
                      _adults > 1 ? () => setState(() => _adults--) : null,
                  onPlus: _adults < 10
                      ? () => setState(() => _adults++)
                      : null,
                ),
              ),
            ],
          ),

          if (widget.room.mapPlanPrice != null) ...[
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Room Only')),
                ButtonSegment(value: true, label: Text('MAP (Meals)')),
              ],
              selected: {_includeMeals},
              onSelectionChanged: (s) => setState(() => _includeMeals = s.first),
            ),
          ],

          const SizedBox(height: 14),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Your Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number (optional)'),
          ),

          if (!widget.room.isEnquiryOnly) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.goldSoft,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Estimated ($_nights night${_nights > 1 ? 's' : ''}, $_roomsCount room${_roomsCount > 1 ? 's' : ''})',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.ink,
                    ),
                  ),
                  Text(
                    '${HotelConstants.currencySymbol}${NumberFormat('#,##,###').format(_estimatedTotal)} + tax',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _submit(viaWhatsApp: false),
                  child: const Text('Save Request'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _submit(viaWhatsApp: true),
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
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 16, color: AppTheme.gold),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppTheme.inkMuted)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterTile extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const _CounterTile({
    required this.label,
    required this.value,
    this.onMinus,
    this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.ink)),
          ),
          IconButton(
            onPressed: onMinus,
            icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          Text('$value',
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          IconButton(
            onPressed: onPlus,
            icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}
