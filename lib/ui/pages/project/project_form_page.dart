import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  late final _description = TextEditingController(text: widget.initial?.description);
  late final _budget = TextEditingController(
    text: widget.initial == null ? '' : ThousandsFormatter().formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: '${widget.initial!.budget}')).text,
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

  String? get _titleError {
    if (!_submitted) return null;
    final t = _title.text.trim();
    if (t.length < 2) return '제목을 2자 이상 입력해주세요';
    return null;
  }

  String? get _budgetError {
    if (!_submitted) return null;
    if (parseWon(_budget.text) == null) return '예산을 입력해주세요';
    return null;
  }

  String? get _descriptionError {
    if (!_submitted) return null;
    if (_description.text.trim().length < 10) return '어떤 작업인지 10자 이상 설명해주세요';
    return null;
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
      if (_category == null) showPToast(context, '카테고리를 선택해주세요');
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
      final result = _isEdit ? await repo.update(widget.initial!.id, input) : await repo.create(input);
      invalidateProjectData(ref, projectId: result.id);
      if (mounted) {
        showPToast(context, _isEdit ? '의뢰를 수정했어요' : '의뢰를 올렸어요!');
        Navigator.of(context).pop(result.id);
      }
    } catch (e) {
      if (mounted) showPToast(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? '의뢰 수정' : '의뢰하기'),
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(PSpace.gutter, 8, PSpace.gutter, 32),
          children: [
            PTextField(
              controller: _title,
              label: '제목',
              hint: '예) 베이커리 로고 디자인',
              maxLength: 60,
              errorText: _titleError,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            Text('분야', style: PTypo.label2),
            const SizedBox(height: 10),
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
                padding: const EdgeInsets.only(top: 6),
                child: Text('분야를 선택해주세요', style: PTypo.caption1.copyWith(color: PColors.danger)),
              ),
            const SizedBox(height: 24),
            PTextField(
              controller: _budget,
              label: '예산',
              hint: '0',
              suffixText: '원',
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsFormatter()],
              errorText: _budgetError,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            _Checkbox(
              label: '금액 협의 가능',
              value: _negotiable,
              onChanged: (v) => setState(() => _negotiable = v),
            ),
            const SizedBox(height: 24),
            Text('마감일 (선택)', style: PTypo.label2),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDeadline,
              borderRadius: BorderRadius.circular(PRadius.r8),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: PColors.strokeStrong),
                  borderRadius: BorderRadius.circular(PRadius.r8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _deadline == null ? '날짜를 선택하세요' : '${formatDate(_deadline!)} (${dDay(_deadline)})',
                        style: PTypo.body1.copyWith(color: _deadline == null ? PColors.fgPlaceholder : PColors.fgNeutral),
                      ),
                    ),
                    if (_deadline != null)
                      GestureDetector(
                        onTap: () => setState(() => _deadline = null),
                        child: const Icon(Icons.close_rounded, size: 20, color: PColors.fgNeutralMuted),
                      )
                    else
                      const Icon(Icons.calendar_today_outlined, size: 18, color: PColors.fgNeutralMuted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            PTextField(
              controller: _description,
              label: '자세한 설명',
              hint: '작업 내용, 원하는 스타일, 참고 자료, 전달할 결과물 형식 등을 적어주세요.\n자세할수록 좋은 지원서를 받을 수 있어요.',
              maxLines: 10,
              minLines: 8,
              maxLength: 3000,
              errorText: _descriptionError,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      bottomNavigationBar: PBottomBar(
        child: PButton(
          label: _isEdit ? '수정 완료' : '의뢰 올리기',
          loading: _saving,
          onPressed: _submit,
        ),
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          AnimatedContainer(
            duration: PMotion.fast,
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: value ? PColors.primary : PColors.bgLayerDefault,
              borderRadius: BorderRadius.circular(PRadius.r6),
              border: Border.all(color: value ? PColors.primary : PColors.strokeStrong, width: 1.5),
            ),
            child: value ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
          ),
          const SizedBox(width: 8),
          Text(label, style: PTypo.body2),
        ],
      ),
    );
  }
}
