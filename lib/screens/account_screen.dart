import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../data/hotel_repository.dart';
import '../models/models.dart';
import '../services/launcher_service.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';
import 'admin_screen.dart';
import 'auth_screen.dart';

/// User profile & hospitality preferences editor + Admin Panel entry point.
class AccountScreen extends StatefulWidget {
  final AppState state;
  const AccountScreen({super.key, required this.state});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DietaryPref _dietary = DietaryPref.both;
  DiningPref _diningPref = DiningPref.dineIn;
  String _preferredRoom = '';
  bool _whatsappUpdates = true;
  bool _saving = false;
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();
    _hydrateFromState();
  }

  void _hydrateFromState() {
    final user = widget.state.currentUser;
    if (user == null) return;
    _nameCtrl.text = user.name;
    _phoneCtrl.text = user.phone;
    _emailCtrl.text = user.email;
    _notesCtrl.text = user.preferences.specialNotes;
    _dietary = user.preferences.dietary;
    _diningPref = user.preferences.diningPreference;
    _preferredRoom = user.preferences.preferredRoom;
    _whatsappUpdates = user.preferences.whatsappUpdates;
    _hydrated = true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await widget.state.saveProfile(
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      email: _emailCtrl.text,
      preferences: UserPreferences(
        dietary: _dietary,
        preferredRoom: _preferredRoom,
        diningPreference: _diningPref,
        whatsappUpdates: _whatsappUpdates,
        specialNotes: _notesCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Profile & preferences saved.'
              : 'Saved locally, but cloud sync failed.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account & Preferences')),
      body: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final user = widget.state.currentUser;
          if (user == null) {
            return AuthScreen(
              state: widget.state,
              allowCancel: false,
              onDone: () => _hydrateFromState(),
            );
          }
          if (!_hydrated) _hydrateFromState();

          final roomOptions = [
            '',
            ...HotelRepository.rooms.map((r) => r.name),
          ];
          final safeRoom =
              roomOptions.contains(_preferredRoom) ? _preferredRoom : '';

          final providerLabel = switch (user.authProvider) {
            AuthProviderType.phone => 'Phone OTP',
            AuthProviderType.google => 'Google',
            AuthProviderType.anonymous => 'Guest ID',
          };

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: PageContainer(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Identity & UID card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppTheme.goldSoft,
                                  child: Icon(
                                    user.isGuest
                                        ? Icons.person_outline_rounded
                                        : Icons.verified_user_rounded,
                                    color: AppTheme.gold,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.displayLabel,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          SoftPill(
                                            label: providerLabel,
                                            backgroundColor: AppTheme.goldSoft,
                                            textColor: AppTheme.ink,
                                          ),
                                          if (user.isAdmin)
                                            const SoftPill(
                                              label: 'Admin',
                                              backgroundColor:
                                                  AppTheme.vegGreenSoft,
                                              textColor: AppTheme.vegGreen,
                                              icon: Icons
                                                  .admin_panel_settings_rounded,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceTintWarm,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusSm),
                              ),
                              child: Row(
                                children: [
                                  const Text(
                                    'User ID: ',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.inkMuted,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      user.uid,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'monospace',
                                        color: AppTheme.ink,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Copy User ID',
                                    iconSize: 18,
                                    onPressed: () => LauncherService.copyText(
                                      context,
                                      user.uid,
                                      'User ID',
                                    ),
                                    icon: const Icon(Icons.copy_rounded),
                                  ),
                                ],
                              ),
                            ),
                            if (user.isGuest) ...[
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => AuthScreen(
                                      state: widget.state,
                                      allowCancel: true,
                                      onDone: () {
                                        Navigator.of(context).pop();
                                        setState(() => _hydrated = false);
                                      },
                                    ),
                                  ),
                                ),
                                icon: const Icon(Icons.login_rounded, size: 18),
                                label: const Text(
                                  'Sign In with Phone or Google',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Admin Panel shortcut (visible only to role == 'admin')
                    if (user.isAdmin) ...[
                      Card(
                        color: AppTheme.goldSoft,
                        child: ListTile(
                          leading: const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: AppTheme.gold,
                          ),
                          title: const Text(
                            'Admin Panel',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(
                            'View all users, preferences & manage enquiries',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AdminScreen(state: widget.state),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Editable details & preferences
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Your Details',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _nameCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                hintText: 'e.g. Rajesh Patil',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Phone Number',
                                hintText: '+91 98505 10610',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email (optional)',
                                hintText: 'you@example.com',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Hospitality Preferences',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Dietary Preference',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: DietaryPref.values
                                  .map(
                                    (pref) => ChoiceChip(
                                      label: Text(pref.label),
                                      selected: _dietary == pref,
                                      onSelected: (_) =>
                                          setState(() => _dietary = pref),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<String>(
                              initialValue: safeRoom,
                              decoration: const InputDecoration(
                                labelText: 'Preferred Room Type',
                                prefixIcon: Icon(Icons.bed_outlined),
                              ),
                              items: roomOptions
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r,
                                      child: Text(
                                        r.isEmpty ? 'No preference' : r,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _preferredRoom = v ?? ''),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Preferred Dining Style',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: DiningPref.values
                                  .map(
                                    (pref) => ChoiceChip(
                                      label: Text(pref.label),
                                      selected: _diningPref == pref,
                                      onSelected: (_) =>
                                          setState(() => _diningPref = pref),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 10),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'WhatsApp Booking Updates',
                                style: TextStyle(fontSize: 14),
                              ),
                              subtitle: const Text(
                                'Receive confirmations & seasonal offers',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: _whatsappUpdates,
                              onChanged: (v) =>
                                  setState(() => _whatsappUpdates = v),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _notesCtrl,
                              maxLines: 3,
                              maxLength: 500,
                              decoration: const InputDecoration(
                                labelText: 'Special Notes / Allergies',
                                hintText:
                                    'e.g. Early check-in, quiet floor, Jain food',
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: _saving ? null : _save,
                              icon: _saving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.save_rounded, size: 18),
                              label: const Text('Save Profile & Preferences'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await widget.state.signOut();
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
