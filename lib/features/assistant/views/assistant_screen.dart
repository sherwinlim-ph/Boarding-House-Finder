import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/features/assistant/models/chat_message.dart';
import 'package:boarding_house_finder/features/assistant/view_models/assistant_view_model.dart';
import 'package:boarding_house_finder/features/listings/view_models/listings_view_model.dart';

/// Gemini-powered StayFinder AI Assistant chat screen.
/// Student bubbles are green; AI responses are light gray.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _inputController.clear();
    final listingsVm = context.read<ListingsViewModel>();
    final assistantVm = context.read<AssistantViewModel>();

    await assistantVm.sendMessage(
      text: trimmed,
      activeListings: listingsVm.filteredListings,
      activeLocation: listingsVm.locationLabel,
    );

    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: AppSpacing.motionNormal,
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final assistantVm = context.watch<AssistantViewModel>();
    final listingsVm = context.watch<ListingsViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI Assistant', style: AppTypography.subheading),
            Text(
              'Powered by Gemini • ${listingsVm.filteredListings.length} live stays loaded',
              style: AppTypography.caption.copyWith(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed: assistantVm.messages.length > 1
                ? assistantVm.clearChat
                : null,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!assistantVm.hasApiKey)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              color: AppColors.warningSoft,
              child: Row(
                children: [
                  const Icon(
                    Icons.key_outlined,
                    size: AppSpacing.iconMd,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Add GEMINI_API_KEY in .env and run with --dart-define-from-file=.env to activate live Gemini answers.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.mainText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount:
                  assistantVm.messages.length + (assistantVm.isSending ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (index == assistantVm.messages.length) {
                  return const _TypingBubble();
                }
                final message = assistantVm.messages[index];
                return _ChatBubble(message: message);
              },
            ),
          ),
          // Quick suggestion chips
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: AssistantViewModel.quickPrompts.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final prompt = AssistantViewModel.quickPrompts[index];
                return ActionChip(
                  label: Text(
                    prompt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: assistantVm.isSending ? null : () => _send(prompt),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Input bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceWhite,
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      enabled: !assistantVm.isSending,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      style: AppTypography.body,
                      decoration: const InputDecoration(
                        hintText: 'Ask about budget, rooms, or near your school...',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Semantics(
                    button: true,
                    label: 'Send message',
                    child: Material(
                      color: assistantVm.isSending
                          ? AppColors.subtleSurface
                          : AppColors.primaryGreen,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.buttonRadius,
                      ),
                      child: InkWell(
                        onTap: assistantVm.isSending
                            ? null
                            : () => _send(_inputController.text),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.buttonRadius,
                        ),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.send_rounded,
                            size: AppSpacing.iconMd,
                            color: assistantVm.isSending
                                ? AppColors.disabledText
                                : AppColors.surfaceWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final bgColor = message.isError
        ? AppColors.errorSoft
        : isUser
        ? AppColors.primaryGreen
        : AppColors.subtleSurface;
    final textColor = message.isError
        ? AppColors.error
        : isUser
        ? AppColors.surfaceWhite
        : AppColors.mainText;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppSpacing.cardRadius),
              topRight: const Radius.circular(AppSpacing.cardRadius),
              bottomLeft: Radius.circular(isUser ? AppSpacing.cardRadius : 4),
              bottomRight: Radius.circular(isUser ? 4 : AppSpacing.cardRadius),
            ),
            border: message.isError
                ? Border.all(color: AppColors.error)
                : null,
          ),
          child: SelectableText(
            message.text,
            style: AppTypography.body.copyWith(
              fontSize: 15,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.subtleSurface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('Thinking...', style: AppTypography.caption),
          ],
        ),
      ),
    );
  }
}
