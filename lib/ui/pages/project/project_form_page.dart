import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../data/models/category.dart';
import '../../../data/models/project.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';

/// 의뢰 작성/수정. 성공 시 의뢰 id 를 pop 으로 돌려준다.
class ProjectFormPage extends ConsumerStatefulWidget {
  const ProjectFormPage({super.key, this.initial});
  final ProjectDetail? initial;

  @override
  ConsumerState<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends ConsumerState<ProjectFormPage> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );
  late final _budget = TextEditingController(
    text: widget.initial == null
        ? ''
        : ThousandsFormatter.format(widget.initial!.budget),
  );
  late ProjectCategory? _category = widget.initial?.category;
  late bool _negotiable = widget.initial?.negotiable ?? false;
  late DateTime? _deadline = widget.initial?.deadline;
  bool _submitted = false;
  bool _saving = false;

  bool get _isEdit => widget.initial != null;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _budget.dispose();
    super.dispose();
  }

  bool get _valid =>
      _title.text.trim().length >= 2 &&
      _category != null &&
      parseWon(_budget.text) != null &&
      _description.text.trim().length >= 10;

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 14)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: '마감일 선택',
      cancelText: '취소',
      confirmText: '선택',
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (!_valid) {
      showPToast(
        context,
        _category == null ? '분야를 선택해주세요' : '입력 내용을 확인해주세요',
        icon: Icons.info_rounded,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final input = ProjectInput(
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category!.key,
        budget: parseWon(_budget.text)!,
        negotiable: _negotiable,
        deadline: _deadline,
      );
      final repo = ref.read(projectRepositoryProvider);
      final result = _isEdit
          ? await repo.update(widget.initial!.id, input)
          : await repo.create(input);
      invalidateProjectData(ref, projectId: result.id);
      if (mounted) {
        _isEdit
            ? showPToast(context, '의뢰를 수정했어요')
            : showPCelebrate(context, '의뢰를 올렸어요!');
        Navigator.of(context).pop(result.id);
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
    return PScaffold(
      title: _isEdit ? '의뢰 수정' : '의뢰하기',
      closeIcon: true,
      bottomBar: PButton(
        label: _isEdit ? '수정 완료' : '의뢰 올리기',
        loading: _saving,
        onPressed: _submit,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: PListView(
          h: 20,
          top: 8,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            PTextField(
              controller: _title,
              label: '제목',
              hint: '예) 베이커리 로고 디자인',
              maxLength: 60,
              errorText: _submitted && _title.text.trim().length < 2
                  ? '제목을 2자 이상 입력해주세요'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text('분야', style: PTypo.subheadStrong.c(p.fgSecondary)),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in ProjectCategory.values)
                  PChip(
                    label: c.label,
                    icon: c.icon,
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),
            if (_submitted && _category == null)
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 6),
                child: Text('분야를 선택해주세요', style: PTypo.footnote.c(p.danger)),
              ),
            const SizedBox(height: 24),
            PTextField(
              controller: _budget,
              label: '예산',
              hint: '0',
              suffixText: '원',
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsFormatter()],
              errorText: _submitted && parseWon(_budget.text) == null
                  ? '예산을 입력해주세요'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            PCheck(
              label: '금액 협의 가능',
              value: _negotiable,
              onChanged: (v) => setState(() => _negotiable = v),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                '마감일 (선택)',
                style: PTypo.subheadStrong.c(p.fgSecondary),
              ),
            ),
            PPressable(
              onTap: _pickDeadline,
              semanticLabel: '마감일 선택',
              pressedScale: 0.98,
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: p.fill,
                  borderRadius: BorderRadius.circular(PRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 20,
                      color: p.fgSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _deadline == null
                            ? '날짜를 선택하세요'
                            : '${formatDate(_deadline!)}  ·  ${dDay(_deadline)}',
                        style: PTypo.body.c(
                          _deadline == null ? p.fgPlaceholder : p.fg,
                        ),
                      ),
                    ),
                    if (_deadline != null)
                      GestureDetector(
                        onTap: () => setState(() => _deadline = null),
                        child: Icon(
                          Icons.cancel_rounded,
                          size: 20,
                          color: p.fgTertiary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            PTextField(
              controller: _description,
              label: '자세한 설명',
              hint: '작업 내용, 원하는 스타일, 참고 자료, 결과물 형식 등을 적어주세요.\n자세할수록 좋은 지원서를 받을 수 있어요.',
              maxLines: 12,
              minLines: 7,
              maxLength: 3000,
              errorText: _submitted && _description.text.trim().length < 10
                  ? '어떤 작업인지 10자 이상 설명해주세요'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
