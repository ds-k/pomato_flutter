import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/project_widgets.dart';

/// 지원서 작성. 성공 시 채팅방 id 를 pop 으로 돌려준다.
class ProposalFormPage extends ConsumerStatefulWidget {
  const ProposalFormPage({super.key, required this.project});
  final ProjectDetail project;

  @override
  ConsumerState<ProposalFormPage> createState() => _ProposalFormPageState();
}

class _ProposalFormPageState extends ConsumerState<ProposalFormPage> {
  late final _price = TextEditingController(
    text: ThousandsFormatter()
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: '${widget.project.budget}'))
        .text,
  );
  final _days = TextEditingController(text: '7');
  final _message = TextEditingController();
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    _price.dispose();
    _days.dispose();
    _message.dispose();
    super.dispose();
  }

  int? get _dayValue => int.tryParse(_days.text);

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final price = parseWon(_price.text);
    final days = _dayValue;
    if (price == null || days == null || days < 1 || _message.text.trim().length < 10) return;
    setState(() => _saving = true);
    try {
      final proposal = await ref.read(projectRepositoryProvider).propose(
            widget.project.id,
            price: price,
            durationDays: days,
            message: _message.text.trim(),
          );
      invalidateProjectData(ref, projectId: widget.project.id);
      if (mounted) Navigator.of(context).pop(proposal.chatRoomId ?? '');
    } catch (e) {
      if (mounted) showPToast(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    return Scaffold(
      appBar: AppBar(
        title: const Text('지원하기'),
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(PSpace.gutter, 8, PSpace.gutter, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PColors.bgLayerBasement,
                borderRadius: BorderRadius.circular(PRadius.r12),
              ),
              child: Row(
                children: [
                  CategoryThumb(p.category, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.title, style: PTypo.label2, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text('예산 ${formatWon(p.budget)}${p.negotiable ? ' · 협의 가능' : ''}', style: PTypo.caption1),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            PTextField(
              controller: _price,
              label: '제안 금액',
              suffixText: '원',
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsFormatter()],
              errorText: _submitted && parseWon(_price.text) == null ? '금액을 입력해주세요' : null,
              description: p.negotiable ? null : '의뢰인이 금액 협의 불가로 설정했어요',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            PTextField(
              controller: _days,
              label: '작업 기간',
              suffixText: '일',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
              errorText: _submitted && (_dayValue == null || _dayValue! < 1) ? '작업 기간을 입력해주세요' : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            PTextField(
              controller: _message,
              label: '지원 메시지',
              hint: '관련 경험, 작업 방식, 수정 횟수 등을 알려주세요.\n포트폴리오 링크가 있다면 함께 적어주세요.',
              minLines: 8,
              maxLines: 12,
              maxLength: 2000,
              errorText: _submitted && _message.text.trim().length < 10 ? '10자 이상 입력해주세요' : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: PColors.fgNeutralMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '지원하면 의뢰인과의 채팅방이 열리고, 지원 내용이 채팅으로 전달돼요.',
                    style: PTypo.caption1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: PBottomBar(
        child: PButton(label: '지원하기', loading: _saving, onPressed: _submit),
      ),
    );
  }
}
