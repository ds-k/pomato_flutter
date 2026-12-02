import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../data/models/user.dart';
import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import 'profile_page.dart';

/// 공개 프로필 + 받은 후기
class UserProfilePage extends ConsumerWidget {
  const UserProfilePage({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(userProfileProvider(userId));
    return PScaffold(
      title: async.value?.user.nickname ?? '프로필',
      background: context.p.bgGrouped,
      body: async.when(
        loading: () => const PLoading(),
        error: (e, _) => PErrorState(
          error: e,
          onRetry: () => ref.invalidate(userProfileProvider(userId)),
        ),
        data: (profile) => _Body(profile: profile),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final u = profile.user;
    return ListView(
      children: [
        const SizedBox(height: 8),
        Center(
          child: PAvatar(imageUrl: u.profileImage, name: u.nickname, size: 96),
        ),
        const SizedBox(height: 14),
        Center(child: Text(u.nickname, style: PTypo.title2.c(p.fg))),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PBadge(
              u.roleLabel,
              tone: u.isFreelancer ? PBadgeTone.brand : PBadgeTone.info,
            ),
            if (u.joinedAt != null) ...[
              const SizedBox(width: 8),
              Text(
                '${formatDate(u.joinedAt!)} 가입',
                style: PTypo.footnote.c(p.fgSecondary),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        PCard(
          margin: const EdgeInsets.symmetric(horizontal: PSpace.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((u.bio ?? '').isNotEmpty) ...[
                Text(u.bio!, style: PTypo.subhead.c(p.fg)),
                const SizedBox(height: 12),
              ],
              if (u.skills.isNotEmpty) ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final s in u.skills) PTag(s)],
                ),
                const SizedBox(height: 14),
              ],
              StatsRow(stats: profile.stats),
            ],
          ),
        ),
        PSectionHeader('받은 후기 ${profile.stats.reviewCount}'),
        if (profile.reviews.isEmpty)
          const PEmptyState(
            icon: Icons.rate_review_rounded,
            title: '아직 받은 후기가 없어요',
            mood: PomatoMood.sleepy,
          )
        else
          for (final r in profile.reviews) _ReviewCard(review: r),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PCard(
      margin: const EdgeInsets.fromLTRB(PSpace.gutter, 0, PSpace.gutter, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PAvatar(
                imageUrl: review.author.profileImage,
                name: review.author.nickname,
                size: 32,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.author.nickname,
                  style: PTypo.subheadStrong.c(p.fg),
                ),
              ),
              Text(
                timeAgo(review.createdAt),
                style: PTypo.caption.c(p.fgTertiary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            label: '별점 ${review.rating}점',
            excludeSemantics: true,
            child: Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: i <= review.rating ? PScale.yellow : p.fill,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(review.content, style: PTypo.body.c(p.fg)),
          if (review.projectTitle != null) ...[
            const SizedBox(height: 8),
            Text(review.projectTitle!, style: PTypo.caption.c(p.fgTertiary)),
          ],
        ],
      ),
    );
  }
}
