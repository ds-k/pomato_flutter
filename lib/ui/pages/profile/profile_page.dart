import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/user.dart';
import '../../../design/design.dart';
import '../../viewmodels/session_viewmodel.dart';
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
    final session = ref.watch(sessionProvider);
    final me = session.me;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: PSpace.gutter,
        title: Text('나의 포마토', style: PTypo.title3),
      ),
      body: me == null
          ? const LoginRequiredView(
              icon: Icons.person_outline_rounded,
              title: '로그인이 필요해요',
              description: '프로필을 만들고 의뢰를 시작해보세요',
            )
          : RefreshIndicator(
              color: PColors.primary,
              onRefresh: () => ref.read(sessionProvider.notifier).refreshMe(),
              child: ListView(
                children: [
                  _Header(me: me),
                  const PSectionDivider(),
                  PListTile(
                    title: '관심 목록',
                    icon: Icons.favorite_border_rounded,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LikedProjectsPage())),
                  ),
                  PListTile(
                    title: '받은 후기',
                    icon: Icons.rate_review_outlined,
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('${me.stats.reviewCount}', style: PTypo.body2.copyWith(color: PColors.fgNeutralMuted)),
                      const Icon(Icons.chevron_right_rounded, color: PColors.fgPlaceholder),
                    ]),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => UserProfilePage(userId: me.id))),
                  ),
                  const PSectionDivider(),
                  PListTile(
                    title: '이용약관 및 개인정보 처리방침',
                    icon: Icons.description_outlined,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPolicyPage())),
                  ),
                  PListTile(
                    title: '로그아웃',
                    icon: Icons.logout_rounded,
                    trailing: const SizedBox.shrink(),
                    onTap: () async {
                      final ok = await showPConfirm(context, title: '로그아웃 할까요?', confirmLabel: '로그아웃');
                      if (ok) await ref.read(sessionProvider.notifier).logout();
                    },
                  ),
                  const SizedBox(height: 24),
                  Center(child: Text(me.email, style: PTypo.caption2)),
                  const SizedBox(height: 32),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(PSpace.gutter, 8, PSpace.gutter, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => UserProfilePage(userId: me.id))),
            child: Row(
              children: [
                PAvatar(imageUrl: me.profileImage, name: me.nickname, size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(me.nickname, style: PTypo.subtitle1),
                      const SizedBox(height: 4),
                      PBadge(me.roleLabel, tone: me.isFreelancer ? PBadgeTone.brand : PBadgeTone.info),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: PColors.fgPlaceholder),
              ],
            ),
          ),
          if ((me.bio ?? '').isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(me.bio!, style: PTypo.body2.copyWith(color: PColors.fgNeutralSubtle)),
          ],
          if (me.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final s in me.skills) PTag(s)]),
          ],
          const SizedBox(height: 16),
          StatsRow(stats: me.stats),
          const SizedBox(height: 16),
          PButton(
            label: '프로필 수정',
            variant: PButtonVariant.secondary,
            size: PButtonSize.medium,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileEditPage())),
          ),
        ],
      ),
    );
  }
}

/// 평점 / 완료 작업 / 올린 의뢰
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.stats});
  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    Widget cell(String label, String value, {Widget? icon}) => Expanded(
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [if (icon != null) ...[icon, const SizedBox(width: 2)], Text(value, style: PTypo.subtitle1)],
              ),
              const SizedBox(height: 2),
              Text(label, style: PTypo.caption2),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: PColors.bgLayerBasement,
        borderRadius: BorderRadius.circular(PRadius.r12),
      ),
      child: Row(
        children: [
          cell(
            '평점',
            stats.ratingAvg?.toStringAsFixed(1) ?? '-',
            icon: const Icon(Icons.star_rounded, size: 18, color: PScale.yellow500),
          ),
          cell('받은 후기', '${stats.reviewCount}'),
          cell('완료한 작업', '${stats.completedCount}'),
          cell('올린 의뢰', '${stats.postedCount}'),
        ],
      ),
    );
  }
}
