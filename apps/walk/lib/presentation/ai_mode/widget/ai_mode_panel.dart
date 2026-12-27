import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/ai_action/speech_input.dart';
import '../../ai_fill/ai_fill_openers.dart';
import '../../chat/widget/chat_failure_text.dart';
import '../../chat/widget/chat_vendor_icon.dart';
import '../cubit/ai_mode_cubit.dart';
import '../cubit/ai_mode_state.dart';
import 'ai_mode_card_view.dart';

/// AI 모드 입력 줄(스펙 2026-12-18 §3). 화면 아래에 붙어 지금 화면을 가리지 않고, 위로 끌면(손잡이를
/// 누르면) 지난 질문까지 펼친다.
///
/// 모달이 아니다 — 뒤의 화면은 그대로 보이고 AI 가 바꾼 것이 그 자리에서 갱신된다.
class AiModePanel extends StatefulWidget {
  const AiModePanel({
    required this.screen,
    required this.onOpenSettings,
    this.onOpenChat,
    this.speech,
    super.key,
  });

  /// [전체 화면] — 셸이 물어보기(대화 기록 · 위키 · 작업 폴더 · 첨부)를 연다. null 이면 버튼이 없다.
  final VoidCallback? onOpenChat;

  /// 말로 하기. null 이면 마이크 버튼이 없다.
  final SpeechInput? speech;

  /// 지금 보는 화면 한 줄(모델에 보낸다). 보낼 때마다 읽는다.
  final String Function() screen;

  /// 키가 없을 때 [연결하기] — 셸이 물어보기 설정을 연다.
  final VoidCallback onOpenSettings;

  @override
  State<AiModePanel> createState() => _AiModePanelState();
}

class _AiModePanelState extends State<AiModePanel> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();

  /// 듣는 중인가.
  bool _listening = false;

  /// 말로 하기를 시작하지 못했다(권한 거절 · 인식기 없음) — 입력 줄 아래 한 줄로 알린다.
  bool _speechFailed = false;

  /// 듣기를 시작하기 전 입력 칸의 글 — 알아들은 말을 그 뒤에 붙인다.
  String _beforeSpeech = '';

  Future<void> _toggleSpeech() async {
    final speech = widget.speech;
    if (speech == null) return;
    if (_listening) {
      await speech.stop();
      return;
    }
    _beforeSpeech = _input.text.trim();
    setState(() {
      _listening = true;
      _speechFailed = false;
    });
    final started = await speech.start(
      onWords: (words, _) {
        if (!mounted) return;
        final spoken = _beforeSpeech.isEmpty ? words : '$_beforeSpeech $words';
        // 칸에 직접 넣는 값은 maxLength 를 거치지 않는다.
        final text = spoken.characters
            .take(AiModeCubit.maxQuestionLength)
            .toString();
        _input.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      },
      onEnd: () {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!started && mounted) {
      setState(() {
        _listening = false;
        _speechFailed = true;
      });
    }
  }

  @override
  void dispose() {
    if (_listening) unawaited(widget.speech?.stop());
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(AiModeCubit cubit) {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    if (_listening) unawaited(widget.speech?.stop());
    cubit.send(text, screen: widget.screen());
    _input.clear();
  }

  /// 새 글 · 카드가 오면 맨 아래로.
  void _followBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _openForm(BuildContext context, AiModeState state) async {
    final draft = state.formRequest;
    if (draft == null) return;
    context.read<AiModeCubit>().consumeFormRequest();
    // 사용자가 "화면 열어 줘 · 내가 쓸게" 라고 했을 때 — 작성 화면이 위에 얹혀 사람이 직접 고친다.
    await aiFillOpenerOf(draft)?.open(context, draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final height = MediaQuery.sizeOf(context).height;
    return BlocConsumer<AiModeCubit, AiModeState>(
      listener: (context, state) {
        if (state.formRequest != null) unawaited(_openForm(context, state));
        _followBottom();
      },
      builder: (context, state) {
        final cubit = context.read<AiModeCubit>();
        final turns = state.expanded ? state.turns : [?state.turns.lastOrNull];
        return Material(
          shape: appSheetShape,
          color: scheme.surfaceContainerLow,
          elevation: 3,
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    button: true,
                    label: state.expanded
                        ? l10n.walkAiModeCollapse
                        : l10n.walkAiModeExpand,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: state.turns.length > 1
                          ? cubit.toggleExpanded
                          : null,
                      onVerticalDragEnd: (d) {
                        final v = d.primaryVelocity ?? 0;
                        if (v < 0 &&
                            !state.expanded &&
                            state.turns.length > 1) {
                          cubit.toggleExpanded();
                        } else if (v > 0 && state.expanded) {
                          cubit.toggleExpanded();
                        }
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: AppSheetHandle(),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_outlined, color: scheme.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.walkAiModeTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      // ＋ 로 열었으면 지금까지의 작성 화면으로 — 단순하거나 직접 고치고 싶을 때.
                      if (state.entry != null)
                        AppButton.text(
                          label: l10n.walkAiModeDirect,
                          onPressed: () => unawaited(cubit.writeDirectly()),
                          compact: true,
                        ),
                      if (widget.onOpenChat case final open?)
                        IconButton(
                          tooltip: l10n.walkAiModeOpenChat,
                          icon: const Icon(Icons.open_in_full),
                          onPressed: open,
                        ),
                      IconButton(
                        tooltip: l10n.walkAiModeClose,
                        icon: const Icon(Icons.close),
                        onPressed: () => unawaited(cubit.dismiss()),
                      ),
                    ],
                  ),
                  switch (state.access) {
                    AiModeAccess.checking => const SizedBox(
                      height: 72,
                      child: AppLoading(delayed: true),
                    ),
                    AiModeAccess.noKey => AppBanner(
                      tone: AppBannerTone.info,
                      message: l10n.walkAiModeNoKey,
                      actionLabel: l10n.walkAiModeConnect,
                      onAction: widget.onOpenSettings,
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    ),
                    AiModeAccess.needsConsent => _Consent(
                      vendorName: state.vendor == null
                          ? ''
                          : chatVendorName(l10n, state.vendor!),
                      onAccept: () => unawaited(cubit.consent()),
                    ),
                    AiModeAccess.ready => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (turns.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Text(
                              switch (state.entry) {
                                null => l10n.walkAiModeExamples,
                                final entry => l10n.walkAiModeEntryExample(
                                  entry.name,
                                ),
                              },
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        else
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: height * (state.expanded ? 0.6 : 0.4),
                            ),
                            child: ListView(
                              controller: _scroll,
                              shrinkWrap: true,
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              children: [
                                for (final turn in turns)
                                  _TurnView(turn: turn, cubit: cubit),
                              ],
                            ),
                          ),
                        _InputRow(
                          controller: _input,
                          focus: _focus,
                          running: state.running,
                          hint: state.turns.isEmpty
                              ? l10n.walkAiModeHint
                              : l10n.walkAiModeFollowUpHint,
                          onSend: () => _send(cubit),
                          onStop: cubit.stop,
                          listening: _listening,
                          onSpeech: widget.speech == null
                              ? null
                              : () => unawaited(_toggleSpeech()),
                        ),
                        if (_listening || _speechFailed)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              _listening
                                  ? l10n.walkAiModeListening
                                  : l10n.walkAiModeSpeechUnavailable,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: _listening
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  },
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Consent extends StatelessWidget {
  const _Consent({required this.vendorName, required this.onAccept});

  final String vendorName;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.walkAiModeConsent(vendorName),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppButton.primary(
            label: l10n.walkAiModeConsentAccept,
            onPressed: onAccept,
            compact: true,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

class _TurnView extends StatelessWidget {
  const _TurnView({required this.turn, required this.cubit});

  final AiModeTurn turn;
  final AiModeCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 300),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: AppRadius.lgAll,
              ),
              child: Text(
                turn.question,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (turn.answer.isNotEmpty)
            Text(turn.answer.trim(), style: theme.textTheme.bodyMedium)
          else if (turn.running)
            Row(
              children: [
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.walkAiModeWorking,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          if (turn.failure case final failure?)
            AppBanner(
              tone: AppBannerTone.error,
              message: chatFailureText(l10n, failure, detail: turn.detail),
              margin: const EdgeInsets.only(top: AppSpacing.sm),
            ),
          for (final card in turn.cards) ...[
            const SizedBox(height: AppSpacing.sm),
            AiModeCardView(
              card: card,
              onUndo: () => unawaited(cubit.undo(card.callId)),
              onConfirm: (approved) => cubit.confirm(card.callId, approved),
            ),
          ],
        ],
      ),
    );
  }
}

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.controller,
    required this.focus,
    required this.running,
    required this.hint,
    required this.onSend,
    required this.onStop,
    required this.listening,
    required this.onSpeech,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool running;
  final String hint;
  final VoidCallback onSend;
  final VoidCallback onStop;

  /// 말로 하기 — 듣는 중인가, 누르면 시작 · 멈춤. [onSpeech] 가 null 이면 마이크가 없다.
  final bool listening;
  final VoidCallback? onSpeech;

  /// 글자 수는 상한의 90% 부터만 보인다 — 짧게 쓸 때는 줄이 높아지지 않는다.
  static Widget? _counter(
    BuildContext context, {
    required int currentLength,
    required int? maxLength,
    required bool isFocused,
  }) {
    if (maxLength == null || currentLength < maxLength * 0.9) return null;
    final theme = Theme.of(context);
    return Text(
      '$currentLength/$maxLength',
      style: theme.textTheme.bodySmall?.copyWith(
        color: currentLength >= maxLength
            ? theme.colorScheme.error
            : theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focus,
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            // 엔터는 줄바꿈, 보내기는 옆 버튼으로만(물어보기 입력 칸과 같다).
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            maxLength: AiModeCubit.maxQuestionLength,
            buildCounter: _counter,
            decoration: InputDecoration(hintText: hint),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        if (running)
          IconButton.filledTonal(
            tooltip: l10n.walkAiModeStop,
            icon: const Icon(Icons.stop),
            onPressed: onStop,
          )
        else
          // 칸이 비었으면 마이크(말로 하기), 글이 있으면 보내기. 듣는 중엔 멈추기 마이크.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => switch ((onSpeech, listening)) {
              (final speech?, true) => IconButton.filledTonal(
                tooltip: l10n.walkAiModeStopListening,
                icon: const Icon(Icons.mic),
                onPressed: speech,
              ),
              (final speech?, false) when value.text.trim().isEmpty =>
                IconButton.filledTonal(
                  tooltip: l10n.walkAiModeSpeak,
                  icon: const Icon(Icons.mic_none_outlined),
                  onPressed: speech,
                ),
              _ => IconButton.filled(
                tooltip: l10n.walkAiModeSend,
                icon: const Icon(Icons.arrow_upward),
                onPressed: onSend,
              ),
            },
          ),
      ],
    );
  }
}
