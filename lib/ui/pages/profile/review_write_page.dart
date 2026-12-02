import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/user.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';

/// 후기 작성. 성공 시 true 반환
class ReviewWritePage extends ConsumerStatefulWidget {
  const ReviewWritePage({super.key, required this.projectId, required this.target});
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

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  bool get _valid => _rating > 0 && _content.text.trim().length >= 5;

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await ref.read(projectRepositoryProvider).review(
            widget.projectId,
            rating: _rating,
            content: _content.text.trim(),
          );
      ref.invalidate(userProfileProvider(widget.target.id));
      if (mounted) {
        showPToast(context, '후기를 남겼어요. 감사합니다!');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) showPToast(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.target;
    return Scaffold(
      appBar: AppBar(
        title: const Text('후기 남기기'),
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.all(PSpace.gutter),
          children: [
            const SizedBox(height: 12),
            Center(child: PAvatar(imageUrl: t.profileImage, name: t.nickname, size: 64)),
            const SizedBox(height: 14),
            Text('${t.nickname}님과의\n거래는 어떠셨나요?', style: PTypo.title3, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  GestureDetector(
                    onTap: () => setState(() => _rating = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AnimatedScale(
                        scale: i <= _rating ? 1.1 : 1,
                        duration: PMotion.fast,
                        child: Icon(
                          Icons.star_rounded,
                          size: 44,
                          color: i <= _rating ? PScale.yellow500 : PScale.gray300,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 20,
              child: Text(_labels[_rating], style: PTypo.label2.copyWith(color: PColors.fgBrand), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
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
      bottomNavigationBar: PBottomBar(
        child: PButton(label: '후기 남기기', loading: _saving, onPressed: _valid ? _submit : null),
      ),
    );
  }
}
