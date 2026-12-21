import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/features/auth/presentation/auth_provider.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';

/// Accessible sign-in card with validation, loading indicator, and offline retry.
class AuthGateCard extends ConsumerStatefulWidget {
  const AuthGateCard({super.key, this.onSignedIn});

  final VoidCallback? onSignedIn;

  @override
  ConsumerState<AuthGateCard> createState() => _AuthGateCardState();
}

class _AuthGateCardState extends ConsumerState<AuthGateCard> {
  final _emailController = TextEditingController(text: 'student@example.com');
  final _nameController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _nameFocusNode = FocusNode();
  String? _validationError;

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _emailFocusNode.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final settings = ref.read(appSettingsProvider);
    final strings = AppStrings(settings.language);
    final email = _emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _validationError = strings.emailRequiredError;
      });
      _emailFocusNode.requestFocus();
      return;
    }

    setState(() {
      _validationError = null;
    });

    final ok = await ref
        .read(authProvider.notifier)
        .signInDev(email: email, displayName: _nameController.text);
    if (ok && mounted) {
      widget.onSignedIn?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final authState = ref.watch(authProvider);
    final strings = AppStrings(settings.language);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.lock_open_rounded,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        strings.signInTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  strings.signInSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                Semantics(
                  textField: true,
                  label: strings.emailLabel,
                  child: TextField(
                    controller: _emailController,
                    focusNode: _emailFocusNode,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _nameFocusNode.requestFocus(),
                    decoration: InputDecoration(
                      labelText: strings.emailLabel,
                      hintText: strings.emailHint,
                      errorText: _validationError,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  textField: true,
                  label: strings.displayNameLabel,
                  child: TextField(
                    controller: _nameController,
                    focusNode: _nameFocusNode,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: strings.displayNameLabel,
                      hintText: strings.displayNameHint,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                  ),
                ),
                if (authState.errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            authState.isOffline
                                ? Icons.wifi_off_rounded
                                : Icons.error_outline_rounded,
                            color: colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              authState.isOffline
                                  ? '${strings.offlineBannerTitle}: ${authState.errorMessage}'
                                  : authState.errorMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: authState.isLoading ? null : _submit,
                            child: Text(strings.retryButtonLabel),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Semantics(
                  button: true,
                  label: strings.signInButton,
                  child: SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: authState.isLoading ? null : _submit,
                      icon: authState.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.login_rounded),
                      label: Text(
                        authState.isLoading
                            ? strings.signingInLabel
                            : strings.signInButton,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
