# 포마토 (pomato_flutter)

소규모 외주 플랫폼 포마토의 Flutter 앱입니다. 의뢰인은 작은 일을 올리고, 프리랜서는 지원하고, 채팅으로 협의한 뒤 완료 후 서로 후기를 남깁니다.

## 실행

```bash
# 1) 서버 (pomato_server) 실행 + 시드
# 2) 앱 실행 — 개발용 로그인 버튼 노출
flutter run \
  --dart-define=API_SERVER_URL=http://localhost:3000 \
  --dart-define=DEV_LOGIN=true
```

- Android 에뮬레이터에서는 `API_SERVER_URL=http://10.0.2.2:3000`
- `DEV_LOGIN=true` 이면 로그인 시트에 `의뢰인 / 디자이너 / 개발자` 시드 계정 버튼이 나옵니다 (서버 `ENABLE_DEV_LOGIN=true` 필요). 출시 빌드에서는 빼주세요.
- 기존처럼 `--dart-define-from-file=.env` 로 넘겨도 됩니다.

## 화면 구성

| 탭 | 화면 |
| --- | --- |
| 홈 | 카테고리 필터 + 의뢰 피드(무한 스크롤), 검색, 의뢰하기 FAB |
| 내 작업 | 올린 의뢰 / 지원 내역 / 맡은 작업 |
| 채팅 | 채팅 목록(안읽음 뱃지), 채팅방(3초 폴링, 시스템 메시지, 지원자 선택) |
| 나의 포마토 | 프로필·통계, 프로필 수정(역할/소개/스킬), 관심 목록, 받은 후기, 로그아웃 |

의뢰 상세는 보는 사람에 따라 하단 바가 바뀝니다 — 프리랜서: `관심 · 문의 · 지원하기`, 의뢰인: `지원자 보기 → 작업 완료 → 후기`, 작업자: `채팅 → 후기`.

## 구조

```
lib/
  core/        API 클라이언트(토큰 자동 첨부, 401 시 refresh 후 재시도), 토큰 저장소, 포맷터
  design/      Pomato Seed 디자인 시스템 (토큰 + 컴포넌트)
  data/        models, repositories
  ui/          pages, viewmodels(Riverpod), widgets
```

### Pomato Seed 디자인 시스템

당근 SEED 디자인 시스템의 구조(스케일 팔레트 → 시맨틱 토큰 → 컴포넌트)를 참고해 포마토 오렌지(`#FF5F02`)로 맞춘 자체 시스템입니다.
화면 코드는 `import 'package:pomato_flutter/design/design.dart';` 하나로 사용합니다.

- **토큰** `tokens.dart`: `PScale`(팔레트) · `PColors`(fg/bg/stroke/status 시맨틱) · `PTypo`(Pretendard 타입 스케일) · `PRadius` · `PSpace` · `PMotion`
- **컴포넌트**: `PButton`(primary/primaryLow/secondary/outline/danger/ghost × large/medium/small), `PBottomBar`, `PFab`, `PTextField`, `PChip`, `PBadge`, `PTag`, `PAvatar`, `PTabBar`, `PListTile`, `PRating`, `PEmptyState`, `showPToast`, `showPConfirm`, `showPBottomSheet`, `showPActionSheet`

## 테스트

```bash
flutter analyze
flutter test
```
