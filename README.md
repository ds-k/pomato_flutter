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

### Pomato Glass 디자인 시스템

**두 개의 계층**으로 나뉩니다.

| 계층 | 대상 | 표현 |
| --- | --- | --- |
| 내비게이션 | 내비 버튼, 탭바, 시트, 다이얼로그, 토스트, 채팅 입력/헤더 | iOS 26 Liquid Glass |
| 캔버스 | 버튼, 칩, 세그먼트, 썸네일, 아바타, 히어로, 말풍선, 일러스트 | 플랫 단색 + 블러 없는 하드 엣지(`PEdge`) |

**마스코트 '포마토'** (`PMascot`, `assets/images/logo/pomato_mascot.svg`): 감자처럼 울퉁불퉁한 토마토. 몸통·그늘·잎 3톤 + 얼굴만으로 그려 16px 에서도 읽힙니다. 표정 7종(`happy/wink/cheer/wow/sad/sleepy/love`)으로 빈 화면·에러·의뢰 상태·채팅 안내를 표현하고, `animate: true` 면 통통 튀며 눈을 깜빡여 로딩/작업 중임을 알립니다(시스템 '동작 줄이기' 설정 존중).

포마토 오렌지(`#FF5F02`) × **iOS 26 Liquid Glass** 스타일의 자체 디자인 시스템입니다. 라이트/다크 모드를 지원하고(나의 포마토 → 화면), 모든 화면은 `import 'package:pomato_flutter/design/design.dart';` 하나로 사용합니다.

- **재질 `PGlass`**: 배경 blur + 채도 증폭(vibrancy) + 위→아래 광택 + 빛을 받는 스펙큘러 림 + 부유 그림자. 셰이더 없이 만들어 Impeller / Skia / Web 모두에서 동작합니다. `regular / clear / tinted` 3가지.
- **레이아웃**: `PScaffold` — 투명 내비게이션 바 위에 떠 있는 유리 버튼, 스크롤 엣지 페이드, Large Title, 떠 있는 하단 액션바. 콘텐츠는 바 아래까지 흐르고, 여백은 MediaQuery padding 으로 전달됩니다(직접 padding 을 줄 땐 `PListView`).
- **내비게이션**: `PFloatingTabBar` — 떠 있는 유리 캡슐 + 미끄러지는 선택 렌즈 + 분리된 원형 액션 버튼(의뢰하기).
- **토큰** `tokens.dart`: `PScale` → `PPalette`(라이트/다크 시맨틱, `context.p`) · `PTypo`(iOS 타입 스케일) · `PRadius`(동심원 코너) · `PSpace` · `PMotion`
- **컴포넌트**: `PButton`(primary 유리/glass/tinted/secondary/plain/destructive, 캡슐), `PGlassIconButton`, `PPressable`(눌림 탄성 + 햅틱), `PTextField`, `PChip`, `PSegmented`, `PCheck`, `PBadge`, `PTag`, `PAvatar`, `PCard`, `PListGroup`/`PListRow`, `PEmptyState`, `PErrorState`, `showPToast`(상단 유리 캡슐), `showPConfirm`, `showPSheet`(플로팅 유리 시트), `showPActionSheet`

> 렌즈처럼 빛이 굴절되는 효과는 Impeller 전용 셰이더가 필요해 넣지 않았습니다. 필요하면 iOS 에서만 `liquid_glass_renderer` 로 `PGlass` 내부를 교체하면 됩니다.

### 버전

Flutter 3.50 / Dart 3.14 · Riverpod 3 · google_sign_in 7 · sign_in_with_apple 8 · flutter_secure_storage 11 · material_ui / cupertino_ui (Flutter 3.47+ 에서 분리된 공식 패키지)

Google 로그인(google_sign_in 7)은 서버가 검증하는 Web Client ID 가 필요합니다: `--dart-define=GOOGLE_SERVER_CLIENT_ID=...` (iOS 는 `GOOGLE_IOS_CLIENT_ID` 또는 Info.plist 의 GIDClientID).

## 테스트

```bash
flutter analyze
flutter test
```
