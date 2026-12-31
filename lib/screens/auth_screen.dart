import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

/// Welcome sign-in screen supporting:
/// - Phone Number OTP (+91 default)
/// - Google Sign-In
/// - Skip for now (creates an anonymous Firebase UID saved in Firestore)
class AuthScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback? onDone;
  final bool allowCancel;

  const AuthScreen({
    super.key,
    required this.state,
    this.onDone,
    this.allowCancel = false,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final ok = await widget.state.sendPhoneOtp(_phoneCtrl.text);
    if (ok && mounted && widget.state.isSignedIn) {
      widget.onDone?.call();
    }
  }

  Future<void> _verifyOtp() async {
    final ok = await widget.state.verifyPhoneOtp(
      _otpCtrl.text,
      nameHint: _nameCtrl.text,
    );
    if (ok && mounted) {
      widget.onDone?.call();
    }
  }

  Future<void> _googleSignIn() async {
    final ok = await widget.state.signInWithGoogle();
    if (ok && mounted) {
      widget.onDone?.call();
    }
  }

  Future<void> _skipAsGuest() async {
    final ok = await widget.state.continueAsGuest();
    if (ok && mounted) {
      widget.onDone?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      appBar: widget.allowCancel
          ? AppBar(title: const Text('Sign In'))
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListenableBuilder(
                listenable: widget.state,
                builder: (context, _) {
                  final busy = widget.state.authBusy;
                  final error = widget.state.authError;
                  final otpSession = widget.state.activeOtpSession;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: BrandCrest(size: 56)),
                          const SizedBox(height: 14),
                          const Text(
                            HotelConstants.name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.ink,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Sign in to save your name, preferences & enquiries',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 22),

                          if (error != null && error.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.nonVegRedSoft,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusSm),
                                border: Border.all(
                                  color: AppTheme.nonVegRed
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      size: 18, color: AppTheme.nonVegRed),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      error,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppTheme.nonVegRed,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // Phone OTP flow
                          if (otpSession == null) ...[
                            TextField(
                              controller: _nameCtrl,
                              enabled: !busy,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Your Name (optional)',
                                hintText: 'e.g. Rajesh Patil',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _phoneCtrl,
                              enabled: !busy,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Mobile Number',
                                hintText: '98505 10610',
                                prefixText: '+91 ',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: busy ? null : _sendOtp,
                              icon: busy
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.sms_outlined, size: 18),
                              label: const Text('Send OTP'),
                            ),
                          ] else ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.goldSoft,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusSm),
                              ),
                              child: Text(
                                'OTP sent to ${otpSession.phoneNumber}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _otpCtrl,
                              enabled: !busy,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              decoration: const InputDecoration(
                                labelText: '6-digit OTP',
                                hintText: '123456',
                                prefixIcon: Icon(Icons.lock_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: busy ? null : _verifyOtp,
                              child: busy
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Verify & Continue'),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: busy
                                      ? null
                                      : () {
                                          _otpCtrl.clear();
                                          widget.state.resetOtpSession();
                                        },
                                  child: const Text('Change Number'),
                                ),
                                TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => widget.state.sendPhoneOtp(
                                            _phoneCtrl.text,
                                            resendToken: otpSession.resendToken,
                                          ),
                                  child: const Text('Resend OTP'),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 16),
                          const Row(
                            children: [
                              Expanded(child: Divider()),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'OR',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.inkSubtle,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 16),

                          OutlinedButton.icon(
                            onPressed: busy ? null : _googleSignIn,
                            icon: const Icon(Icons.g_mobiledata_rounded,
                                size: 24, color: AppTheme.gold),
                            label: const Text('Continue with Google'),
                          ),
                          const SizedBox(height: 10),

                          TextButton(
                            onPressed: busy ? null : _skipAsGuest,
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.inkMuted,
                            ),
                            child: const Text('Skip for now (Continue as Guest)'),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Skipping still assigns you a private Guest ID so your enquiries and preferences can be saved.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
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
            ),
          ),
        ),
      ),
    );
  }
}
