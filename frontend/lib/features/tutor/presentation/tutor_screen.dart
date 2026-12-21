import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/features/auth/presentation/auth_provider.dart';
import 'package:students_own_ai/features/auth/presentation/widgets/auth_gate_card.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';
import 'package:students_own_ai/features/tutor/domain/tutor_models.dart';
import 'package:students_own_ai/features/tutor/presentation/tutor_draft_provider.dart';
import 'package:students_own_ai/features/tutor/presentation/tutor_provider.dart';
import 'package:students_own_ai/shared/widgets/empty_state_card.dart';

/// Authenticated, database-backed, streaming AI Study Tutor screen.
class TutorScreen extends ConsumerStatefulWidget {
  const TutorScreen({super.key});

  @override
  ConsumerState<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends ConsumerState<TutorScreen> {
  final _messageController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageFocusNode = FocusNode();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncDraftAndLoad();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _subjectController.dispose();
    _messageFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _syncDraftAndLoad() {
    final draft = ref.read(tutorDraftProvider);
    if (draft.isNotEmpty && _messageController.text.isEmpty) {
      _messageController.text = draft;
    }
    final authState = ref.read(authProvider);
    if (authState.isAuthenticated) {
      ref.read(tutorProvider.notifier).loadConversations();
    }
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    ref.read(tutorDraftProvider.notifier).clear();
    _messageController.clear();
    _messageFocusNode.requestFocus();
    await ref.read(tutorProvider.notifier).sendQuestion(text);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openConversationsSheet(AppStrings strings) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Consumer(
          builder: (context, sheetRef, _) {
            final tutorState = sheetRef.watch(tutorProvider);
            return SafeArea(
              child: SizedBox(
                height: 420,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            strings.conversationsTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: () {
                              sheetRef
                                  .read(tutorProvider.notifier)
                                  .startNewConversation();
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.add_rounded),
                            label: Text(strings.newChatButton),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: _ConversationList(
                        strings: strings,
                        tutorState: tutorState,
                        onSelect: (id) {
                          sheetRef
                              .read(tutorProvider.notifier)
                              .selectConversation(id);
                          Navigator.of(context).pop();
                        },
                        onDelete: (id) {
                          sheetRef
                              .read(tutorProvider.notifier)
                              .deleteConversation(id);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final authState = ref.watch(authProvider);
    final tutorState = ref.watch(tutorProvider);
    final draftQuestion = ref.watch(tutorDraftProvider);
    final strings = AppStrings(settings.language);

    if (draftQuestion.isNotEmpty && _messageController.text.isEmpty) {
      _messageController.text = draftQuestion;
    }

    if (!authState.isAuthenticated) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: AuthGateCard(
          onSignedIn: () {
            ref.read(tutorProvider.notifier).loadConversations();
          },
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final showSidebar = constraints.maxWidth >= 880;
        final mainColumn = _buildMainChatColumn(
          context,
          strings: strings,
          tutorState: tutorState,
          showHistoryButton: !showSidebar,
        );

        if (!showSidebar) {
          return mainColumn;
        }

        return Row(
          children: [
            SizedBox(
              width: 280,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.conversationsTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: strings.newChatButton,
                          child: IconButton.filledTonal(
                            onPressed: () {
                              ref
                                  .read(tutorProvider.notifier)
                                  .startNewConversation();
                              _messageFocusNode.requestFocus();
                            },
                            tooltip: strings.newChatButton,
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: _ConversationList(
                      strings: strings,
                      tutorState: tutorState,
                      onSelect: (id) {
                        ref.read(tutorProvider.notifier).selectConversation(id);
                      },
                      onDelete: (id) {
                        ref.read(tutorProvider.notifier).deleteConversation(id);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: mainColumn),
          ],
        );
      },
    );
  }

  Widget _buildMainChatColumn(
    BuildContext context, {
    required AppStrings strings,
    required TutorState tutorState,
    required bool showHistoryButton,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school_rounded, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        strings.tutorTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (showHistoryButton)
                        Semantics(
                          button: true,
                          label: strings.conversationsTitle,
                          child: OutlinedButton.icon(
                            onPressed: () => _openConversationsSheet(strings),
                            icon: const Icon(Icons.history_rounded),
                            label: Text(strings.conversationsTitle),
                          ),
                        ),
                      Semantics(
                        button: true,
                        label: strings.newChatButton,
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            ref
                                .read(tutorProvider.notifier)
                                .startNewConversation();
                            _messageFocusNode.requestFocus();
                          },
                          icon: const Icon(Icons.add_comment_outlined),
                          label: Text(strings.newChatButton),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 220,
                    child: Semantics(
                      textField: true,
                      label: strings.subjectLabel,
                      child: TextField(
                        controller: _subjectController,
                        onChanged: (val) =>
                            ref.read(tutorProvider.notifier).setSubject(val),
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: strings.subjectLabel,
                          hintText: strings.subjectHint,
                        ),
                      ),
                    ),
                  ),
                  DropdownMenu<ExplanationDifficulty>(
                    key: ValueKey(strings.language),
                    initialSelection: tutorState.difficulty,
                    label: Text(strings.difficultyLabel),
                    dropdownMenuEntries: ExplanationDifficulty.values
                        .map(
                          (diff) => DropdownMenuEntry<ExplanationDifficulty>(
                            value: diff,
                            label: strings.difficultyName(diff),
                          ),
                        )
                        .toList(),
                    onSelected: (diff) {
                      if (diff != null) {
                        ref.read(tutorProvider.notifier).setDifficulty(diff);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (tutorState.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Material(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            tutorState.isOffline
                                ? Icons.wifi_off_rounded
                                : Icons.error_outline_rounded,
                            color: colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tutorState.isOffline
                                  ? '${strings.offlineBannerTitle}: ${strings.offlineBannerBody}'
                                  : tutorState.errorMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              ref
                                  .read(tutorProvider.notifier)
                                  .retryLastAction();
                            },
                            child: Text(strings.retryButtonLabel),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: tutorState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : (tutorState.messages.isEmpty && !tutorState.isStreaming)
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: EmptyStateCard(
                          icon: Icons.auto_awesome_outlined,
                          title: strings.tutorEmptyPromptTitle,
                          message: strings.tutorEmptyPromptBody,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount:
                          tutorState.messages.length +
                          (tutorState.isStreaming ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index < tutorState.messages.length) {
                          return _MessageBubble(
                            message: tutorState.messages[index],
                            strings: strings,
                          );
                        }
                        return _StreamingBubble(
                          text: tutorState.streamingReply,
                          strings: strings,
                        );
                      },
                    ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Semantics(
                      textField: true,
                      label: strings.messageInputHint,
                      child: TextField(
                        controller: _messageController,
                        focusNode: _messageFocusNode,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: strings.messageInputHint,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (tutorState.isStreaming)
                    Semantics(
                      button: true,
                      label: strings.stopButtonLabel,
                      child: SizedBox(
                        height: 48,
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            ref.read(tutorProvider.notifier).cancelStream();
                          },
                          icon: const Icon(Icons.stop_rounded),
                          label: Text(strings.stopButtonLabel),
                        ),
                      ),
                    )
                  else
                    Semantics(
                      button: true,
                      label: strings.sendButtonLabel,
                      child: SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: _send,
                          icon: const Icon(Icons.send_rounded),
                          label: Text(strings.sendButtonLabel),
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
}

class _ConversationList extends StatelessWidget {
  const _ConversationList({
    required this.strings,
    required this.tutorState,
    required this.onSelect,
    required this.onDelete,
  });

  final AppStrings strings;
  final TutorState tutorState;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    if (tutorState.conversations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          strings.noConversationsTitle,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
    }

    return ListView.builder(
      itemCount: tutorState.conversations.length,
      itemBuilder: (context, index) {
        final conv = tutorState.conversations[index];
        final isSelected = conv.id == tutorState.activeConversationId;
        return ListTile(
          selected: isSelected,
          minTileHeight: 48,
          title: Text(conv.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: conv.subject != null && conv.subject!.isNotEmpty
              ? Text(
                  conv.subject!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          onTap: () => onSelect(conv.id),
          trailing: Semantics(
            button: true,
            label: strings.deleteConversationTooltip,
            child: IconButton(
              onPressed: () => onDelete(conv.id),
              tooltip: strings.deleteConversationTooltip,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.strings});

  final TutorMessage message;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isUser
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: isUser
                ? null
                : Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                message.content,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
              if (message.citations.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  strings.referencesLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                ...message.citations.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      c.pageNumber != null
                          ? '• ${c.sourceTitle} (p. ${c.pageNumber})'
                          : '• ${c.sourceTitle}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StreamingBubble extends StatelessWidget {
  const _StreamingBubble({required this.text, required this.strings});

  final String text;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    strings.streamingStatusLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
              if (text.isNotEmpty) ...[
                const SizedBox(height: 8),
                SelectableText(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
