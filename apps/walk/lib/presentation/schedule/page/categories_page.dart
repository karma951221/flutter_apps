import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../common/row_actions_sheet.dart';
import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';
import '../widget/category_dot.dart';
import '../widget/category_form_sheet.dart';

enum _CategoryAction { edit, delete }

/// 분류 관리 — 행을 누르면 보이기를 바꾸고, 길게 누르면 고치기 · 지우기.
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const CategoriesPage()));

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<CategoriesCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _CategoriesView(),
  );
}

class _CategoriesView extends StatefulWidget {
  const _CategoriesView();

  @override
  State<_CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<_CategoriesView> {
  CategoriesCubit get _cubit => context.read<CategoriesCubit>();

  Future<void> _setVisible(EventCategory category, bool visible) async {
    final saved = await _cubit.setVisible(category, visible);
    if (saved || !mounted) return;
    AppSnackBar.error(
      context,
      message: AppLocalizations.of(context).walkScheduleCategorySaveFailed,
    );
  }

  Future<void> _add() => CategoryFormSheet.show(
    context,
    title: AppLocalizations.of(context).walkScheduleCategoryNew,
    color: _cubit.suggestedColor,
    onSave: (name, color) => _cubit.add(name: name, color: color),
  );

  Future<void> _edit(EventCategory category) {
    final l10n = AppLocalizations.of(context);
    return CategoryFormSheet.show(
      context,
      title: l10n.walkScheduleCategoryEdit,
      name: category.name,
      color: category.color,
      emptyName: category.isDefault ? l10n.walkScheduleDefaultCategory : null,
      onSave: (name, color) => _cubit.edit(category, name: name, color: color),
    );
  }

  Future<void> _delete(EventCategory category) async {
    final l10n = AppLocalizations.of(context);
    final target = {
      for (final c in _cubit.state.categories) c.id: c,
    }.of(kDefaultCategoryId);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkScheduleCategoryDeleteTitle,
      content: [
        l10n.walkScheduleCategoryDeleteContent(categoryLabel(l10n, target)),
        if (!target.visible) l10n.walkScheduleCategoryDeleteHidden,
      ].join('\n'),
      confirmLabel: l10n.walkScheduleDelete,
    );
    if (!confirmed || !mounted) return;
    final deleted = await _cubit.delete(category.id);
    if (!mounted) return;
    AppSnackBar.show(
      context,
      message: deleted
          ? l10n.walkScheduleCategoryDeleted
          : l10n.walkScheduleCategoryDeleteFailed,
      type: deleted ? AppSnackBarType.success : AppSnackBarType.error,
    );
  }

  Future<void> _showActions(EventCategory category) async {
    final l10n = AppLocalizations.of(context);
    final action = await showRowActions(
      context,
      title: categoryLabel(l10n, category),
      actions: [
        RowAction(
          value: _CategoryAction.edit,
          label: l10n.walkScheduleEdit,
          icon: Icons.edit_outlined,
        ),
        if (category.deletable)
          RowAction(
            value: _CategoryAction.delete,
            label: l10n.walkScheduleDelete,
            icon: Icons.delete_outline,
            isDestructive: true,
          ),
      ],
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _CategoryAction.edit:
        await _edit(category);
      case _CategoryAction.delete:
        await _delete(category);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.walkScheduleCategories)),
      body: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) {
          if (state.failed) {
            return Center(
              child: SingleChildScrollView(
                child: AppPlaceholder(
                  icon: Icons.error_outline,
                  message: l10n.walkScheduleCategoriesLoadFailed,
                  actionLabel: l10n.commonRetry,
                  onAction: () => unawaited(_cubit.load()),
                ),
              ),
            );
          }
          if (state.loading) return const AppLoading(delayed: true);
          return ListView(
            children: [
              for (final category in state.categories)
                // 띠는 아이콘보다 좁다 — 글자를 띠 옆으로 당긴다.
                ListTileTheme.merge(
                  minLeadingWidth: AppSpacing.xs,
                  child: AppSwitchTile(
                    key: ValueKey(category.id),
                    // 띠의 낭독(분류 이름)은 제목과 같다.
                    leading: ExcludeSemantics(child: CategoryDot(category)),
                    title: Text(categoryLabel(l10n, category)),
                    value: category.visible,
                    onChanged: (visible) =>
                        unawaited(_setVisible(category, visible)),
                    onLongPress: () => unawaited(_showActions(category)),
                  ),
                ),
              AppListTile(
                leading: const Icon(Icons.add),
                title: Text(l10n.walkScheduleCategoryNew),
                onTap: () => unawaited(_add()),
              ),
              AppFootnote(l10n.walkScheduleCategoryHint),
            ],
          );
        },
      ),
    );
  }
}
