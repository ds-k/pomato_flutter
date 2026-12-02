import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/models/user.dart';
import '../../../design/design.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../viewmodels/theme_viewmodel.dart';
import '../../widgets/auth_guard.dart';
import '../login/widget/privacy_policy_page.dart';
import 'liked_projects_page.dart';
import 'profile_edit_page.dart';
import 'user_profile_page.dart';

/// 나의 포마토
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.p;
    final me = ref.watch(sessionProvider).me;
    final mode = ref.watch(themeModeProvider);

    final appearance = [
      const PSectionHeader('화면'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: PSpace.gutter),
        child: PSegmented(
          segments: const ['시스템', '라이트', '다크'],
          index: switch (mode) {
            ThemeMode.system => 0,
            ThemeMode.light => 1,
            ThemeMode.dark => 2,
          },
          onChanged: (i) => ref
              .read(themeModeProvider.notifier)
              .set([ThemeMode.system, ThemeMode.light, ThemeMode.dark][i]),
        ),
      ),
    ];

    return PScaffold(
      title: '나의 포마토',
      largeTitle: true,
      showBack: false,
      background: p.bgGrouped,
      body: me == null
          ? ListView(
              children: [
                const PLargeTitle('나의 포마토'),
                const LoginRequiredView(
                  icon: Icons.person_rounded,
                  title: '로그인이 필요해요',
                  description: '프로필을 만들고 의뢰를 시작해보세요',
                ),
                ...appearance,
              ],
            )
          : RefreshIndicator.adaptive(
              edgeOffset: MediaQuery.paddingOf(context).top,
              onRefresh: () => ref.read(sessionProvider.notifier).refreshMe(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const PLargeTitle('나의 포마토'),
                  _Header(me: me),
                  const SizedBox(height: 20),
                  PListGroup(
                    children: [
                      PListRow(
                        title: '관심 목록',
                        icon: Icons.favorite_rounded,
                        iconColor: PScale.pink,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LikedProjectsPage(),
                          ),
                        ),
                      ),
                      PListRow(
                        title: '받은 후기',
                        icon: Icons.star_rounded,
                        iconColor: PScale.yellow,
                        value: '${me.stats.reviewCount}',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => UserProfilePage(userId: me.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ...appearance,
                  const SizedBox(height: 20),
                  PListGroup(
                    children: [
                      PListRow(
                        title: '이용약관 및 개인정보 처리방침',
                        icon: Icons.description_rounded,
                        iconColor: PScale.blue,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PrivacyPolicyPage(),
                          ),
                        ),
                      ),
                      PListRow(
                        title: '로그아웃',
                        icon: Icons.logout_rounded,
                        destructive: true,
                        onTap: () async {
                          final ok = await showPConfirm(
                            context,
                            title: '로그아웃 할까요?',
                            confirmLabel: '로그아웃',
                            destructive: true,
                          );
                          if (ok) {
                            await ref.read(sessionProvider.notifier).logout();
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      me.email,
                      style: PTypo.footnote.c(p.fgTertiary),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.me});
  final Me me;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PCard(
      margin: const EdgeInsets.symmetric(horizontal: PSpace.gutter),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PPressable(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => UserProfilePage(userId: me.id)),
            ),
            haptic: false,
            pressedScale: 0.98,
            semanticLabel: '내 공개 프로필 보기',
            child: Row(
              children: [
                PAvatar(imageUrl: me.profileImage, name: me.nickname, size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(me.nickname, style: PTypo.title3.c(p.fg)),
                      const SizedBox(height: 5),
                      PBadge(
                        me.roleLabel,
                        tone: me.isFreelancer
                            ? PBadgeTone.brand
                            : PBadgeTone.info,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: p.fgTertiary),
              ],
            ),
          ),
          if ((me.bio ?? '').isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(me.bio!, style: PTypo.subhead.c(p.fgSecondary)),
          ],
          if (me.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final s in me.skills) PTag(s)],
            ),
          ],
          const SizedBox(height: 16),
          StatsRow(stats: me.stats),
          const SizedBox(height: 14),
          PButton(
            label: '프로필 수정',
            variant: PButtonVariant.secondary,
            size: PButtonSize.medium,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                fullscreenDialog: true,
                builder: (_) => const ProfileEditPage(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 평점 / 후기 / 완료 작업 / 올린 의뢰
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.stats});
  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget cell(String label, String value, {bool star = false}) => Expanded(
      child: Semantics(
        label: '$label $value',
        excludeSemantics: true,
        child: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (star) ...[
                  const Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: PScale.yellow,
                  ),
                  const SizedBox(width: 2),
                ],
                Text(value, style: PTypo.title3.c(p.fg)),
              ],
            ),
            const SizedBox(height: 2),
            Text(label, style: PTypo.caption.c(p.fgSecondary)),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(PRadius.md),
      ),
      child: Row(
        children: [
          cell('평점', stats.ratingAvg?.toStringAsFixed(1) ?? '-', star: true),
          cell('받은 후기', '${stats.reviewCount}'),
          cell('완료한 작업', '${stats.completedCount}'),
          cell('올린 의뢰', '${stats.postedCount}'),
        ],
      ),
    );
  }
}
