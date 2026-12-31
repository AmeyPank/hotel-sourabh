import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/launcher_service.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

/// Role-protected Admin Panel for viewing registered + guest users, their
/// saved preferences, and managing guest enquiries/requests.
class AdminScreen extends StatefulWidget {
  final AppState state;
  const AdminScreen({super.key, required this.state});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _searchCtrl = TextEditingController();
  RequestStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.state.loadAdminData();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _statusBg(RequestStatus s) => switch (s) {
        RequestStatus.newRequest => AppTheme.goldSoft,
        RequestStatus.confirmed => AppTheme.vegGreenSoft,
        RequestStatus.completed => AppTheme.surfaceTintWarm,
        RequestStatus.cancelled => AppTheme.nonVegRedSoft,
      };

  Color _statusInk(RequestStatus s) => switch (s) {
        RequestStatus.newRequest => AppTheme.barAmber,
        RequestStatus.confirmed => AppTheme.vegGreen,
        RequestStatus.completed => AppTheme.inkMuted,
        RequestStatus.cancelled => AppTheme.nonVegRed,
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        if (!widget.state.isAdmin) {
          return Scaffold(
            appBar: AppBar(title: const Text('Admin Panel')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Admin access required. Set role="admin" on your user document in Firebase Console to unlock this panel.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.inkMuted),
                ),
              ),
            ),
          );
        }

        final users = widget.state.adminUsers;
        final requests = widget.state.adminRequests;
        final query = _searchCtrl.text.trim().toLowerCase();

        final filteredUsers = users.where((u) {
          if (query.isEmpty) return true;
          return u.name.toLowerCase().contains(query) ||
              u.phone.toLowerCase().contains(query) ||
              u.email.toLowerCase().contains(query) ||
              u.uid.toLowerCase().contains(query);
        }).toList();

        final filteredRequests = requests.where((r) {
          if (_statusFilter != null && r.status != _statusFilter) return false;
          if (query.isEmpty) return true;
          return r.userName.toLowerCase().contains(query) ||
              r.userPhone.toLowerCase().contains(query) ||
              r.title.toLowerCase().contains(query) ||
              r.summary.toLowerCase().contains(query) ||
              r.userId.toLowerCase().contains(query);
        }).toList();

        final guestCount = users.where((u) => u.isGuest).length;
        final registeredCount = users.length - guestCount;
        final fmt = DateFormat('d MMM, h:mm a');

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Admin Panel'),
              actions: [
                IconButton(
                  tooltip: 'Refresh Data',
                  onPressed: widget.state.adminLoading
                      ? null
                      : widget.state.loadAdminData,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(text: 'Users (${users.length})'),
                  Tab(text: 'Requests (${requests.length})'),
                ],
              ),
            ),
            body: Column(
              children: [
                if (widget.state.adminLoading)
                  const LinearProgressIndicator(minHeight: 2),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Column(
                    children: [
                      // KPI strip
                      Row(
                        children: [
                          _KpiBox(
                            label: 'Total Users',
                            value: '${users.length}',
                          ),
                          const SizedBox(width: 8),
                          _KpiBox(
                            label: 'Signed In',
                            value: '$registeredCount',
                          ),
                          const SizedBox(width: 8),
                          _KpiBox(
                            label: 'Guests',
                            value: '$guestCount',
                          ),
                          const SizedBox(width: 8),
                          _KpiBox(
                            label: 'Requests',
                            value: '${requests.length}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Search by name, phone, email, or UID…',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      if (widget.state.adminError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.state.adminError!,
                          style: const TextStyle(
                            color: AppTheme.nonVegRed,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Tab 1: Users & Preferences
                      filteredUsers.isEmpty
                          ? const Center(
                              child: Text(
                                'No users found.',
                                style: TextStyle(color: AppTheme.inkMuted),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: filteredUsers.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, idx) {
                                final u = filteredUsers[idx];
                                final p = u.preferences;
                                final providerLabel = switch (u.authProvider) {
                                  AuthProviderType.phone => 'Phone',
                                  AuthProviderType.google => 'Google',
                                  AuthProviderType.anonymous => 'Guest',
                                };
                                return Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                u.displayLabel,
                                                style: const TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            SoftPill(
                                              label: providerLabel,
                                              backgroundColor:
                                                  AppTheme.goldSoft,
                                              textColor: AppTheme.ink,
                                            ),
                                            if (u.isAdmin) ...[
                                              const SizedBox(width: 6),
                                              const SoftPill(
                                                label: 'Admin',
                                                backgroundColor:
                                                    AppTheme.vegGreenSoft,
                                                textColor: AppTheme.vegGreen,
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'UID: ${u.uid}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontFamily: 'monospace',
                                            color: AppTheme.inkSubtle,
                                          ),
                                        ),
                                        if (u.phone.isNotEmpty ||
                                            u.email.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            [
                                              if (u.phone.isNotEmpty) u.phone,
                                              if (u.email.isNotEmpty) u.email,
                                            ].join(' • '),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppTheme.inkMuted,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            SoftPill(
                                              label: 'Food: ${p.dietary.label}',
                                              backgroundColor:
                                                  AppTheme.surfaceTintWarm,
                                              textColor: AppTheme.ink,
                                            ),
                                            SoftPill(
                                              label: p.diningPreference.label,
                                              backgroundColor:
                                                  AppTheme.surfaceTintWarm,
                                              textColor: AppTheme.ink,
                                            ),
                                            if (p.preferredRoom.isNotEmpty)
                                              SoftPill(
                                                label: p.preferredRoom,
                                                backgroundColor:
                                                    AppTheme.surfaceTintWarm,
                                                textColor: AppTheme.ink,
                                              ),
                                            SoftPill(
                                              label: p.whatsappUpdates
                                                  ? 'WhatsApp: On'
                                                  : 'WhatsApp: Off',
                                              backgroundColor: p.whatsappUpdates
                                                  ? AppTheme.vegGreenSoft
                                                  : AppTheme.surfaceTintWarm,
                                              textColor: p.whatsappUpdates
                                                  ? AppTheme.vegGreen
                                                  : AppTheme.inkMuted,
                                            ),
                                          ],
                                        ),
                                        if (p.specialNotes.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            'Notes: ${p.specialNotes}',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppTheme.inkMuted,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 6),
                                        Text(
                                          'Last active: ${fmt.format(u.lastActiveAt)}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppTheme.inkSubtle,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                      // Tab 2: Enquiries / Requests
                      Column(
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                            child: Row(
                              children: [
                                ChoiceChip(
                                  label: const Text('All'),
                                  selected: _statusFilter == null,
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = null),
                                ),
                                const SizedBox(width: 8),
                                ...RequestStatus.values.map(
                                  (s) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(s.label),
                                      selected: _statusFilter == s,
                                      onSelected: (_) =>
                                          setState(() => _statusFilter = s),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: filteredRequests.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No requests match this filter.',
                                      style:
                                          TextStyle(color: AppTheme.inkMuted),
                                    ),
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.all(16),
                                    itemCount: filteredRequests.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (context, idx) {
                                      final r = filteredRequests[idx];
                                      final isTerminal =
                                          r.status == RequestStatus.completed;
                                      return Card(
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      r.title,
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                  SoftPill(
                                                    label: r.status.label,
                                                    backgroundColor:
                                                        _statusBg(r.status),
                                                    textColor:
                                                        _statusInk(r.status),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${r.userName.isNotEmpty ? r.userName : "Guest"}'
                                                '${r.userPhone.isNotEmpty ? " • ${r.userPhone}" : ""}'
                                                ' • ${fmt.format(r.createdAt)}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.inkMuted,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                r.summary,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  height: 1.4,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Row(
                                                children: [
                                                  if (r.userPhone.isNotEmpty)
                                                    IconButton(
                                                      tooltip: 'Call Guest',
                                                      onPressed: () =>
                                                          LauncherService.call(
                                                        context,
                                                        r.userPhone,
                                                      ),
                                                      icon: const Icon(
                                                        Icons.call_rounded,
                                                        size: 18,
                                                      ),
                                                    ),
                                                  IconButton(
                                                    tooltip: 'Open WhatsApp',
                                                    onPressed: () =>
                                                        LauncherService
                                                            .openWhatsApp(
                                                      context,
                                                      r.whatsappMessage,
                                                    ),
                                                    icon: const Icon(
                                                      Icons.chat_rounded,
                                                      size: 18,
                                                      color: AppTheme
                                                          .whatsappGreen,
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  if (isTerminal)
                                                    const Text(
                                                      'Completed (locked)',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            AppTheme.inkSubtle,
                                                      ),
                                                    )
                                                  else
                                                    DropdownButton<
                                                        RequestStatus>(
                                                      value: r.status,
                                                      underline:
                                                          const SizedBox(),
                                                      items: (r.status ==
                                                                  RequestStatus
                                                                      .cancelled
                                                              ? [
                                                                  RequestStatus
                                                                      .cancelled,
                                                                  RequestStatus
                                                                      .newRequest,
                                                                ]
                                                              : RequestStatus
                                                                  .values)
                                                          .map(
                                                            (s) =>
                                                                DropdownMenuItem(
                                                              value: s,
                                                              child: Text(
                                                                s.label,
                                                              ),
                                                            ),
                                                          )
                                                          .toList(),
                                                      onChanged: (next) {
                                                        if (next == null ||
                                                            next == r.status) {
                                                          return;
                                                        }
                                                        widget.state
                                                            .updateRequestStatus(
                                                          r.id,
                                                          next,
                                                        );
                                                      },
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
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
        );
      },
    );
  }
}

class _KpiBox extends StatelessWidget {
  final String label;
  final String value;
  const _KpiBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
