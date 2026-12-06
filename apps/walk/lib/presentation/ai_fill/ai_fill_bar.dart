import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../domain/ai_fill/ai_fill_draft.dart';
import '../../domain/ai_fill/ai_fill_form.dart';
import '../../domain/ai_fill/ai_filler.dart';
import '../../domain/chat/chat_vendor.dart';
import '../chat/widget/chat_vendor_icon.dart';

/// 작성 화면 안 "AI로 채우기" 입력 한 줄. 짧게 적고 보내면 [form] 으로 채운 초안을 [onFilled] 로 넘긴다 —
/// 화면이 폼에 넣고, 저장은 사람이 누른다.
///
/// 키 · 연결이 없거나 꺼 두었으면 그리지 않는다. 동의가 없으면 처음 보낼 때 한 번 묻고, '안 함' 이면 끄고
/// 숨긴다(물어보기 설정에서 다시 켠다). 실패 · 오프라인 · 시간 초과 · 거절이면 오류 없이 [onFallback] 에
/// 적은 글을 넘긴다 — 화면은 그 글을 제목 같은 칸에 넣어 직접 입력으로 이어 간다.
class AiFillBar<D extends AiFillDraft> extends StatefulWidget {
  const AiFillBar({
    required this.form,
    required this.onFilled,
    required this.onFallback,
    this.hintText,
    this.filler,
    super.key,
  });

  final AiFillForm<D> form;
  final ValueChanged<D> onFilled;
  final ValueChanged<String> onFallback;

  /// 입력 칸 안내. null 이면 공통 문구.
  final String? hintText;

  /// null 이면 DI 의 것.
  final AiFiller? filler;

  @override
  State<AiFillBar<D>> createState() => _AiFillBarState<D>();
}

class _AiFillBarState<D extends AiFillDraft> extends State<AiFillBar<D>> {
  late final AiFiller _filler = widget.filler ?? getIt<AiFiller>();
  final _controller = TextEditingController();

  /// null 이면 아직 모른다 — 그리지 않는다.
  AiFillAvailability? _availability;

  /// 보내는 중(동의를 묻는 동안 포함) — 거듭 보내지 않게.
  bool _sending = false;

  /// 모델을 기다리는 중 — 칸을 잠그고 돌림표를 보인다(동의를 묻는 동안은 아니다).
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
    unawaited(_readAvailability());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _readAvailability() async {
    final availability = await _filler.availability();
    if (mounted) setState(() => _availability = availability);
  }

  bool get _canSend => !_sending && _controller.text.trim().isNotEmpty;

  Future<void> _send() async {
    if (!_canSend) return;
    final text = _controller.text.trim();
    _sending = true;
    try {
      if (await _filler.availability() case AiFillConsentNeeded(
        :final vendor,
      )) {
        if (!mounted) return;
        final ok = await _askConsent(vendor);
        if (!mounted) return;
        if (!ok) {
          await _filler.decline();
          if (!mounted) return;
          setState(
            () => _availability = const AiFillAvailability.unavailable(),
          );
          widget.onFallback(text);
          return;
        }
        await _filler.consent(vendor);
      }
      if (!mounted) return;
      setState(() => _busy = true);
      final result = await _filler.fill(widget.form, text);
      if (!mounted) return;
      _controller.clear();
      switch (result) {
        case AiFillDone(:final draft):
          widget.onFilled(draft);
        case AiFillFailed():
          widget.onFallback(text);
      }
    } finally {
      _sending = false;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _askConsent(ChatVendor vendor) {
    final l10n = AppLocalizations.of(context);
    return AppConfirmDialog.show(
      context,
      title: l10n.walkAiFillConsentTitle,
      content: l10n.walkAiFillConsentNotice(chatVendorName(l10n, vendor)),
      confirmLabel: l10n.walkAiFillConsentAccept,
      cancelLabel: l10n.walkAiFillConsentDecline,
      isDestructive: false,
      scrollable: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_availability case null || AiFillUnavailable()) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('ai-fill-input'),
              controller: _controller,
              enabled: !_busy,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.send,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.auto_awesome_outlined),
                hintText: _busy
                    ? l10n.walkAiFillWorking
                    : widget.hintText ?? l10n.walkAiFillHint,
              ),
              onSubmitted: (_) => unawaited(_send()),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
              child: SizedBox.square(
                dimension: AppSpacing.lg,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              key: const Key('ai-fill-send'),
              icon: const Icon(Icons.send_outlined),
              tooltip: l10n.walkAiFillSend,
              onPressed: _canSend ? () => unawaited(_send()) : null,
            ),
        ],
      ),
    );
  }
}
