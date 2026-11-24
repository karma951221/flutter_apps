import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import 'category_color_picker.dart';

/// 분류 만들기 · 고치기 시트 — 이름과 색.
///
/// 저장은 [onSave] 가 하고, 실패하면 쓴 것을 지닌 채 시트에 남는다.
class CategoryFormSheet extends StatefulWidget {
  const CategoryFormSheet._({
    required this.title,
    required this.name,
    required this.color,
    required this.emptyName,
    required this.onSave,
  });

  final String title;
  final String name;
  final int color;

  /// 이름을 비웠을 때의 이름(기본 분류). null 이면 비울 수 없다.
  final String? emptyName;
  final Future<bool> Function(String name, int color) onSave;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required Future<bool> Function(String name, int color) onSave,
    String name = '',
    int color = 0,
    String? emptyName,
  }) => showAppSheet<void>(
    context: context,
    builder: (_) => CategoryFormSheet._(
      title: title,
      name: name,
      color: color,
      emptyName: emptyName,
      onSave: onSave,
    ),
  );

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  late final _name = TextEditingController(text: widget.name);
  late int _color = widget.color;
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => widget.emptyName != null || _name.text.trim().isNotEmpty;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await widget.onSave(_name.text, _color);
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final emptyName = widget.emptyName;
    return AppSheetScaffold(
      title: widget.title,
      bodyPadding: AppSheetScaffold.contentPadding,
      primaryAction: AppButton.primary(
        label: l10n.walkScheduleCategorySave,
        isLoading: _saving,
        onPressed: _valid ? () => unawaited(_save()) : null,
      ),
      children: [
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const Key('category-name'),
          controller: _name,
          autofocus: true,
          maxLength: kCategoryNameMax,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.walkScheduleCategoryName,
            hintText: emptyName,
            // 이름이 빈 기본 분류도 지금 이름이 보이게.
            floatingLabelBehavior: emptyName == null
                ? null
                : FloatingLabelBehavior.always,
            errorText: _failed ? l10n.walkScheduleCategorySaveFailed : null,
            errorMaxLines: 3,
          ),
          onChanged: (_) => setState(() => _failed = false),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.walkScheduleCategoryColor,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        CategoryColorPicker(
          selected: _color,
          onChanged: (color) => setState(() => _color = color),
        ),
      ],
    );
  }
}
