import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../data/hotel_repository.dart';
import '../models/models.dart';
import '../services/launcher_service.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

class DiningScreen extends StatefulWidget {
  final AppState state;
  const DiningScreen({super.key, required this.state});

  @override
  State<DiningScreen> createState() => _DiningScreenState();
}

class _DiningScreenState extends State<DiningScreen> {
  MenuSection _section = MenuSection.restaurant;
  bool _vegOnly = false;
  String _query = '';

  List<MenuItemModel> get _filteredItems {
    return HotelRepository.menuItems.where((item) {
      if (item.section != _section) return false;
      if (_vegOnly && !item.isVeg) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return item.name.toLowerCase().contains(q) ||
            item.category.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    final bannerAsset = _section == MenuSection.restaurant
        ? HotelConstants.imgRestaurant
        : HotelConstants.imgBar;
    final count = widget.state.cartItemCount;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.only(bottom: count > 0 ? 104 : 32),
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Restaurant & Bar',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.ink,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Veg & Non-Veg Dining • Ground-floor Bar • Room Service',
                            style: TextStyle(
                                fontSize: 13, color: AppTheme.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openTableSheet(context),
                      icon: const Icon(Icons.event_seat_outlined, size: 17),
                      label: const Text('Reserve'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Section visual banner
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  child: AspectRatio(
                    aspectRatio:
                        MediaQuery.sizeOf(context).width >= 720 ? 3.2 : 2.2,
                    child: Image.asset(bannerAsset, fit: BoxFit.cover),
                  ),
                ),

                const SizedBox(height: 14),

                // Switcher: Restaurant vs Bar
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<MenuSection>(
                    segments: const [
                      ButtonSegment(
                        value: MenuSection.restaurant,
                        icon: Icon(Icons.restaurant_rounded, size: 18),
                        label: Text('Restaurant'),
                      ),
                      ButtonSegment(
                        value: MenuSection.bar,
                        icon: Icon(Icons.local_bar_rounded, size: 18),
                        label: Text('Bar & Drinks'),
                      ),
                    ],
                    selected: {_section},
                    onSelectionChanged: (s) =>
                        setState(() => _section = s.first),
                  ),
                ),

                const SizedBox(height: 12),

                // Search & Veg filter
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        decoration: const InputDecoration(
                          hintText: 'Search dishes or drinks...',
                          prefixIcon: Icon(Icons.search_rounded, size: 20),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilterChip(
                      selected: _vegOnly,
                      onSelected: (v) => setState(() => _vegOnly = v),
                      avatar: const DietaryBadge(isVeg: true),
                      label: const Text('Veg'),
                      selectedColor: AppTheme.vegGreenSoft,
                      checkmarkColor: AppTheme.vegGreen,
                      side: BorderSide(
                        color:
                            _vegOnly ? AppTheme.vegGreen : AppTheme.border,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                const Text(
                  'Sample menu — prices are indicative. Call staff to confirm current menu & specials.',
                  style: TextStyle(fontSize: 12, color: AppTheme.inkSubtle),
                ),
                const SizedBox(height: 14),

                if (items.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Center(
                      child: Text(
                        'No items match your filter.',
                        style: TextStyle(color: AppTheme.inkMuted),
                      ),
                    ),
                  )
                else
                  ResponsiveWrapGrid(
                    tabletColumns: 2,
                    desktopColumns: 2,
                    spacing: 12,
                    children: items
                        .map(
                          (item) => _MenuItemCard(
                            item: item,
                            qty: widget.state.quantityOf(item.id),
                            onAdd: () => widget.state.incrementItem(item.id),
                            onRemove: () => widget.state.decrementItem(item.id),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
        ),

        // Sticky order bag bar
        if (count > 0)
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Material(
                  color: AppTheme.espresso,
                  elevation: 6,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => _openOrderSheet(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.gold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Est. ${HotelConstants.currencySymbol}${widget.state.cartTotal}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const Text(
                            'Review Order',
                            style: TextStyle(
                              color: Color(0xFFF3DFB3),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Color(0xFFF3DFB3),
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _openOrderSheet(BuildContext context) {
    showCleanSheet<void>(
      context,
      builder: (_) => _OrderSheet(state: widget.state),
    );
  }

  void _openTableSheet(BuildContext context) {
    showCleanSheet<void>(
      context,
      builder: (_) => _TableReservationSheet(state: widget.state),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _MenuItemCard({
    required this.item,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: qty > 0 ? AppTheme.gold : AppTheme.border,
          width: qty > 0 ? 1.4 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    DietaryBadge(isVeg: item.isVeg),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        item.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.inkSubtle,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (item.isPopular) ...[
                      const SizedBox(width: 6),
                      const SoftPill(
                        label: 'Popular',
                        backgroundColor: AppTheme.goldSoft,
                        textColor: AppTheme.barAmber,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.inkMuted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${HotelConstants.currencySymbol}${item.indicativePrice}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          qty == 0
              ? OutlinedButton(
                  onPressed: onAdd,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(68, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    side: const BorderSide(color: AppTheme.gold),
                    foregroundColor: AppTheme.gold,
                  ),
                  child: const Text('Add'),
                )
              : Container(
                  decoration: BoxDecoration(
                    color: AppTheme.goldSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.gold),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: onRemove,
                        icon: const Icon(Icons.remove_rounded, size: 17),
                        color: AppTheme.ink,
                        constraints:
                            const BoxConstraints(minWidth: 32, minHeight: 34),
                        padding: EdgeInsets.zero,
                      ),
                      Text(
                        '$qty',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: AppTheme.ink,
                        ),
                      ),
                      IconButton(
                        onPressed: onAdd,
                        icon: const Icon(Icons.add_rounded, size: 17),
                        color: AppTheme.ink,
                        constraints:
                            const BoxConstraints(minWidth: 32, minHeight: 34),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }
}

class _OrderSheet extends StatefulWidget {
  final AppState state;
  const _OrderSheet({required this.state});

  @override
  State<_OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<_OrderSheet> {
  String _mode = 'Dine-In';
  final _refCtrl = TextEditingController();

  @override
  void dispose() {
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _send({required bool viaWhatsApp}) async {
    final entries = widget.state.cartEntries;
    if (entries.isEmpty) return;

    final ref = _refCtrl.text.trim();
    final msg = StringBuffer()
      ..writeln('Hello Hotel Sourabh,')
      ..writeln('$_mode Order Request${ref.isNotEmpty ? ' ($ref)' : ''}:');
    for (final (item, qty) in entries) {
      msg.writeln('• $qty × ${item.name} (~₹${item.indicativePrice * qty})');
    }
    msg.writeln('Estimated total: ₹${widget.state.cartTotal} (please confirm final bill).');

    final request = SavedRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: RequestType.dining,
      title: '$_mode Order (${widget.state.cartItemCount} items)',
      summary: 'Est. ₹${widget.state.cartTotal} • ${entries.map((e) => e.$1.name).take(2).join(', ')}',
      whatsappMessage: msg.toString().trim(),
      createdAt: DateTime.now(),
    );

    await widget.state.addRequest(request);
    widget.state.clearCart();
    if (!mounted) return;
    Navigator.pop(context);
    if (viaWhatsApp) {
      await LauncherService.openWhatsApp(context, request.whatsappMessage);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order saved under Info → My Requests'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.state.cartEntries;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Order Summary',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () {
                  widget.state.clearCart();
                  Navigator.pop(context);
                },
                child: const Text('Clear',
                    style: TextStyle(color: AppTheme.nonVegRed)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...entries.map((pair) {
            final (item, qty) = pair;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  DietaryBadge(isVeg: item.isVeg),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$qty × ${item.name}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '₹${item.indicativePrice * qty}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 24),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Dine-In', label: Text('Dine-In')),
              ButtonSegment(value: 'Room Service', label: Text('Room Service')),
              ButtonSegment(value: 'Takeaway', label: Text('Takeaway')),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _refCtrl,
            decoration: InputDecoration(
              labelText: _mode == 'Room Service'
                  ? 'Room Number'
                  : 'Name / Table Number (optional)',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Estimated Total',
                  style: TextStyle(color: AppTheme.inkMuted, fontSize: 14)),
              Text(
                '₹${widget.state.cartTotal}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _send(viaWhatsApp: false),
                  child: const Text('Save'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _send(viaWhatsApp: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.whatsappGreen,
                  ),
                  icon: const Icon(Icons.chat_rounded, size: 18),
                  label: const Text('Order via WhatsApp'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TableReservationSheet extends StatefulWidget {
  final AppState state;
  const _TableReservationSheet({required this.state});

  @override
  State<_TableReservationSheet> createState() => _TableReservationSheetState();
}

class _TableReservationSheetState extends State<_TableReservationSheet> {
  final _nameCtrl = TextEditingController();
  final _timeCtrl = TextEditingController(text: '8:00 PM');
  String _area = 'Family Dining';
  int _guests = 4;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim().isEmpty ? 'Guest' : _nameCtrl.text.trim();
    final msg = 'Hello Hotel Sourabh, please reserve a table:\n'
        '• Section: $_area\n'
        '• Guests: $_guests\n'
        '• Preferred time: ${_timeCtrl.text.trim()}\n'
        '• Name: $name';
    final req = SavedRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: RequestType.table,
      title: 'Table for $_guests ($_area)',
      summary: 'Today at ${_timeCtrl.text.trim()} • $name',
      whatsappMessage: msg,
      createdAt: DateTime.now(),
    );
    await widget.state.addRequest(req);
    if (!mounted) return;
    Navigator.pop(context);
    await LauncherService.openWhatsApp(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          const Text(
            'Reserve a Table',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Family Dining', label: Text('Dining')),
              ButtonSegment(value: 'Bar Lounge', label: Text('Bar')),
              ButtonSegment(value: 'Garden Lawn', label: Text('Lawn')),
            ],
            selected: {_area},
            onSelectionChanged: (s) => setState(() => _area = s.first),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text('Guests',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const Spacer(),
              IconButton(
                onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Text('$_guests',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              IconButton(
                onPressed:
                    _guests < 20 ? () => setState(() => _guests++) : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _timeCtrl,
            decoration: const InputDecoration(labelText: 'Preferred Date / Time'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Your Name'),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.whatsappGreen,
              ),
              icon: const Icon(Icons.chat_rounded, size: 18),
              label: const Text('Request Table on WhatsApp'),
            ),
          ),
        ],
      ),
    );
  }
}
