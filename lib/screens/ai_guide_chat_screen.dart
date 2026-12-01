import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../services/astraveda_api.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/bottom_nav_dock.dart';
import '../widgets/glass_chip.dart';
import '../widgets/icon_circle_button.dart';

class AiGuideChatScreen extends StatefulWidget {
  const AiGuideChatScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<AiGuideChatScreen> createState() => _AiGuideChatScreenState();
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
    this.showGuideLabel = false,
    this.insightChip,
  });

  final String text;
  final bool isUser;
  final String time;
  final bool showGuideLabel;
  final String? insightChip;
}

class _AiGuideChatScreenState extends State<AiGuideChatScreen> {
  final inputController = TextEditingController();
  final scrollController = ScrollController();
  final api = AstraVedaApi();
  bool sending = false;

  final messages = <_ChatMessage>[
    const _ChatMessage(
      text:
          'Welcome. Ask about career, relationships, timing, or your current cosmic cycle — I will answer with your active tradition in mind.',
      isUser: false,
      time: 'Now',
      showGuideLabel: true,
    ),
  ];

  static const quickPrompts = [
    'Career & Purpose',
    'Relationship Harmony',
    'Current Cycle Guidance',
  ];

  @override
  void dispose() {
    inputController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? override]) async {
    final text = (override ?? inputController.text).trim();
    if (text.isEmpty || sending) return;
    setState(() {
      sending = true;
      messages.add(_ChatMessage(text: text, isUser: true, time: 'Just now'));
      inputController.clear();
    });
    _scrollToEnd();

    try {
      final history = messages
          .map(
            (m) => <String, String>{
              'role': m.isUser ? 'user' : 'assistant',
              'content': m.text,
            },
          )
          .toList();
      final prior = history.length > 1
          ? history.sublist(0, history.length - 1)
          : <Map<String, String>>[];

      final result = await api.chatGuide(
        message: text,
        profileId: session.profileId,
        history: prior,
        profile: session.profilePayload,
      );

      final reply = (result['reply'] ??
              result['message'] ??
              'I could not form a reply right now.')
          .toString();
      final chip = result['insightChip']?.toString();
      if (!mounted) return;
      setState(() {
        messages.add(
          _ChatMessage(
            text: reply,
            isUser: false,
            time: 'Just now',
            showGuideLabel: true,
            insightChip: (chip != null && chip.isNotEmpty && chip != 'null')
                ? chip
                : null,
          ),
        );
      });
      _scrollToEnd();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        messages.add(
          _ChatMessage(
            text: e.statusCode == 401
                ? 'Please sign in again to use the AI Guide.'
                : 'Guide unavailable: ${e.message}',
            isUser: false,
            time: 'Just now',
            showGuideLabel: true,
          ),
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        messages.add(
          const _ChatMessage(
            text:
                'Could not reach AI Guide. Check your connection and try again.',
            isUser: false,
            time: 'Just now',
            showGuideLabel: true,
          ),
        );
      });
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                12,
                AppSpacing.pageMargin,
                8,
              ),
              child: Row(
                children: [
                  if (!widget.embedded)
                    IconCircleButton(
                      icon: Icons.arrow_back,
                      size: 36,
                      tooltip: 'Back to Home',
                      onPressed: () => Navigator.of(context).maybePop(),
                    )
                  else
                    const SizedBox(width: 36),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: GlassChip(
                      label: 'AI Tradition Guide • Synced with Your Profile',
                      leadingDot: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(width: 36),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                  vertical: 8,
                ),
                itemCount: messages.length + (sending ? 1 : 0),
                itemBuilder: (context, index) {
                  if (sending && index == messages.length) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Guide is thinking…',
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ),
                    );
                  }
                  final m = messages[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Align(
                      alignment:
                          m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.85,
                        ),
                        child: Column(
                          crossAxisAlignment: m.isUser
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(m.isUser ? 12 : 16),
                              decoration: BoxDecoration(
                                color: m.isUser
                                    ? AppColors.surfaceMuted
                                    : AppColors.surfaceCard,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(20),
                                  topRight: const Radius.circular(20),
                                  bottomLeft: Radius.circular(m.isUser ? 20 : 4),
                                  bottomRight:
                                      Radius.circular(m.isUser ? 4 : 20),
                                ),
                                border: m.isUser
                                    ? null
                                    : Border.all(color: AppColors.outline),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (m.showGuideLabel) ...[
                                    Text(
                                      'AllAstrologyAI Guide • ${session.tradition}',
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  Text(m.text, style: AppTypography.bodyMd),
                                  if (m.insightChip != null) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryTint
                                            .withValues(alpha: 0.7),
                                        borderRadius:
                                            BorderRadius.circular(AppRadii.lg),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.schedule,
                                            size: 16,
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              m.insightChip!,
                                              style: AppTypography.labelMd
                                                  .copyWith(
                                                color:
                                                    AppColors.onPrimaryContainer,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.time,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSurfaceMuted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              color: AppColors.surface,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                8,
                AppSpacing.pageMargin,
                widget.embedded ? kBottomNavContentInset : 12,
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: quickPrompts.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final prompt = quickPrompts[index];
                        return GestureDetector(
                          onTap: sending
                              ? null
                              : () => _send(prompt),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.outline),
                            ),
                            child: Text(prompt, style: AppTypography.labelMd),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 6,
                      top: 6,
                      bottom: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: inputController,
                            enabled: !sending,
                            style: AppTypography.bodyMd,
                            decoration: InputDecoration(
                              hintText: 'Ask your tradition guide...',
                              hintStyle: AppTypography.bodyMd.copyWith(
                                color: AppColors.onSurfaceMuted
                                    .withValues(alpha: 0.7),
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                        Material(
                          color: AppColors.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: sending ? null : () => _send(),
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: sending
                                  ? const Padding(
                                      padding: EdgeInsets.all(10),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.onPrimary,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.arrow_upward,
                                      color: AppColors.onPrimary,
                                      size: 20,
                                    ),
                            ),
                          ),
                        ),
                      ],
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
