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

## 브랜드

| | |
| --- | --- |
| 심볼 | 넓적한 토마토 + 잎 2장 + 꼭지 + 선 3개짜리 얼굴. 오른쪽 아래 단색 그늘이 유일한 입체 표현 |
| 라틴 워드마크 `pomato` | 획 두께 22 · x-height 100 의 둥근 모노라인. 첫 `o` 가 심볼이고 잎이 어센더처럼 솟는다 |
| 한글 워드마크 `포마토` | 같은 모노라인 규칙(획 17)으로 설계 — 라틴과 한 가족 |
| 색 | 오렌지 `#FF5F02` · 그늘 `#E04F00` · 잎 `#2DB864/#1F8F4C` · 잉크 `#2A1810` · 피치 `#FFE8D6` |
| 반전 | 오렌지 배경 위: 흰 몸통 + 오렌지 얼굴 + 흰 글자 |

- **단일 소스**: `tool/brand/build_brand.py` 가 `assets/brand/*.svg`(심볼, 워드마크, 앱 아이콘)와 앱에서 쓰는 `lib/design/brand/brand_paths.g.dart` 를 함께 생성합니다. 로고를 고치면 스크립트 한 번으로 둘 다 갱신됩니다.
- **위젯**: `PBrandSymbol`, `PWordmark(script: latin|hangul, animate:)`, `PLogoLockup`. `animate` 면 획이 순서대로 쓰이고 심볼이 탄성 있게 튀어나옵니다.
- **앱 아이콘**: `assets/icons/launch/app_icon.png`(피치 배경) → `dart run flutter_launcher_icons`.

**마스코트 '포마토'** (`PMascot`): 심볼과 같은 도형 + 짧은 팔 + 밝은 배·제스처 선.

- 표정 7종 `happy / wink / cheer / wow / sad / sleepy / love`
- 포즈 6종 `idle / wave / cheer / float / rest(엎드려 쉬기 + Z) / peek(가장자리에 손 걸치고 빼꼼)`
- 소품 `glasses`(제안·분석) / `headphones`(작업 중, 음표)

**캐릭터가 이끄는 UX**

| 위치 | 포마토 |
| --- | --- |
| 홈 '포마토의 제안' 카드 | 안경 쓰고 손 흔들며 지금 할 일을 제안 (비로그인 → 로그인, 대기 중인 지원서, 진행 중 작업, 스킬 미등록, 마감 임박, 첫 의뢰). 닫기 가능 |
| 로그인 시트 | 시트 윗가장자리를 붙잡고 빼꼼 |
| 의뢰 상세 | 모집중 손 흔들기 · 진행중 헤드폰 작업 · 완료 만세 · 마감 엎드려 쉬기 |
| 후기 작성 | 별점에 따라 표정/포즈가 실시간 반응 (0 기다림 → 5 하트 눈 만세) |
| 빈 채팅 | 엎드려 기다리기 "포마토는 여기서 기다리고 있을게요" |
| 채팅 시스템 메시지 | 포마토가 직접 전달 |

## 모션

| 위치 | 모션 |
| --- | --- |
| 스플래시 | 심볼이 떨어져 바운스·착지 스쿼시 → 워드마크 획 쓰기 → 태그라인 → 원형 리빌로 랜딩 |
| 랜딩 | 구름 2겹 패럴랙스, 반짝이, 둥실 떠서 기우는 포마토, 3.6초마다 헤드라인·표정·포즈 교체, 순차 등장 |
| 목록 | 의뢰·채팅·지원서·내 작업 스태거 등장 (한 번 본 항목은 재생 안 함) |
| 인터랙션 | 플랫 버튼이 엣지 위로 눌림, 탭 아이콘 튕김, 관심 하트 버스트, 새 채팅 메시지 팝인 |
| 축하 | 의뢰 등록·지원·선택·완료·후기 시 포마토 점프 + 색종이 (`showPCelebrate`) |
| 로딩/빈 화면 | 점프하는 포마토, 손 흔드는 포마토 |

모든 모션은 시스템의 '동작 줄이기' 설정을 따릅니다.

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
