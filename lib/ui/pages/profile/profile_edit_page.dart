import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../viewmodels/session_viewmodel.dart';

class ProfileEditPage extends ConsumerStatefulWidget {
  const ProfileEditPage({super.key});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  late final _me = ref.read(sessionProvider).me!;
  late final _nickname = TextEditingController(text: _me.nickname);
  late final _bio = TextEditingController(text: _me.bio ?? '');
  final _skillInput = TextEditingController();
  late String _role = _me.role ?? 'client';
  late final List<String> _skills = [..._me.skills];
  bool _saving = false;

  @override
  void dispose() {
    _nickname.dispose();
    _bio.dispose();
    _skillInput.dispose();
    super.dispose();
  }

  void _addSkill([String? _]) {
    final s = _skillInput.text.trim();
    if (s.isEmpty) return;
    if (_skills.length >= 10) {
      showPToast(context, '스킬은 최대 10개까지 등록할 수 있어요', icon: Icons.info_rounded);
      return;
    }
    if (!_skills.contains(s)) {
      setState(() => _skills.add(s.length > 20 ? s.substring(0, 20) : s));
    }
    _skillInput.clear();
  }

  String? get _nicknameError {
    final n = _nickname.text.trim();
    return n.length < 2 || n.length > 20 ? '닉네임은 2~20자로 입력해주세요' : null;
  }

  Future<void> _save() async {
    if (_nicknameError != null) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(sessionProvider.notifier)
          .updateMe(
            nickname: _nickname.text.trim(),
            bio: _bio.text.trim(),
            role: _role,
            skills: _skills,
          );
      if (mounted) {
        showPToast(context, '프로필을 저장했어요');
        Navigator.pop(context);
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
      title: '프로필 수정',
      closeIcon: true,
      bottomBar: PButton(
        label: '저장',
        loading: _saving,
        onPressed: _nicknameError == null ? _save : null,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: PListView(
          h: 20,
          top: 8,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Center(
              child: PAvatar(
                imageUrl: _me.profileImage,
                name: _nickname.text,
                size: 88,
              ),
            ),
            const SizedBox(height: 24),
            PTextField(
              controller: _nickname,
              label: '닉네임',
              maxLength: 20,
              errorText: _nicknameError,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                '주로 어떻게 사용하시나요?',
                style: PTypo.subheadStrong.c(p.fgSecondary),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _RoleOption(
                    label: '일을 맡기고 싶어요',
                    sub: '의뢰인',
                    icon: Icons.storefront_rounded,
                    selected: _role == 'client',
                    onTap: () => setState(() => _role = 'client'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _RoleOption(
                    label: '일을 하고 싶어요',
                    sub: '프리랜서',
                    icon: Icons.brush_rounded,
                    selected: _role == 'freelancer',
                    onTap: () => setState(() => _role = 'freelancer'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            PTextField(
              controller: _bio,
              label: '소개',
              hint: _role == 'freelancer'
                  ? '경력, 주력 분야, 작업 스타일을 소개해주세요'
                  : '어떤 일을 하고 계신지 간단히 소개해주세요',
              minLines: 4,
              maxLines: 6,
              maxLength: 300,
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: PTextField(
                    controller: _skillInput,
                    label: '스킬 · 관심 분야',
                    hint: '예) Figma, 로고, React',
                    textInputAction: TextInputAction.done,
                    onSubmitted: _addSkill,
                  ),
                ),
                const SizedBox(width: 8),
                PButton(
                  label: '추가',
                  size: PButtonSize.large,
                  expand: false,
                  variant: PButtonVariant.tinted,
                  onPressed: _addSkill,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in _skills)
                  PTag(s, onDelete: () => setState(() => _skills.remove(s))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.label,
    required this.sub,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String sub;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: '$sub, $label',
      pressedScale: 0.96,
      child: AnimatedContainer(
        duration: PMotion.normal,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? p.primarySoft : p.fill,
          borderRadius: BorderRadius.circular(PRadius.lg),
          border: Border.all(
            color: selected ? p.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: selected ? p.primary : p.fgSecondary),
            const SizedBox(height: 10),
            Text(
              sub,
              style: PTypo.caption.c(selected ? p.fgBrand : p.fgSecondary),
            ),
            const SizedBox(height: 2),
            Text(label, style: PTypo.subheadStrong.c(p.fg)),
          ],
        ),
      ),
    );
  }
}
