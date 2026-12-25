import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/person/entity/import_result.dart';
import '../../domain/person/entity/person.dart';
import '../../presentation/common/widget/gift_home_shell.dart';
import '../../presentation/home/page/home_page.dart';
import '../../presentation/person/page/contact_import_page.dart';
import '../../presentation/person/page/people_page.dart';
import '../../presentation/person/page/person_detail_page.dart';
import '../../presentation/person/page/person_edit_page.dart';
import '../../presentation/record/page/record_edit_page.dart';
import '../../presentation/record/page/record_list_page.dart';
import 'gift_paths.dart';

export 'gift_paths.dart';

/// 탭 셋은 셸 안에, 나머지는 탭 위로 올린다. 페이지는 콜백만 받고 경로는 여기서만 안다.
GoRouter createRouter({String initialLocation = GiftPaths.home}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  /// 바로 열려 아래 화면이 없으면 [fallback] 으로 간다.
  void close<T>(BuildContext context, String fallback, [T? result]) =>
      context.canPop() ? context.pop(result) : context.go(fallback);

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => GiftHomeShell(
          currentIndex: shell.currentIndex,
          onSelect: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          child: shell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: GiftPaths.home,
                builder: (context, _) => HomePage(
                  onAddRecord: () => context.push(GiftPaths.newRecord),
                  onOpenRecord: (id) => context.push(GiftPaths.record(id)),
                  onImport: () => context.push(GiftPaths.importContacts),
                  onCreatePerson: () => context.push(GiftPaths.newPerson),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: GiftPaths.people,
                builder: (context, _) => PeoplePage(
                  onOpenPerson: (id) => context.push(GiftPaths.person(id)),
                  onImport: () => context.push(GiftPaths.importContacts),
                  onCreate: () => context.push(GiftPaths.newPerson),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: GiftPaths.records,
                builder: (context, _) => RecordListPage(
                  onAdd: () => context.push(GiftPaths.newRecord),
                  onOpenRecord: (id) => context.push(GiftPaths.record(id)),
                ),
              ),
            ],
          ),
        ],
      ),
      // `:id` 보다 먼저 둬야 new · import 가 id 로 읽히지 않는다.
      GoRoute(
        path: GiftPaths.newPerson,
        parentNavigatorKey: rootKey,
        builder: (context, _) => PersonEditPage(
          onSaved: (person) => close(context, GiftPaths.people, person),
          onOpenPerson: (id) => context.push(GiftPaths.person(id)),
        ),
      ),
      GoRoute(
        path: GiftPaths.importContacts,
        parentNavigatorKey: rootKey,
        builder: (context, _) => ContactImportPage(
          onImported: (result) => close(context, GiftPaths.people, result),
          onCreate: () async {
            final person = await context.push<Person>(GiftPaths.newPerson);
            if (person == null || !context.mounted) return;
            // 부른 쪽(기록 적기)이 가져온 한 사람처럼 이어 쓴다.
            close(
              context,
              GiftPaths.people,
              ImportResult(people: [person], skipped: 0),
            );
          },
        ),
      ),
      GoRoute(
        path: '/people/:id',
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PersonDetailPage(
            key: ValueKey(id),
            personId: id,
            onEdit: () => context.push(GiftPaths.editPerson(id)),
            onAddRecord: () => context.push(GiftPaths.newRecordFor(id)),
            onOpenRecord: (record) => context.push(GiftPaths.record(record)),
            onDeleted: () => close(context, GiftPaths.people),
          );
        },
      ),
      GoRoute(
        path: '/people/:id/edit',
        parentNavigatorKey: rootKey,
        builder: (context, state) => PersonEditPage(
          personId: state.pathParameters['id'],
          onSaved: (_) => close(context, GiftPaths.people),
          onOpenPerson: (id) => context.push(GiftPaths.person(id)),
        ),
      ),
      GoRoute(
        path: GiftPaths.newRecord,
        parentNavigatorKey: rootKey,
        builder: (context, state) => RecordEditPage(
          personId: state.uri.queryParameters['person'],
          onDone: () => close(context, GiftPaths.records),
          onImportContacts: () =>
              context.push<ImportResult>(GiftPaths.importContacts),
          onCreatePerson: () => context.push<Person>(GiftPaths.newPerson),
        ),
      ),
      GoRoute(
        path: '/records/:id',
        parentNavigatorKey: rootKey,
        builder: (context, state) => RecordEditPage(
          recordId: state.pathParameters['id'],
          onDone: () => close(context, GiftPaths.records),
          onImportContacts: () =>
              context.push<ImportResult>(GiftPaths.importContacts),
          onCreatePerson: () => context.push<Person>(GiftPaths.newPerson),
        ),
      ),
    ],
  );
}
