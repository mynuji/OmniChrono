# OmniChrono - Analog Watch Face

<p align="center">
  <img src="docs/screenshots/omnichrono_hero_1440x720.png" alt="OmniChrono - Analog Watch Face v1.2.2 Hero" width="100%" />
</p>

<p align="center">
  <strong>Mechanical Chronograph Style with Running, Health, Weather &amp; World Time</strong><br/>
  러닝·건강·날씨·세계 시간을 담은 아날로그 크로노그래프 워치페이스<br/>
  <sub>Version 1.2.2 · API Level 4.2.0+ · Forerunner 970 (454×454 AMOLED) &amp; 72 Garmin Devices across 12 Resolution Packs</sub>
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#english">English Guide</a> ·
  <a href="#한국어">한국어 안내</a> ·
  <a href="#faq--troubleshooting">FAQ</a> ·
  <a href="#support-the-developer--개발자-응원하기">Buy Me a Coffee ☕</a>
</p>

---

<a id="screenshots"></a>
## Screenshots — 8 Theme Presets & Multi-Language Gallery

All **8 curated one-tap presets (`P1–P8`)** at native **454×454** resolution showcasing dark/light dials, numeric & baton indices, custom hand sets, and multi-language localization:

| P1. Classic Dark (EN) | P2. White Panda (EN) | P3. Navy Gold (한국어) | P4. Champagne Blue (EN) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/store_p1_classic_dark.png" alt="P1 Classic Dark" width="195" /> | <img src="docs/screenshots/store_p2_white_panda.png" alt="P2 White Panda" width="195" /> | <img src="docs/screenshots/store_p3_navy_gold.png" alt="P3 Navy Gold" width="195" /> | <img src="docs/screenshots/store_p4_champagne_blue.png" alt="P4 Champagne Blue" width="195" /> |
| **P5. Submariner Diver (EN)** | **P6. Pilot Flieger (DE)** | **P7. British Racing (FR)** | **P8. Glacier Sport (日本語)** |
| <img src="docs/screenshots/store_p5_submariner_diver.png" alt="P5 Submariner Diver" width="195" /> | <img src="docs/screenshots/store_p6_pilot_flieger.png" alt="P6 Pilot Flieger" width="195" /> | <img src="docs/screenshots/store_p7_british_racing.png" alt="P7 British Racing" width="195" /> | <img src="docs/screenshots/store_p8_glacier_sport.png" alt="P8 Glacier Sport" width="195" /> |

> Connect IQ Store 등록용 영문/한글 소개 문구와 스크린샷 가이드는 [docs/STORE_GUIDE.md](docs/STORE_GUIDE.md)에서 확인할 수 있습니다.

---

<a id="english"></a>
## English

### Overview

**OmniChrono - Analog Watch Face** blends the tactile depth of a Swiss mechanical tri-compax chronograph with essential training and health telemetry for runners. Designed around the **Forerunner 970 (454×454 AMOLED)** and scaled across **12 resolution packs (72 Garmin watches)**, it uses a **4× supersampled hybrid rendering architecture** for detailed metallic bevels, guilloché textures, and skeleton hands.

### Dial Layout & Features

| Zone | Data & Visual Design |
| --- | --- |
| **12 o'clock Outer Arch *(Customizable)*** | **Weekly Running Distance (default)**, **Daily Steps**, **Watch Battery**, **Body Battery**, or **Off**: bold `144° → 36°` progress arc (turns emerald green at 100%+), dashed remaining track, curved radial label, and arc-aligned icon. Layers cleanly **behind** numeric hour markers (`I2/I3/I4/I6`) with a dial-matched halo; when set to `Off`, Date & Weather automatically shift upward for balanced spacing. |
| **12 o'clock Upper Center** | **Date & Live Weather**: crisp day/date (`MON 07 DEC`) paired with custom multi-state weather icons (Sun, Partly Cloudy, Cloud, Rain, Snow) and current temperature (`°C` / `°F`). |
| **9 o'clock Subdial *(Customizable)*** | **Body Battery & Recovery (default)**, **Watch Battery (+ Est. Days)**, **Stress + 24-pt Graph**, **Daily Steps**, **Weekly Run**, or **Off**: adapts track geometry automatically (`270°` gauge or `120°` top arc + 24-point shaded trend chart). |
| **3 o'clock Subdial *(Customizable)*** | **VO2 MAX + Heart Rate + 24-pt Trend (default)**, **Stress + 24-pt Trend**, **Body Battery**, **Watch Battery**, or **Off**: Garmin 5-zone VO2 MAX or 4-zone Stress color scale (`≤25` Blue Rest / `26–50` Amber Low / `51–75` Orange Med / `76+` Red High) with 24-point shaded chart. |
| **6 o'clock Subdial *(Customizable)*** | **Daily Steps + Sun (default)**, **Watch Battery + Sun**, **Body Battery + Sun**, **Sunrise / Sunset Only**, or **Off (Bi-Compax Mode)**: `200° → 340°` progress arc with dynamic goal scale and a unified dynamic **radiating half-sun Sunrise (gold ↑) / Sunset (sunset coral ↓)** indicator across every theme. |
| **7:30 Corner** | **World Dual Time (Optional)**: displays a second city/timezone (`NYC 20:09`) from **81 choices** — 45 major global cities with automatic DST rules plus `UTC-12` to `UTC+14` (including 30/45-min offsets). Completely hidden when set to `Off`. |
| **4:30 Corner *(Customizable)*** | **Battery % + BT (default)**, **BT Disconnect Only**, or **Off**: clean battery gauge + `%` readout (turns **full red** at **≤10%**) and disconnected Bluetooth alert icon — can be turned off completely when displaying Watch Battery inside a subdial. |
| **Analog Hands** | **8 Customizable Hand Styles & 6 Second Hand Styles**: choose from Skeleton Sword (`H1`), Faceted Dauphine (`H2`), Mercedes Diver (`H3`), Snowflake Sport (`H4`), Cathedral Vintage (`H5`), Modern Baton (`H6`), Syringe Chrono (`H7`), and Broad Arrow (`H8`) in **10 metallic/painted finishes** (`HC0–HC9`), paired with **6 second hand designs** (`S1–S6`) in **8 colors** (`SC1–SC8`) supporting **8Hz Smooth Sweep**, **1s Tick**, or **Off**. |

### Touch & Hold Gestures

- **Long-press 9h / 3h / 6h subdial** → Dynamically opens the native Garmin glance (`Complications.exitTo`) matching whichever data metric is assigned to that subdial (**Body Battery**, **Watch Battery**, **Stress**, **Heart Rate**, **Steps**, or **Weekly Run**). Hidden subdials fall through to hand-hide.
- **Long-press anywhere else (center / top)** → Temporarily hides all hands for **4 seconds** so you can read obstructed data clearly (tap-hold again to restore immediately)

### Performance, Battery & AMOLED AOD Optimization

> [!TIP]
> **Battery Saving Recommendation**: For longer battery life, change **Second Hand Movement** from `Smooth Sweep (8Hz)` to **`1 sec (Tick) — 1Hz`** (or turn **Show Second Hand** `Off`) in settings.

- **Single `Time.now()` per frame & Selective Subscriptions**: multi-tier TTL caching (Activity 1s with 5s HR-history fallback backoff, Battery 15s, Stress 30s, Body Battery/Language 60s, HR & Stress History 180s with 30s empty backoff, Weather/Sun/VO2 600s), **selective Complication subscriptions** (only subscribing to metrics active in current slots), automatic sunrise/sunset probe skip when the 6h subdial is hidden, and **zero-allocation 8Hz hot-loop rendering** (reusable scratch polygon buffers in `HandRenderer`, quantized 0.2° `AffineTransform` & option-dict caching, pre-resolved text colors, separate 9h/3h Stress polygons & 9h/6h step-font caches, and cached formatted strings).
- **Flash-Backed On-Demand Resources & Minimal Flash I/O**: static label/preset/timezone tables live in flash (`Rez.JsonData`) and load strictly on demand (~27 KB permanent RAM saved), `onShow()` avoids redundant settings reloads on notification/glance return, and static dial bitmaps, offscreen custom dial `BufferedBitmap`, and hand bitmaps load mutually exclusively to run comfortably inside 128 KB AMOLED and 64 KB MIP watchface limits.
- **Automatic Low-Battery Protection (≤15%)**: automatically hides the second hand, pauses the 8Hz sweep timer, and switches bright dials (`D1–D3`) to a dark power-saving dial on AMOLED displays until recharged.
- **5 Dedicated AMOLED AOD Designs (`A1–A5`, default `A5. Tactical Radar`)**: in sleep mode on AMOLED displays (`requiresBurnInProtection`), switches to a pure-black (`#000000`) standalone AOD face independent of the active watch theme — no subdials, showing clean 1px hollow hour/minute hands, trig-free 12-hour markers, date/day, and optional World Time with **8-step non-overlapping pixel shifting** (`|dx| ≥ 4px, |dy| ≥ 3px`, <2.1% lit pixels). MIP watches keep the full dial visible without the second hand.
- **Privacy & Stability**: cached GPS coordinates (for offline sunrise/sunset fallback) are quantized to coarse `0.1°` (~11 km) precision with automatic corruption recovery and strict input bounds validation.

### Customization (Garmin Connect Mobile & On-Watch Vector Icon Menu)

- **General**: UI Language (`System`, `EN`, `KO`, `JA`, `ZH`, `ES`, `DE`, `FR`), `24h` / `12h` format, `°C` / `°F`, Second Hand Movement (`8Hz Sweep` default / `1s Tick`), Show/Hide Second Hand.
- **World Time & Travel**: 81 Dual Time regions (45 DST-aware cities + full UTC offset range + Off).
- **Data Slots Studio (5 Independent Slots)**:
  - Customize **12h Top Arc**, **9h Subdial**, **3h Subdial**, **6h Subdial**, and **4:30 Corner** completely independently of Theme Presets (`P1–P8`) — including Watch Battery (with estimated days), Stress + 24-pt trend graph, Bi-Compax (`6h Off`), and clean hide options.
- **Dial & Hands Design Studio (13 Options + 8 One-Tap Presets)**:
  - **Theme Presets (`P0–P8`)**: `P0. Custom`, `P1. Classic Dark`, `P2. White Panda`, `P3. Navy Gold`, `P4. Champagne Blue`, `P5. Submariner Diver`, `P6. Pilot Flieger`, `P7. British Racing`, `P8. Glacier Sport` — presets stay reliably locked when editing data slots, world time, or goals in Garmin Connect; choose `P0. Custom` (or edit any individual design option on-watch) for full manual customization.
  - **Unified Single Color (`U0–U8`)**: Set to `U0. Off (Multi-Color)` for classic multi-color gauges, or pick one of **8 monochrome palettes** (`U1. Pure White`, `U2. Metallic Silver`, `U3. Charcoal Black`, `U4. Champagne Gold`, `U5. Tactical Orange`, `U6. Runner Cyan`, `U7. Lume Mint`, `U8. Racing Red`) to unify **all foreground elements** — 12h top arc, date, crisp monochrome vector weather icon, indices/numerals, hands & lume core, subdial rings/arcs/sparklines, 6h sun icon, and corner readouts — into one clean, uncluttered monochrome tone with automatic dial-contrast protection. Works independently of Theme Presets and restores your previous multi-color setup non-destructively when switched back to `U0. Off`.
  - **Dial & Indices**: 8 Dial Backgrounds (`D1–D8`, dark to bright white/ivory/silver), 8 Index/Numeral Designs (`I1–I8`: Baton, Arabic Full, Cardinal 12/3/6/9, Roman Classic, Diver Lume, Pilot Flieger, Sport Wedge, Minimal), and 8 Index Colors (`IC1–IC8`) with **automatic same/low-contrast dial color prevention**.
  - **Subdial Borders & Text Colors**: 8 Subdial Border Ring colors (`SR1–SR8`) and independent Top / Subdial / Bottom text color selectors (`T0–T7`, including `T0. Auto Contrast`).
  - **Hands**: 8 Hour/Minute Hand Styles (`H1–H8`), 10 Hand Colors (`HC0–HC9`), 6 Second Hand Styles (`S1–S6`), and 8 Second Hand Colors (`SC1–SC8`).
  - **Dedicated AMOLED AOD Styles (`A1–A5`)**: `A1. Dress Minimal`, `A2. Night Lume Pilot`, `A3. Bauhaus Ring`, `A4. Vintage Amber`, and `A5. Tactical Radar` (default) — completely independent of the active dial theme/preset, with miniature pure-black AOD preview icons in the on-watch menu.
  - **On-Watch Vector Swatch & Icon Menu**: color AMOLED/MIP watches display zero-PNG vector color swatches, miniature preset preview emblems, and hand/index/AOD glyphs right inside the on-watch `Menu2` settings (monochrome 64KB Instinct models support 100% of watchface rendering features and configure all options via the Garmin Connect mobile app).
- **Goals & About**: Weekly Running Goal (`5–200 km`), Daily Step Goal (`1,000–50,000`), developer info, version (`1.2.2`), and read-only GitHub link.

---

<a id="한국어"></a>
## 한국어

### 개요

**OmniChrono - Analog Watch Face**는 스위스 기계식 크로노그래프의 입체감과 러닝·건강 핵심 데이터를 하나로 통합한 Garmin Connect IQ 워치페이스입니다. **Forerunner 970 (454×454 AMOLED)**을 중심으로 설계되었으며 **12개 해상도 팩(72개 가민 기종)**에 대응합니다. **4× 슈퍼샘플링 하이브리드 렌더링**으로 메탈릭 베젤, 기요셰 패턴, 스켈레톤 바늘을 선명하게 표현합니다.

### 다이얼 구성 및 주요 기능

| 위치 | 표시 정보 및 디자인 특징 |
| --- | --- |
| **12시 외곽 아크 *(변경 가능)*** | **주간 러닝 거리(기본)** · **일일 걸음 수** · **워치 배터리** · **바디 배터리** · **끄기(숨김)**: 굵은 `144° → 36°` 달성 아크(100% 달성 시 에메랄드 그린), 미달성 점선 트랙, 곡선 라벨 및 아크 밀착 아이콘. 숫자형 시 표시(`I2/I3/I4/I6`) 선택 시 숫자 뒷편에 자동 레이어링되며, `끄기` 시 날짜·날씨 영역이 상단으로 균형 있게 정렬됩니다. |
| **12시 상단 중앙** | **날짜 & 실시간 날씨**: 선명한 요일/날짜(`MON 07 DEC` / 한글 `12/07(월)` 등 7개 언어 자동 지원) + 커스텀 날씨 아이콘(맑음·구름조금·흐림·비·눈) 및 기온(`°C` / `°F`). |
| **9시 서브다이얼 *(변경 가능)*** | **바디 배터리 & 회복 시간(기본)** · **워치 배터리(270° 게이지 + 예상 잔여일수)** · **스트레스 + 24포인트 그래프** · **일일 걸음 수** · **주간 러닝 거리** · **끄기**: 선택한 데이터 종류에 맞춰 270° 게이지 또는 120° 상단 호 + 24포인트 추이 그래프 트랙으로 자동 전환됩니다. |
| **3시 서브다이얼 *(변경 가능)*** | **VO2 MAX · 실시간 심박수 · 24포인트 추이(기본)** · **스트레스 + 24포인트 추이** · **바디 배터리** · **워치 배터리** · **끄기**: Garmin 5구간 VO2 MAX 또는 4구간 스트레스 컬러(`≤25` 블루 휴식 / `26–50` 앰버 낮음 / `51–75` 오렌지 보통 / `76+` 레드 높음)와 24포인트 면적 그래프 지원. |
| **6시 서브다이얼 *(변경 가능)*** | **일일 걸음 수 + 일출/일몰(기본)** · **워치 배터리 + 일출/일몰** · **바디 배터리 + 일출/일몰** · **일출/일몰만 표시** · **끄기(Bi-Compax 모드)**: `200° → 340°` 아크와 전 테마 공통 동적 **방사형 반원 태양 일출(골드 ↑) / 일몰(선셋 코랄 ↓)** 자동 표시. |
| **7:30 코너** | **세계 듀얼 타임 (선택)**: 전 세계 **81개 옵션** — 서머타임(DST)이 자동 반영되는 주요 45개 도시 + `UTC-12`~`UTC+14`(30/45분 단위 포함) 지원. `표시 안 함` 선택 시 깔끔하게 숨김. |
| **4:30 코너 *(변경 가능)*** | **배터리 % + 블루투스(기본)** · **블루투스 끊김만** · **끄기**: 10% 이하 빨간색 경고 표시와 연결 끊김 아이콘을 제공하며, 서브다이얼에 워치 배터리를 배치했을 때 깔끔하게 숨길 수 있습니다. |
| **아날로그 바늘** | **시침·분침 8종 & 초침 6종 풀 커스터마이징**: 스켈레톤 소드(`H1`), 도핀(`H2`), 메르세데스 다이버(`H3`), 스노우플레이크(`H4`), 캐시드럴(`H5`), 모던 바톤(`H6`), 시린지(`H7`), 브로드 애로우(`H8`) 8종 × **10가지 색상(`HC0–HC9`)** 및 **초침 6종(`S1–S6`) × 8가지 색상(`SC1–SC8`)** 조합, **8Hz 부드러운 스윕 / 1초 틱 / 숨김** 지원. |

### 터치 길게 누르기 (Touch & Hold)

- **9시 / 3시 / 6시 서브다이얼 길게 누르기** → 각 슬롯에 현재 배치된 데이터 종류에 맞는 가민 기본 상세 위젯(`Complications.exitTo`)을 동적으로 실행 (**바디 배터리 · 워치 배터리 · 스트레스 · 심박수 · 걸음 수 · 주간 러닝 거리**). 숨김 처리된 슬롯은 바늘 숨김 토글로 동작합니다.
- **그 외 영역(중앙·상단 등) 길게 누르기** → 바늘에 가려진 데이터를 볼 수 있도록 **4초간 시침·분침·초침 일시 숨김** (다시 길게 누르면 즉시 복귀)

### 데이터 슬롯 & 디자인 커스터마이징

- **5개 데이터 슬롯 풀 커스터마이징**: **12시 상단 아크**, **9시/3시/6시 서브다이얼**, **4:30 코너 표시**를 활성 테마 프리셋(`P1–P8`)과 완전히 독립적으로 자유 조합할 수 있습니다. 워치 배터리(예상 잔여일수 포함), 스트레스 + 24포인트 그래프, 일출/일몰 전용, Bi-Compax(6시 숨김), 4:30 코너 숨김 등을 지원합니다.
- **원터치 테마 프리셋 (`P0–P8`)**: `P1. 클래식 다크`~`P8. 글래시어 스포츠` 프리셋 선택 시 11개 디자인·색상 항목이 자동 적용되며, 이후 데이터 슬롯·세계시간·목표 등 다른 설정을 변경해도 프리셋 테마가 그대로 유지됩니다 (`P0. 사용자 지정` 선택 또는 워치 내 개별 항목 수정 시 자유 조합 가능).
- **통합 단일 색상 (`U0–U8`, 미니멀 단색 모드)**: 기본 멀티 컬러(`U0. 끄기`) 외에 **8가지 단색 팔레트**(`U1. 퓨어 화이트`, `U2. 메탈릭 실버`, `U3. 차콜 블랙`, `U4. 샴페인 골드`, `U5. 택티컬 오렌지`, `U6. 러너 시안`, `U7. 루미 민트`, `U8. 레이싱 레드`)를 선택하면 12시 상단 아크·날짜·단색 벡터 날씨 아이콘·눈금/숫자·시침/분침/초침·서브다이얼 링/게이지/추이 그래프·일출/일몰 아이콘·코너 표시까지 **전경 전체를 깔끔한 단일 톤으로 통일**합니다. 배경색과의 명암 충돌을 자동 보호하며, `U0. 끄기`로 되돌리면 기존 프리셋/멀티 컬러 설정이 손상 없이 복원됩니다.
- **바탕화면 & 시간·분 눈금/숫자**: 어두운 톤부터 밝은 화이트·아이보리·실버까지 **바탕화면 8종(`D1–D8`)**, 눈금/숫자 디자인 **8종(`I1–I8`)**, 눈금 색상 **8종(`IC1–IC8`)** 지원. **바탕화면과 동일·저대비 눈금 색상은 자동 차단 및 고대비 보정**됩니다.
- **서브다이얼 테두리 & 구역별 글자 색상**: 서브다이얼 테두리 링 **8종(`SR1–SR8`)**과 상단·서브다이얼·하단 3개 영역별 독립 글자 색상(`T0. 자동 대비` 포함 8종)을 개별 지정할 수 있습니다.
- **독립형 AMOLED 전용 AOD 디자인 5종 (`A1–A5`, 기본값 `A5. 택티컬 레이더`)**: 활성 테마·프리셋과 완전히 분리된 순수 블랙(`#000000`) 전용 AOD 화면(`A1. 드레스 미니멀`, `A2. 나이트 야광 파일럿`, `A3. 바우하우스 링`, `A4. 빈티지 앰버`, `A5. 택티컬 레이더`)을 설정에서 선택할 수 있습니다. 서브다이얼과 초침 없이 **시침·분침 + 날짜/요일 + 세계시간**만 1px 저휘도로 표시합니다.
- **시계 내 벡터 색상 스와치·아이콘 설정 메뉴**: 컬러 AMOLED/MIP 시계에서는 워치 본체 설정(`Menu2`)에서 PNG 이미지 없이 순수 벡터 원형 색상 스와치, 프리셋 미니어처 엠블럼, 바늘/눈금/AOD 아이콘을 보며 직관적으로 선택할 수 있습니다 (64KB 단색 Instinct 모델은 모든 5개 슬롯 렌더링을 지원하며 Garmin Connect 모바일 앱에서 설정 가능).

### 성능 · 배터리 · AMOLED AOD · 보안 최적화

> [!TIP]
> **배터리 절약 권장 설정**: 배터리를 더 오래 사용하려면 설정에서 **초침 이동 방식**을 `부드러운 이동 (8Hz)` 대신 **`1초 단위 (1Hz)`**로 변경해 사용하세요. (초침을 `숨김`으로 설정하면 배터리를 더욱 절약할 수 있습니다.)

- **멀티 티어 TTL 캐싱 · 선택적 Complication 구독 · 8Hz 제로 할당**: 프레임당 `Time.now()` 1회 호출, 센서별 최적 갱신 주기(활동 1초·심박 폴백 5초 백오프 · 배터리 15초 · 스트레스 30초 · 바디배터리/언어 60초 · 심박/스트레스 이력 180초 · 날씨/일출일몰/VO2 600초), **활성 슬롯에 필요한 Complication만 선택 구독**, 6시 숨김 시 일출/일몰 조회 자동 스킵, `HandRenderer` 스크래치 버퍼 및 0.2° 양자화 변환행렬·좌/우 분리 스트레스 폴리곤·문자열 캐싱으로 8Hz 중 불필요한 힙 할당을 제거했습니다.
- **플래시 기반 온디맨드 리소스(`Rez.JsonData`) & 플래시 I/O 최소화**: 정적 라벨·프리셋·다국어·46개 도시 시간대 테이블을 플래시 온디맨드 리소스로 분리해 상시 RAM 점유를 ~27 KB 절감하고, `onShow()` 중복 설정 재로드를 제거했으며, 정적/커스텀 다이얼·바늘 비트맵을 상호 배타적으로 관리해 128KB AMOLED와 64KB MIP 전 기종에서 안정적으로 동작합니다.
- **저배터리 자동 보호 (15% 이하)**: 배터리가 15% 이하로 떨어지면 초침과 8Hz 스윕 타이머를 자동 중단하고, AMOLED 기기에서 밝은 다이얼(`D1–D3`) 사용 시 다크 절전 다이얼로 자동 전환합니다.
- **AMOLED 번인 방지 전용 AOD (5종 선택)**: 절전 모드 진입 시 순수 블랙 배경 + 1px 중공 아웃라인(점등 면적 2.1% 미만) + 삼각함수 없는 12시 마커 + 매분 **X ≥ 4px, Y ≥ 3px 8단계 비중첩 픽셀 시프트**를 적용합니다. MIP 디스플레이 기기는 초침만 숨긴 채 전체 다이얼을 유지합니다.
- **프라이버시 & 안정성**: 오프라인 일출/일몰 계산용 마지막 위치는 `0.1°`(약 11 km) 단위로 거칠게 양자화해 저장하며, 모든 설정·센서 입력에 범위 검증과 예외 처리를 적용했습니다.

---

### Supported Devices & Architecture / 지원 기기 및 구조

- **Minimum API Level**: `4.2.0`
- **Supported Models (72 devices)**: Forerunner 970 / 965 / 955 / 570 / 265 / 255 / 170 / 165, Fenix 9 / 8 / 7 / E series, Epix (Gen 2) / Pro, Enduro 3 / 4, MARQ Gen 2 / 3, Descent Mk3 / G2, Approach S72 / S70 / S50, Venu 4 / 3 / 2 / Sq 2 / X1, Vivoactive 6 / 5, Instinct 3 / E / Crossover AMOLED.
- **12 Resolution Packs**: Round (`454`, `416`, `390`, `360`, `280`, `260`, `240`, `218`), Rectangle (`448×486`, `320×360`), Instinct (`176×176`).

```text
OmniChrono/
├── manifest.xml                 # 72 supported devices, permissions, languages
├── monkey.jungle                # Resource & source configuration
├── source/
│   ├── OmniChronoApp.mc       # App lifecycle, settings reload, shutdown cleanup
│   ├── OmniChronoView.mc      # Hybrid renderer, 8Hz sweep, AOD, Touch & Hold
│   ├── OmniChronoDelegate.mc  # Long-press gesture delegate
│   ├── ThemeConfig.mc         # 8 presets, color palettes, dial/index contrast guard
│   ├── DialRenderer.mc        # Dynamic dial, 8 index/numeral styles, top numeric overlay
│   ├── HandRenderer.mc        # Zero-allocation 8 hand styles & 6 second hand styles
│   ├── SettingsIcons.mc       # Pure-vector color swatches, preset emblems & design glyphs
│   ├── DataManager.mc         # TTL-cached sensors, VO2 MAX, weather, sun, 81 timezones
│   └── SettingsMenu.mc        # On-watch Menu2 customization UI (vector icons + Data Slots)
├── resources/json/data.xml    # Flash-backed on-demand JSON lookup tables (labels, presets, zones)
├── resources*/                # 12 resolution asset packs + custom BMFonts + localization
├── docs/
│   ├── STORE_GUIDE.md           # Connect IQ Store listing & visual guide (EN/KO)
│   └── screenshots/             # Hero banner (1440×720) & <150 KB store-optimized preset screenshots (P1–P8)
└── tools/
    ├── generate_assets.swift    # macOS CoreGraphics/CoreText 4× supersampled asset generator
    └── generate_assets.sh       # Automated multi-resolution build wrapper
```

### Build & Development / 빌드 방법

1. Install the **Monkey C (Garmin Connect IQ)** VS Code extension and Connect IQ SDK **4.2.0+**.
2. Open the project in VS Code and run `Monkey C: Build Current Project` / `Run` targeting `fr970` (or any supported device in `manifest.xml`).
3. To regenerate all 12 resolution packs (`dial_bg.png`, hands, icons, custom BMFonts) on macOS:
   ```bash
   ./tools/generate_assets.sh
   ```

---

<a id="faq--troubleshooting"></a>
## FAQ & Troubleshooting / 자주 묻는 질문

- **Sunrise/Sunset shows `--:--` or wrong location? / 일출·일몰이 표시되지 않거나 위치가 다를 때**
  - Start any GPS activity outdoors for a few seconds so your watch acquires a fresh GPS fix (or sync weather via Garmin Connect). In the Simulator, use `Simulation → Set Position`.
  - 실외에서 GPS 활동을 잠깐 시작해 위성 수신을 한 번 완료하거나 Garmin Connect 앱과 날씨를 동기화하면 현재 위치 기준으로 자동 계산됩니다.
- **VO2 MAX doesn't appear? / VO2 MAX가 표시되지 않을 때**
  - Requires at least one recorded outdoor running or cycling activity on the watch so Garmin calculates your VO2 MAX (`Complications` / `UserProfile`).
  - 워치에 야외 러닝 또는 사이클링 기록이 1회 이상 누적되어 가민 VO2 MAX가 산출되면 자동으로 표시됩니다.
- **How to maximize battery life? / 배터리를 더 오래 쓰고 싶을 때**
  - Switch `Second Hand Movement` to **`1 sec (Tick)` (1Hz)** (or set `Show Second Hand` to `Off`) in Garmin Connect or on-watch settings. Even in `8Hz Smooth Sweep` mode, the second hand and 8Hz sweep timer automatically pause below 15% battery.
  - 배터리 절약을 위해 설정에서 `초침 이동 방식`을 **`1초 단위 (1Hz)`**로 변경해 사용하거나 `초침 표시`를 `숨김`으로 설정하세요. `8Hz 부드러운 스윕` 사용 중에도 배터리 15% 이하에서는 초침과 8Hz 타이머가 자동 중단됩니다.

### Changelog

- **v1.2.2**:
  - Added **`[Design] Unified Single Color` (`U0–U8`)** based on user feedback for a cleaner, less cluttered monochrome look: choose from 8 curated single-color tones (`U1. Pure White`, `U2. Metallic Silver`, `U3. Charcoal Black`, `U4. Champagne Gold`, `U5. Tactical Orange`, `U6. Runner Cyan`, `U7. Lume Mint`, `U8. Racing Red`) to unify **all foreground elements** — 12h top arc & label, date & monochrome vector weather icon, indices/numerals, hour/minute/second hands & lume core, subdial rings/arcs/sparklines, 6h radiating sun icon, and corner readouts — into one harmonious monochrome palette.
  - Added automatic **dial-vs-unified-color contrast guard** (`diff < 55`, including during AMOLED low-battery dark dial override) and on-watch `Menu2` vector swatch selection; works completely independently of Theme Presets (`P1–P8`) and restores multi-color settings non-destructively when switched back to `U0. Off`.
- **v1.2.1**:
  - Unified the 6 o'clock Sunrise/Sunset indicator across **all themes (`P1–P8` & custom)** by removing the baked static icon from `dial_bg.png` across all 12 resolution packs and rendering a single dynamic **5-ray radiating half-sun vector icon** (two-tone glowing dome + horizon + dynamic sunrise-gold / sunset-coral palette + directional up/down arrow) in `OmniChronoView.mc` for both standard and Sun-Only modes.
  - Deep **battery & stability optimizations**: selective Complication subscriptions for only active data slots (avoiding idle Stress/VO2 callbacks), removed redundant `reloadSettings()` flash reads in `onShow()`, zero-allocation 8Hz string/polygon caches across all new slots (including separate 9h/3h Stress polygon & 9h/6h step-font caches), trig-free AOD 12-hour markers, and automatic sunrise/sunset probe skip when 6h subdial is hidden.
  - Optimized all 8 Connect IQ Store preset screenshots (`454×454`) and `500×500` cover image to strictly under **150 KB** while preserving crisp PNG quality.
- **v1.2.0**:
  - Added **Full 5-Slot Data Customization** completely independent of Theme Presets (`P1–P8`) across both Garmin Connect app settings and on-watch `Menu2`:
    - **12h Top Arc (`TopArcMode`)**: Weekly Run Distance (default), Daily Steps, Watch Battery, Body Battery, or Off (date & weather shift cleanly upward when hidden).
    - **9h Subdial (`Sub9Data`)**: Body Battery (default), Watch Battery (270° gauge + estimated days remaining), Stress + 24-pt Trend Graph, Daily Steps, Weekly Run, or Off.
    - **3h Subdial (`Sub3Data`)**: Heart Rate + VO2 MAX (default), Stress + 24-pt Trend Graph, Body Battery, Watch Battery, or Off.
    - **6h Subdial (`Sub6Data`)**: Daily Steps + Sun (default), Watch Battery + Sun, Body Battery + Sun, Sunrise / Sunset Only, or Off (Bi-Compax mode).
    - **4:30 Corner (`CornerRightMode`)**: Battery % + BT (default), BT Disconnect Only, or Off.
  - Upgraded **Touch & Hold (`Complications.exitTo`)** to dynamically launch the native Garmin glance matching each subdial's active data type (including Watch Battery, Stress, Weekly Run, Body Battery, Heart Rate, and Steps).
  - Fixed Theme Preset persistence when editing non-design settings (e.g., 12h Top Arc or subdials) from Garmin Connect Mobile / Simulator so active presets (`P1–P8`) are never overwritten by stale form defaults.
  - Migrated static label, preset, multilingual date, and 46-city world time tables to flash-backed on-demand `Rez.JsonData` ([resources/json/data.xml](resources/json/data.xml)), saving **~27 KB of permanent watchface RAM** across all 128 KB AMOLED and 64 KB MIP watches.
- **v1.1.1**:
  - Added **5 standalone AMOLED AOD designs (`A1–A5`)** completely independent of the active watch face theme/presets (`A5. Tactical Radar` as default, plus `A1. Dress Minimal`, `A2. Night Lume Pilot`, `A3. Bauhaus Ring`, `A4. Vintage Amber`) featuring clean 1px hollow hour/minute hands, date/day, and optional World Time with zero subdials and <2.1% lit pixels.
  - Added `[Design] AOD Style` to both Connect IQ app settings and the on-watch vector-icon `Menu2` settings with dedicated miniature pure-black AOD preview glyphs.
  - Upgraded AMOLED AOD burn-in pixel shifting to an 8-step non-overlapping pattern (`|dx| ≥ 4px, |dy| ≥ 3px` every minute) and gated AMOLED AOD rendering cleanly via `(:iconMenu)` to keep 64KB monochrome MIP Instinct models well within memory limits.
- **v1.1.0**:
  - Added full **Dial & Hands Design Studio**: 8 one-tap Theme Presets (`P1–P8` + `P0. Custom`), 8 Dial Backgrounds (`D1–D8`), 8 Index/Numeral Designs (`I1–I8`), 8 Index Colors (`IC1–IC8`) with automatic dial-contrast conflict prevention, 8 Subdial Border Rings (`SR1–SR8`), independent Top/Subdial/Bottom Text Colors (`T0–T7`), 8 Hour/Minute Hand Styles (`H1–H8`) × 10 Hand Colors (`HC0–HC9`), and 6 Second Hand Styles (`S1–S6`) × 8 Second Hand Colors (`SC1–SC8`).
  - Added **zero-PNG vector color swatches, miniature preset emblems, and design glyphs** to the on-watch `Menu2` settings (`WatchUi.IconMenuItem` + `WatchUi.Drawable`) for all color AMOLED/MIP models, with `excludeAnnotations` compact text-menu fallback for 64KB monochrome Instinct watches.
  - Layered the 12 o'clock weekly running distance arc cleanly **behind** numeric hour markers (`I2/I3/I4/I6`) with a dial-matched halo.
  - Deep **8Hz battery & memory optimizations**: zero-allocation scratch polygon buffers in `HandRenderer`, trig-free top numeric overlay, 0.2° quantized `AffineTransform` & option-dict caching, pre-resolved text colors, dynamic unused-bitmap unloading, 5s HR-history fallback backoff, and ≤15% low-battery second-hand hide + AMOLED dark dial override.
- **v1.0.8**: Made the GitHub URL (`DevWebsite`) setting read-only (`readonly="true"`) in Connect IQ app settings.
- **v1.0.7**: Replaced read-only divider rows with clean category prefixes (`[General]`, `[World Time]`, `[Style/Goals]`, `[About]`) in Connect IQ app settings for a cleaner native layout.
- **v1.0.6**: Added read-only visual section headers (`General`, `World Time & Travel`, `Style & Goals`, `About / Developer`) to the flattened Connect IQ app settings screen for improved readability.
- **v1.0.5**: Flattened Connect IQ app settings (`settings.xml`) to avoid `<group>` navigation state resets on mobile/simulator, added on-device settings submenus with focus restoration, unified Runner Cyan color value (`0x00BFFF`), and auto-synced About metadata on app startup.
- **v1.0.4**: Initial release — hybrid 4× supersampled chronograph dial, 3 interactive subdials (Body Battery, HR/VO2 MAX, Steps/Sun), bold weekly running goal arch with tangent-rotated icon, 81-zone World Dual Time, Touch & Hold shortcuts + 4s hand-hide, AMOLED burn-in protected AOD, and 72-device multi-resolution support.

---

<a id="support-the-developer--개발자-응원하기"></a>
## Support the Developer / 개발자 응원하기 ☕

### English

**OmniChrono - Analog Watch Face** is developed and maintained with care for fellow runners and Garmin enthusiasts, completely free to use.
If you enjoy using OmniChrono, you can support future updates through any of the options below (click or scan a QR code):

| Ko-fi | Buy Me a Coffee | PayPal.me |
| :---: | :---: | :---: |
| <a href="https://ko-fi.com/nujijjang"><img src="docs/screenshots/kofi_qr.png" alt="Ko-fi QR code" width="180" /></a> | <a href="https://buymeacoffee.com/nuji"><img src="docs/screenshots/buymeacoffee_qr.png" alt="Buy Me a Coffee QR code" width="180" /></a> | <a href="https://paypal.me/nuji99"><img src="docs/screenshots/paypal_qr.png" alt="PayPal.me QR code" width="180" /></a> |
| [ko-fi.com/nujijjang](https://ko-fi.com/nujijjang) | [buymeacoffee.com/nuji](https://buymeacoffee.com/nuji) | [paypal.me/nuji99](https://paypal.me/nuji99) |

> Thank you so much for your support, feedback, and happy running!

---

### 한국어

**OmniChrono - Analog Watch Face**는 러너와 가민 사용자분들을 위해 정성껏 만들고 무료로 공유하는 워치페이스입니다.
OmniChrono가 마음에 드셨다면 아래 링크 클릭 또는 QR 코드 스캔으로 다음 업데이트를 응원하실 수 있습니다.

| Ko-fi | Buy Me a Coffee | PayPal.me |
| :---: | :---: | :---: |
| <a href="https://ko-fi.com/nujijjang"><img src="docs/screenshots/kofi_qr.png" alt="Ko-fi QR 코드" width="180" /></a> | <a href="https://buymeacoffee.com/nuji"><img src="docs/screenshots/buymeacoffee_qr.png" alt="Buy Me a Coffee QR 코드" width="180" /></a> | <a href="https://paypal.me/nuji99"><img src="docs/screenshots/paypal_qr.png" alt="PayPal.me QR 코드" width="180" /></a> |
| [ko-fi.com/nujijjang](https://ko-fi.com/nujijjang) | [buymeacoffee.com/nuji](https://buymeacoffee.com/nuji) | [paypal.me/nuji99](https://paypal.me/nuji99) |

> 사용해 주시고 응원해 주셔서 진심으로 감사합니다. 즐겁고 안전한 러닝 되세요!
