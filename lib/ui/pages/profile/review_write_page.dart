import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/models/user.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';

/// 후기 작성. 성공 시 true 반환
class ReviewWritePage extends ConsumerStatefulWidget {
  const ReviewWritePage({
    super.key,
    required this.projectId,
    required this.target,
  });
  final String projectId;
  final UserSummary target;

  @override
  ConsumerState<ReviewWritePage> createState() => _ReviewWritePageState();
}

class _ReviewWritePageState extends ConsumerState<ReviewWritePage> {
  int _rating = 0;
  final _content = TextEditingController();
  bool _saving = false;

  static const _labels = ['', '별로예요', '아쉬워요', '괜찮아요', '좋아요', '최고예요!'];
  static const _moods = [
    PomatoMood.wow,
    PomatoMood.sad,
    PomatoMood.sleepy,
    PomatoMood.happy,
    PomatoMood.wink,
    PomatoMood.love,
  ];

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  bool get _valid => _rating > 0 && _content.text.trim().length >= 5;

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(projectRepositoryProvider)
          .review(
            widget.projectId,
            rating: _rating,
            content: _content.text.trim(),
          );
      ref.invalidate(userProfileProvider(widget.target.id));
      if (mounted) {
        showPCelebrate(context, '후기 고마워요!', mood: PomatoMood.love);
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) showPToast(context, e.toString(), icon: Icons.error_rounded);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final t = widget.target;
    return PScaffold(
      title: '후기 남기기',
      closeIcon: true,
      bottomBar: PButton(
        label: '후기 남기기',
        loading: _saving,
        onPressed: _valid ? _submit : null,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: PListView(
          h: 20,
          top: 12,
          children: [
            // 별점에 따라 포마토가 실시간으로 반응한다 (무드 선택처럼)
            Center(
              child: SizedBox(
                height: 128,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: PMotion.slow,
                      switchInCurve: Curves.elasticOut,
                      transitionBuilder: (c, a) => ScaleTransition(
                        scale: Tween(begin: 0.75, end: 1.0).animate(a),
                        child: c,
                      ),
                      child: PMascot(
                        key: ValueKey(_rating),
                        size: 120,
                        mood: _moods[_rating],
                        pose: _rating >= 5
                            ? PomatoPose.cheer
                            : (_rating == 0
                                  ? PomatoPose.wave
                                  : PomatoPose.idle),
                        animate: true,
                        semanticLabel:
                            '포마토 반응: ${_labels[_rating].isEmpty ? '기다리는 중' : _labels[_rating]}',
                      ),
                    ),
                    Positioned(
                      right: -38,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          color: p.bg,
                          shape: BoxShape.circle,
                        ),
                        child: PAvatar(
                          imageUrl: t.profileImage,
                          name: t.nickname,
                          size: 36,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${t.nickname}님과의\n거래는 어떠셨나요?',
              style: PTypo.title2.c(p.fg),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Semantics(
              label: '별점 $_rating점',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    PPressable(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() => _rating = i);
                      },
                      haptic: false,
                      semanticLabel: '$i점',
                      pressedScale: 0.8,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AnimatedScale(
                          scale: i <= _rating ? 1.12 : 1,
                          duration: PMotion.slow,
                          curve: PMotion.spring,
                          child: Icon(
                            Icons.star_rounded,
                            size: 48,
                            color: i <= _rating ? PScale.yellow : p.fillStrong,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 22,
              child: Text(
                _labels[_rating],
                style: PTypo.headline.c(p.fgBrand),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
            PTextField(
              controller: _content,
              hint: '소통, 일정, 결과물 등 좋았던 점을 남겨주세요',
              minLines: 5,
              maxLines: 8,
              maxLength: 500,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
