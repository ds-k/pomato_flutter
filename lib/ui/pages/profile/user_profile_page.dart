import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../data/models/user.dart';
import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/auth_guard.dart';
import 'profile_page.dart';

/// 다른 사용자의 공개 프로필 (+ 받은 후기)
class UserProfilePage extends ConsumerWidget {
  const UserProfilePage({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(userProfileProvider(userId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: async.when(
        loading: () => const PLoading(),
        error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(userProfileProvider(userId))),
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
    final u = profile.user;
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(PSpace.gutter, 8, PSpace.gutter, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PAvatar(imageUrl: u.profileImage, name: u.nickname, size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(u.nickname, style: PTypo.subtitle1),
                        const SizedBox(height: 4),
                        Row(children: [
                          PBadge(u.roleLabel, tone: u.isFreelancer ? PBadgeTone.brand : PBadgeTone.info),
                          if (u.joinedAt != null) ...[
                            const SizedBox(width: 6),
                            Text('${formatDate(u.joinedAt!)} 가입', style: PTypo.caption2),
                          ],
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
              if ((u.bio ?? '').isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(u.bio!, style: PTypo.body2.copyWith(color: PColors.fgNeutralSubtle)),
              ],
              if (u.skills.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final s in u.skills) PTag(s)]),
              ],
              const SizedBox(height: 16),
              StatsRow(stats: profile.stats),
            ],
          ),
        ),
        const PSectionDivider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(PSpace.gutter, 20, PSpace.gutter, 4),
          child: Text('받은 후기 ${profile.stats.reviewCount}', style: PTypo.subtitle2),
        ),
        if (profile.reviews.isEmpty)
          const PEmptyState(icon: Icons.rate_review_outlined, title: '아직 받은 후기가 없어요')
        else
          for (final r in profile.reviews) _ReviewTile(review: r),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      margin: const EdgeInsets.symmetric(horizontal: PSpace.gutter),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: PColors.strokeDivider))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PAvatar(imageUrl: review.author.profileImage, name: review.author.nickname, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(review.author.nickname, style: PTypo.label2),
                  const SizedBox(width: 6),
                  Text(timeAgo(review.createdAt), style: PTypo.caption2),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  for (var i = 1; i <= 5; i++)
                    Icon(Icons.star_rounded, size: 16, color: i <= review.rating ? PScale.yellow500 : PScale.gray300),
                ]),
                const SizedBox(height: 6),
                Text(review.content, style: PTypo.body2),
                if (review.projectTitle != null) ...[
                  const SizedBox(height: 6),
                  Text(review.projectTitle!, style: PTypo.caption2),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
