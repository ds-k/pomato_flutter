import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomato_flutter/core/format.dart';
import 'package:pomato_flutter/data/models/category.dart';
import 'package:pomato_flutter/data/models/chat.dart';
import 'package:pomato_flutter/data/models/project.dart';
import 'package:pomato_flutter/design/design.dart';
import 'package:pomato_flutter/ui/widgets/project_widgets.dart';

Map<String, dynamic> projectJson({Map<String, dynamic> extra = const {}}) => {
  'id': 'p1',
  'title': '베이커리 로고 리뉴얼',
  'summary': '오픈 5년차 동네 빵집입니다.',
  'category': 'DESIGN',
  'budget': 400000,
  'negotiable': true,
  'status': 'OPEN',
  'createdAt': DateTime.now()
      .subtract(const Duration(minutes: 5))
      .toUtc()
      .toIso8601String(),
  'deadline': null,
  'client': {'id': 'u1', 'nickname': '동네빵집사장', 'profileImage': null},
  'proposalCount': 2,
  'likeCount': 1,
  'chatCount': 3,
  'isLiked': true,
  ...extra,
};

void main() {
  group('format', () {
    test('formatWon adds thousands separators', () {
      expect(formatWon(0), '0원');
      expect(formatWon(400000), '400,000원');
      expect(formatWon(1500000), '1,500,000원');
    });

    test('formatWonShort', () {
      expect(formatWonShort(400000), '40만원');
      expect(formatWonShort(15000000), '1,500만원');
      expect(formatWonShort(120000000), '1.2억원');
      expect(formatWonShort(12345), '12,345원');
    });

    test('timeAgo', () {
      final now = DateTime(2026, 1, 10, 12);
      expect(
        timeAgo(now.subtract(const Duration(seconds: 10)), now: now),
        '방금 전',
      );
      expect(
        timeAgo(now.subtract(const Duration(minutes: 3)), now: now),
        '3분 전',
      );
      expect(
        timeAgo(now.subtract(const Duration(hours: 5)), now: now),
        '5시간 전',
      );
      expect(timeAgo(now.subtract(const Duration(days: 2)), now: now), '2일 전');
    });

    test('dDay', () {
      final now = DateTime(2026, 1, 10, 23, 59);
      expect(dDay(null, now: now), isNull);
      expect(dDay(DateTime(2026, 1, 10), now: now), 'D-Day');
      expect(dDay(DateTime(2026, 1, 13, 1), now: now), 'D-3');
      expect(dDay(DateTime(2026, 1, 9), now: now), '마감');
    });

    test('ThousandsFormatter / parseWon', () {
      final v = ThousandsFormatter().formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '1234567'),
      );
      expect(ThousandsFormatter.format(400000), '400,000');
      expect(v.text, '1,234,567');
      expect(parseWon(v.text), 1234567);
      expect(parseWon(''), isNull);
    });
  });

  group('models', () {
    test('ProjectItem.fromJson', () {
      final p = ProjectItem.fromJson(projectJson());
      expect(p.category, ProjectCategory.design);
      expect(p.status, ProjectStatus.open);
      expect(p.client.nickname, '동네빵집사장');
      expect(p.isLiked, isTrue);
    });

    test('ProjectDetail.canPropose', () {
      final base = {
        ...projectJson(),
        'description': '자세한 설명입니다',
        'viewCount': 3,
        'client': {
          'id': 'u1',
          'nickname': 'a',
          'stats': {'ratingAvg': 4.5, 'reviewCount': 2},
        },
      };
      expect(ProjectDetail.fromJson(base).canPropose, isTrue);
      expect(
        ProjectDetail.fromJson({...base, 'isOwner': true}).canPropose,
        isFalse,
      );
      expect(
        ProjectDetail.fromJson({...base, 'status': 'IN_PROGRESS'}).canPropose,
        isFalse,
      );
      final proposed = ProjectDetail.fromJson({
        ...base,
        'myProposal': {
          'id': 'pr1',
          'projectId': 'p1',
          'price': 1,
          'durationDays': 1,
          'message': 'm',
          'status': 'PENDING',
          'createdAt': '2026-01-01T00:00:00.000Z',
        },
      });
      expect(proposed.canPropose, isFalse);
      expect(proposed.clientStats.ratingAvg, 4.5);
    });

    test('ChatMessage system & cursor', () {
      final m = ChatMessage.fromJson({
        'id': 'm1',
        'roomId': 'r1',
        'senderId': null,
        'content': 'hi',
        'createdAt': '2026-01-01T03:04:05.678Z',
      });
      expect(m.isSystem, isTrue);
      expect(m.createdAtIso, '2026-01-01T03:04:05.678Z');
    });
  });

  group('design', () {
    testWidgets('PMascot renders every mood (static)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPomatoTheme(Brightness.light),
          home: Scaffold(
            body: Wrap(
              children: [
                for (final m in PomatoMood.values) PMascot(size: 40, mood: m),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(PMascot), findsNWidgets(PomatoMood.values.length));
      expect(tester.takeException(), isNull);
    });

    testWidgets('primary PButton is flat with a hard edge', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPomatoTheme(Brightness.light),
          home: Scaffold(
            body: PButton(label: '확인', onPressed: () {}),
          ),
        ),
      );
      final box =
          tester
                  .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                  .decoration!
              as BoxDecoration;
      expect(box.gradient, isNull);
      expect(box.boxShadow!.single.blurRadius, 0);
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('PPalette resolves per brightness', (tester) async {
      late PPalette light;
      late PPalette dark;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPomatoTheme(Brightness.light),
          home: Builder(
            builder: (c) {
              light = c.p;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPomatoTheme(Brightness.dark),
          home: Builder(
            builder: (c) {
              dark = c.p;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle(); // 테마 전환 애니메이션 완료
      expect(light.isDark, isFalse);
      expect(dark.isDark, isTrue);
      expect(light.bg, isNot(dark.bg));
    });

    testWidgets('PGlass renders blur + content in both themes', (tester) async {
      for (final b in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildPomatoTheme(b),
            home: const Scaffold(
              body: Center(child: PGlass(child: Text('glass'))),
            ),
          ),
        );
        expect(find.text('glass'), findsOneWidget);
        expect(find.byType(BackdropFilter), findsOneWidget);
      }
    });

    testWidgets('PFloatingTabBar switches tabs and shows badge', (
      tester,
    ) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPomatoTheme(Brightness.light),
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: StatefulBuilder(
                builder: (c, set) => PFloatingTabBar(
                  index: selected,
                  onTap: (i) => set(() => selected = i),
                  items: const [
                    PTabItem(
                      label: '홈',
                      icon: Icons.home_outlined,
                      selectedIcon: Icons.home,
                    ),
                    PTabItem(
                      label: '채팅',
                      icon: Icons.chat_outlined,
                      selectedIcon: Icons.chat,
                      badge: 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.text('채팅'));
      await tester.pumpAndSettle();
      expect(selected, 1);
    });

    testWidgets('PButton disabled does not fire', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPomatoTheme(Brightness.light),
          home: Scaffold(
            body: Column(
              children: [
                PButton(label: '활성', onPressed: () => taps++),
                const PButton(label: '비활성', onPressed: null),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('활성'));
      await tester.tap(find.text('비활성'));
      expect(taps, 1);
    });

    testWidgets('ProjectListTile renders budget and counters', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPomatoTheme(Brightness.light),
          home: Scaffold(
            body: ProjectListTile(
              project: ProjectItem.fromJson(projectJson()),
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.text('베이커리 로고 리뉴얼'), findsOneWidget);
      expect(find.text('400,000원'), findsOneWidget);
      expect(find.text('협의'), findsOneWidget);
      expect(find.text('3'), findsOneWidget); // chat count
    });
  });
}
