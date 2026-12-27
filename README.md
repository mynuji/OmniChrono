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
  <a href="#customization-catalog">Design &amp; Color Catalog</a> ·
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
- **통합 단일 색상 (`U0–U8`, 미니멀 단색 모드)**: 기본 멀티 컬러(`U0. 끄기`) 외에 **8가지 단색 팔레트**(`U1. 퓨어 화이트`, `U2. 메탈릭 실버`, `U3. 차콜 블랙`, `U4. 샴페인 골드`, `U5. 택티컬 오렌지`, `U6. 러너 시안`, `U7. 야광 민트`, `U8. 레이싱 레드`)를 선택하면 12시 상단 아크·날짜·단색 벡터 날씨 아이콘·눈금/숫자·시침/분침/초침·서브다이얼 링/게이지/추이 그래프·일출/일몰 아이콘·코너 표시까지 **전경 전체를 깔끔한 단일 톤으로 통일**합니다. 배경색과의 명암 충돌을 자동 보호하며, `U0. 끄기`로 되돌리면 기존 프리셋/멀티 컬러 설정이 손상 없이 복원됩니다.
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

<a id="customization-catalog"></a>
## Design &amp; Color Visual Catalog / 설정 디자인·색상 비주얼 카탈로그

Garmin Connect 앱 설정 및 워치 내 설정 메뉴(`Menu2`) 순서 그대로, 자유롭게 조합할 수 있는 **11개 디자인·색상·AOD 카테고리(총 86종)**의 실제 렌더링 프리뷰와 코드별 안내입니다.

> **빠른 이동**: [1. 통합 단일 색상 (`U0–U8`)](#cat-unified) · [2. 바탕화면 (`D1–D8`)](#cat-dial) · [3. 눈금/숫자 (`I1–I8`)](#cat-index) · [4. 눈금 색상 (`IC1–IC8`)](#cat-index-color) · [5. 서브다이얼 링 (`SR1–SR8`)](#cat-subring) · [6. 글자 색상 (`T0–T7`)](#cat-text) · [7. 시·분침 (`H1–H8`)](#cat-hand) · [8. 시·분침 색상 (`HC0–HC9`)](#cat-hand-color) · [9. 초침 (`S1–S6`)](#cat-second) · [10. 초침 색상 (`SC1–SC8`)](#cat-second-color) · [11. AMOLED AOD (`A1–A5`)](#cat-aod)

<a id="cat-unified"></a>
### 1. 통합 단일 색상 (`U0–U8` · Unified Single Color)

> 활성화(`U1–U8`) 시 **상단 아크·날짜·단색 벡터 날씨 아이콘·눈금·바늘·야광 코어·서브다이얼 링/게이지/그래프·일출/일몰·코너 표시 전체**를 하나의 조화로운 단색 톤으로 통일합니다. 배경과 명암 충돌 시 자동 보정되며, `U0` 선택 시 기존 멀티 컬러로 즉시 복원됩니다.

| <img src="docs/catalog/u0.png" alt="U0 Off Multi-Color" width="145" /> | <img src="docs/catalog/u1.png" alt="U1 Pure White" width="145" /> | <img src="docs/catalog/u2.png" alt="U2 Metallic Silver" width="145" /> |
| :---: | :---: | :---: |
| **`U0. 끄기 (멀티 컬러)` *(기본)***<br/>`Off (Multi-Color)`<br/><sub>각 지표별 고유 컬러 게이지·컬러 아이콘 유지</sub> | **`U1. 퓨어 화이트`**<br/>`Pure White` (`#F4F7FA`)<br/><sub>다크 다이얼 위 가장 선명한 고대비 화이트 모노</sub> | **`U2. 메탈릭 실버`**<br/>`Metallic Silver` (`#CBD5E1`)<br/><sub>차분하고 고급스러운 스틸 실버 원톤</sub> |
| <img src="docs/catalog/u3.png" alt="U3 Charcoal Black" width="145" /> | <img src="docs/catalog/u4.png" alt="U4 Champagne Gold" width="145" /> | <img src="docs/catalog/u5.png" alt="U5 Tactical Orange" width="145" /> |
| **`U3. 차콜 블랙`**<br/>`Charcoal Black` (`#141923`)<br/><sub>화이트·아이보리·아이스 등 밝은 바탕 전용 딥 모노</sub> | **`U4. 샴페인 골드`**<br/>`Champagne Gold` (`#E2C174`)<br/><sub>은은한 럭셔리 드레스 워치 감성의 골드 원톤</sub> | **`U5. 택티컬 오렌지`**<br/>`Tactical Orange` (`#FF7A1A`)<br/><sub>강렬한 아웃도어·러닝 가시성의 오렌지 원톤</sub> |
| <img src="docs/catalog/u6.png" alt="U6 Runner Cyan" width="145" /> | <img src="docs/catalog/u7.png" alt="U7 Lume Mint" width="145" /> | <img src="docs/catalog/u8.png" alt="U8 Racing Red" width="145" /> |
| **`U6. 러너 시안`**<br/>`Runner Cyan` (`#38BDF8`)<br/><sub>시원하고 하이테크한 스카이 시안 원톤</sub> | **`U7. 야광 민트`**<br/>`Lume Mint` (`#6EE7B7`)<br/><sub>야간 야광(Super-LumiNova) 느낌의 민트 원톤</sub> | **`U8. 레이싱 레드`**<br/>`Racing Red` (`#F85149`)<br/><sub>모터스포츠 계기판 감성의 스포티 레드 원톤</sub> |

<a id="cat-dial"></a>
### 2. 시계 바탕화면 색상 (`D1–D8` · Dial Background Colors)

| <img src="docs/catalog/d1.png" alt="D1 Polar White" width="125" /> | <img src="docs/catalog/d2.png" alt="D2 Champagne Silver" width="125" /> | <img src="docs/catalog/d3.png" alt="D3 Glacier Ice" width="125" /> | <img src="docs/catalog/d4.png" alt="D4 Warm Titanium" width="125" /> |
| :---: | :---: | :---: | :---: |
| **`D1. 폴라 화이트`**<br/>`Polar White` (`#F3F5F8`)<br/><sub>밝고 깔끔한 판다 다이얼 화이트</sub> | **`D2. 샴페인 실버`**<br/>`Champagne Silver` (`#E7E0D0`)<br/><sub>따뜻한 아이보리 샴페인 톤</sub> | **`D3. 글레이셔 아이스`**<br/>`Glacier Ice` (`#D4E4F2`)<br/><sub>청량한 스카이 아이스 블루</sub> | **`D4. 티타늄 그레이`**<br/>`Warm Titanium` (`#434A54`)<br/><sub>무광 건메탈 티타늄 그레이</sub> |
| <img src="docs/catalog/d5.png" alt="D5 Deep Navy" width="125" /> | <img src="docs/catalog/d6.png" alt="D6 Racing Green" width="125" /> | <img src="docs/catalog/d7.png" alt="D7 Burgundy Wine" width="125" /> | <img src="docs/catalog/d8.png" alt="D8 Obsidian Black" width="125" /> |
| **`D5. 마린 네이비`**<br/>`Deep Navy` (`#0F1F3D`)<br/><sub>깊은 심해 블루 네이비</sub> | **`D6. 레이싱 그린`**<br/>`Racing Green` (`#0D291E`)<br/><sub>클래식 브리티시 레이싱 그린</sub> | **`D7. 버건디 와인`**<br/>`Burgundy Wine` (`#2F111A`)<br/><sub>중후한 딥 버건디 와인</sub> | **`D8. 옵시디언 블랙` *(기본)***<br/>`Obsidian Black` (`#0B0D11`)<br/><sub>AMOLED 절전에 최적인 딥 블랙</sub> |

<a id="cat-index"></a>
### 3. 시·분 눈금/숫자 디자인 (`I1–I8` · Index &amp; Numeral Styles)

| <img src="docs/catalog/i1.png" alt="I1 Baton Classic" width="150" /> | <img src="docs/catalog/i2.png" alt="I2 Arabic Full" width="150" /> | <img src="docs/catalog/i3.png" alt="I3 Cardinal" width="150" /> | <img src="docs/catalog/i4.png" alt="I4 Roman Classic" width="150" /> |
| :---: | :---: | :---: | :---: |
| **`I1. 바톤 클래식` *(기본)***<br/>`Baton Classic`<br/><sub>12시 역삼각 포인트 + 3·6·9 굵은 바톤 + 60분 미세 눈금의 정통 크로노그래프</sub> | **`I2. 아라비아 숫자 전체`**<br/>`Arabic Full (1–12)`<br/><sub>1~12 전 시간 아라비아 숫자 배치. 상단 아크 위 11·12·1시는 배경 아웃라인으로 가독성 보호</sub> | **`I3. 카디널 숫자`**<br/>`Cardinal (12·3·6·9)`<br/><sub>12·3·6·9시 주요 방위만 숫자로 강조하고 나머지 시간은 슬림 바톤으로 균형 배치</sub> | **`I4. 로마 숫자 클래식`**<br/>`Roman Classic (I–XII)`<br/><sub>이중 레일로드 분 트랙 링 + 클래식 세리프 로마 숫자(`XII, I–XI`) 드레스 워치 스타일</sub> |
| <img src="docs/catalog/i5.png" alt="I5 Diver Luminescent" width="150" /> | <img src="docs/catalog/i6.png" alt="I6 Pilot Flieger" width="150" /> | <img src="docs/catalog/i7.png" alt="I7 Sport Wedge" width="150" /> | <img src="docs/catalog/i8.png" alt="I8 Modern Minimal" width="150" /> |
| **`I5. 다이버 야광`**<br/>`Diver Luminescent`<br/><sub>12시 대형 삼각 마커 + 3·6·9 와이드 바 + 대형 원형 도트의 고시인성 다이버 다이얼</sub> | **`I6. 파일럿 플리거`**<br/>`Pilot Flieger (05–60)`<br/><sub>12시 항공 삼각·양옆 도트 + `05~55` 5분 단위 항공 계기판 숫자 표기</sub> | **`I7. 스포츠 쐐기형`**<br/>`Sport Wedge`<br/><sub>바깥쪽이 넓고 중심부로 갈수록 날렵하게 좁아지는 입체형 스포티 쐐기 인덱스</sub> | **`I8. 모던 미니멀`**<br/>`Minimalist Dots`<br/><sub>60분 눈금을 비우고 3·6·9·12 슬림 바 + 미니 도트만 남긴 초미니멀 레이아웃</sub> |

<a id="cat-index-color"></a>
### 4. 시·분 눈금 색상 (`IC1–IC8` · Index Colors)

> 시계 바탕화면(`D1–D8`)과 동일하거나 명도 차이가 55 미만인 저대비 색상은 메뉴에서 자동 차단·보정됩니다.

| <img src="docs/catalog/ic1.png" alt="IC1 Pure White" width="105" /> | <img src="docs/catalog/ic2.png" alt="IC2 Metallic Silver" width="105" /> | <img src="docs/catalog/ic3.png" alt="IC3 Carbon Black" width="105" /> | <img src="docs/catalog/ic4.png" alt="IC4 Vintage Gold" width="105" /> |
| :---: | :---: | :---: | :---: |
| **`IC1. 퓨어 화이트`**<br/>`Pure White` (`#FFFFFF`) | **`IC2. 메탈릭 실버` *(기본)***<br/>`Metallic Silver` (`#C6CFDC`) | **`IC3. 카본 블랙`**<br/>`Carbon Black` (`#14181F`) | **`IC4. 빈티지 골드`**<br/>`Vintage Gold` (`#D8B264`) |
| <img src="docs/catalog/ic5.png" alt="IC5 Tactical Orange" width="105" /> | <img src="docs/catalog/ic6.png" alt="IC6 Runner Cyan" width="105" /> | <img src="docs/catalog/ic7.png" alt="IC7 Lume Mint" width="105" /> | <img src="docs/catalog/ic8.png" alt="IC8 Racing Red" width="105" /> |
| **`IC5. 택티컬 오렌지`**<br/>`Tactical Orange` (`#FF6600`) | **`IC6. 러너 시안`**<br/>`Runner Cyan` (`#00BFFF`) | **`IC7. 야광 민트`**<br/>`Lume Mint` (`#B4EE96`) | **`IC8. 레이싱 레드`**<br/>`Racing Red` (`#FF3B30`) |

<a id="cat-subring"></a>
### 5. 서브다이얼 테두리 색상 (`SR1–SR8` · Subdial Border Rings)

| <img src="docs/catalog/sr1.png" alt="SR1 Gunmetal Steel" width="105" /> | <img src="docs/catalog/sr2.png" alt="SR2 Polished Silver" width="105" /> | <img src="docs/catalog/sr3.png" alt="SR3 Matte Black" width="105" /> | <img src="docs/catalog/sr4.png" alt="SR4 Vintage Gold" width="105" /> |
| :---: | :---: | :---: | :---: |
| **`SR1. 건메탈 스틸` *(기본)***<br/>`Gunmetal Steel` (`#5D6674`) | **`SR2. 폴리시드 실버`**<br/>`Polished Silver` (`#CFD8E3`) | **`SR3. 매트 블랙 (판다)`**<br/>`Matte Black` (`#181C24`) | **`SR4. 빈티지 골드`**<br/>`Vintage Gold` (`#CFA358`) |
| <img src="docs/catalog/sr5.png" alt="SR5 Tactical Orange" width="105" /> | <img src="docs/catalog/sr6.png" alt="SR6 Runner Cyan" width="105" /> | <img src="docs/catalog/sr7.png" alt="SR7 Emerald Green" width="105" /> | <img src="docs/catalog/sr8.png" alt="SR8 Racing Red" width="105" /> |
| **`SR5. 택티컬 오렌지`**<br/>`Tactical Orange` (`#FF6600`) | **`SR6. 러너 시안`**<br/>`Runner Cyan` (`#00BFFF`) | **`SR7. 에메랄드 그린`**<br/>`Emerald Green` (`#2ED573`) | **`SR8. 레이싱 레드`**<br/>`Racing Red` (`#E53935`) |

<a id="cat-text"></a>
### 6. 영역별 글자 색상 (`T0–T7` · Top / Subdial / Bottom Text Colors)

> **상단(날짜·기온·주간)**, **서브다이얼 수치**, **하단(배터리·세계시간)** 3개 구역에 각각 독립적으로 적용할 수 있습니다.

| <img src="docs/catalog/t0.png" alt="T0 Auto Contrast" width="130" /> | <img src="docs/catalog/t1.png" alt="T1 Pure White" width="130" /> | <img src="docs/catalog/t2.png" alt="T2 Charcoal Black" width="130" /> | <img src="docs/catalog/t3.png" alt="T3 Silver Gray" width="130" /> |
| :---: | :---: | :---: | :---: |
| **`T0. 자동 대비` *(기본)***<br/>`Auto Contrast`<br/><sub>다크/라이트 배경 자동 적응</sub> | **`T1. 화이트`**<br/>`Pure White` (`#F4F7FA`) | **`T2. 차콜 블랙`**<br/>`Charcoal Black` (`#141923`) | **`T3. 실버 그레이`**<br/>`Silver Gray` (`#AEB6C2`) |
| <img src="docs/catalog/t4.png" alt="T4 Champagne Gold" width="130" /> | <img src="docs/catalog/t5.png" alt="T5 Tactical Orange" width="130" /> | <img src="docs/catalog/t6.png" alt="T6 Runner Cyan" width="130" /> | <img src="docs/catalog/t7.png" alt="T7 Emerald Green" width="130" /> |
| **`T4. 샴페인 골드`**<br/>`Champagne Gold` (`#E0BE74`) | **`T5. 택티컬 오렌지`**<br/>`Tactical Orange` (`#FF7A1A`) | **`T6. 러너 시안`**<br/>`Runner Cyan` (`#38BDF8`) | **`T7. 에메랄드 그린`**<br/>`Emerald Green` (`#34D399`) |

<a id="cat-hand"></a>
### 7. 시침·분침 디자인 (`H1–H8` · Hour &amp; Minute Hand Styles)

| <img src="docs/catalog/h1.png" alt="H1 Skeleton Sword" width="150" /> | <img src="docs/catalog/h2.png" alt="H2 Dauphine Faceted" width="150" /> | <img src="docs/catalog/h3.png" alt="H3 Mercedes Diver" width="150" /> | <img src="docs/catalog/h4.png" alt="H4 Snowflake Sport" width="150" /> |
| :---: | :---: | :---: | :---: |
| **`H1. 스켈레톤 소드` *(기본)***<br/>`Skeleton Sword`<br/><sub>중앙을 개방해 서브다이얼 가림을 줄이고 야광 팁을 더한 대표 입체 스켈레톤 바늘</sub> | **`H2. 도핀 메탈릭`**<br/>`Dauphine Faceted`<br/><sub>좌/우 명암이 갈리는 양면 패싯 커팅의 정교한 마름모형 드레스 크로노 바늘</sub> | **`H3. 메르세데스 다이버`**<br/>`Mercedes Diver`<br/><sub>시침의 상징적인 3분할 야광 서클 + 직선 분침 조합의 정통 다이버 바늘</sub> | **`H4. 스노우플레이크 스포츠`**<br/>`Snowflake Sport`<br/><sub>시침 다이아몬드 야광 헤드와 스퀘어 분침으로 시·분 구분이 뚜렷한 스포츠 바늘</sub> |
| <img src="docs/catalog/h5.png" alt="H5 Cathedral Vintage" width="150" /> | <img src="docs/catalog/h6.png" alt="H6 Modern Baton" width="150" /> | <img src="docs/catalog/h7.png" alt="H7 Syringe Chrono" width="150" /> | <img src="docs/catalog/h8.png" alt="H8 Broad Arrow" width="150" /> |
| **`H5. 캐시드럴 빈티지`**<br/>`Cathedral Vintage`<br/><sub>고딕 성당 스테인드글라스 실루엣에 넓은 야광을 채운 빈티지 파일럿 바늘</sub> | **`H6. 모던 바톤`**<br/>`Modern Baton`<br/><sub>군더더기 없는 직선형 바 본체에 슬림 야광 라인을 넣은 모던 컨템포러리 바늘</sub> | **`H7. 시린지 크로노`**<br/>`Syringe Chrono`<br/><sub>끝부분이 가늘고 정교한 주사바늘 팁으로 분 눈금을 정확히 지시하는 크로노 바늘</sub> | **`H8. 브로드 애로우`**<br/>`Broad Arrow`<br/><sub>시침의 대형 화살촉 야광 헤드와 날렵한 분침이 돋보이는 헤리티지 툴워치 바늘</sub> |

<a id="cat-hand-color"></a>
### 8. 시침·분침 색상 (`HC0–HC9` · Hand Colors)

| <img src="docs/catalog/hc0.png" alt="HC0 Auto Contrast" width="100" /> | <img src="docs/catalog/hc1.png" alt="HC1 Brushed Silver" width="100" /> | <img src="docs/catalog/hc2.png" alt="HC2 Pure White" width="100" /> | <img src="docs/catalog/hc3.png" alt="HC3 Carbon Black" width="100" /> | <img src="docs/catalog/hc4.png" alt="HC4 Blued Steel" width="100" /> |
| :---: | :---: | :---: | :---: | :---: |
| **`HC0. 자동 대비` *(기본)***<br/>`Auto Contrast` | **`HC1. 브러시드 실버`**<br/>`Brushed Silver` | **`HC2. 퓨어 화이트`**<br/>`Pure White` | **`HC3. 카본 블랙`**<br/>`Carbon Black` | **`HC4. 블루드 스틸`**<br/>`Blued Steel` |
| <img src="docs/catalog/hc5.png" alt="HC5 Vintage Gold" width="100" /> | <img src="docs/catalog/hc6.png" alt="HC6 Rose Gold" width="100" /> | <img src="docs/catalog/hc7.png" alt="HC7 Tactical Orange" width="100" /> | <img src="docs/catalog/hc8.png" alt="HC8 Runner Cyan" width="100" /> | <img src="docs/catalog/hc9.png" alt="HC9 Racing Red" width="100" /> |
| **`HC5. 빈티지 골드`**<br/>`Vintage Gold` | **`HC6. 로즈 골드`**<br/>`Rose Gold` | **`HC7. 택티컬 오렌지`**<br/>`Tactical Orange` | **`HC8. 러너 시안`**<br/>`Runner Cyan` | **`HC9. 레이싱 레드`**<br/>`Racing Red` |

<a id="cat-second"></a>
### 9. 초침 디자인 (`S1–S6` · Second Hand Styles)

| <img src="docs/catalog/s1.png" alt="S1 Classic Needle" width="145" /> | <img src="docs/catalog/s2.png" alt="S2 Lollipop Dot" width="145" /> | <img src="docs/catalog/s3.png" alt="S3 Arrow Tip" width="145" /> |
| :---: | :---: | :---: |
| **`S1. 슬림 니들` *(기본)***<br/>`Classic Needle`<br/><sub>깔끔한 일자형 균형 추 니들 초침</sub> | **`S2. 롤리팝 도트`**<br/>`Lollipop Dot`<br/><sub>상단 원형 화이트 도트가 돋보이는 다이버 초침</sub> | **`S3. 애로우 팁`**<br/>`Arrow Tip`<br/><sub>끝단 삼각 화살촉으로 초 눈금을 강조하는 스포티 초침</sub> |
| <img src="docs/catalog/s4.png" alt="S4 Ring Counterweight" width="145" /> | <img src="docs/catalog/s5.png" alt="S5 Lightning Bolt" width="145" /> | <img src="docs/catalog/s6.png" alt="S6 Dual-Tone Racing" width="145" /> |
| **`S4. 링 카운터웨이트`**<br/>`Ring Counterweight`<br/><sub>하단 원형 링 균형추가 매력적인 클래식 크로노 초침</sub> | **`S5. 번개 볼트`**<br/>`Lightning Bolt`<br/><sub>강렬한 지그재그 번개 실루엣의 개성 있는 포인트 초침</sub> | **`S6. 투톤 레이싱`**<br/>`Dual-Tone Racing`<br/><sub>실버/다크 몸체에 팁 끝단만 강조 색상을 입힌 레이싱 초침</sub> |

<a id="cat-second-color"></a>
### 10. 초침 색상 (`SC1–SC8` · Second Hand Colors)

| <img src="docs/catalog/sc1.png" alt="SC1 Tactical Orange" width="105" /> | <img src="docs/catalog/sc2.png" alt="SC2 Runner Cyan" width="105" /> | <img src="docs/catalog/sc3.png" alt="SC3 Neon Green" width="105" /> | <img src="docs/catalog/sc4.png" alt="SC4 Racing Red" width="105" /> |
| :---: | :---: | :---: | :---: |
| **`SC1. 택티컬 오렌지` *(기본)***<br/>`Tactical Orange` (`#FF6600`) | **`SC2. 러너 시안`**<br/>`Runner Cyan` (`#00BFFF`) | **`SC3. 네온 그린`**<br/>`Neon Green` (`#00FF66`) | **`SC4. 레이싱 레드`**<br/>`Racing Red` (`#FF3333`) |
| <img src="docs/catalog/sc5.png" alt="SC5 Pure White" width="105" /> | <img src="docs/catalog/sc6.png" alt="SC6 Vintage Gold" width="105" /> | <img src="docs/catalog/sc7.png" alt="SC7 Solar Amber" width="105" /> | <img src="docs/catalog/sc8.png" alt="SC8 Carbon Black" width="105" /> |
| **`SC5. 퓨어 화이트`**<br/>`Pure White` (`#FFFFFF`) | **`SC6. 빈티지 골드`**<br/>`Vintage Gold` (`#D8B264`) | **`SC7. 솔라 앰버`**<br/>`Solar Amber` (`#FFB800`) | **`SC8. 카본 블랙`**<br/>`Carbon Black` (`#14181F`) |

<a id="cat-aod"></a>
### 11. 독립형 AMOLED AOD 스타일 (`A1–A5` · Dedicated AMOLED AOD Styles)

> 활성 워치페이스 테마와 완전히 분리된 순수 블랙(`#000000`) 절전 전용 화면입니다. 서브다이얼·초침을 생략하고 **1px 중공 아웃라인 시·분침 + 날짜/요일 + 세계시간**만 표시하며, 점등 면적 **2.1% 미만** 및 8단계 비중첩 픽셀 시프트로 AMOLED 번인을 방지합니다.

| <img src="docs/catalog/a1.png" alt="A1 Dress Minimal" width="140" /> | <img src="docs/catalog/a2.png" alt="A2 Night Lume Pilot" width="140" /> | <img src="docs/catalog/a3.png" alt="A3 Bauhaus Ring" width="140" /> | <img src="docs/catalog/a4.png" alt="A4 Vintage Amber" width="140" /> | <img src="docs/catalog/a5.png" alt="A5 Tactical Radar" width="140" /> |
| :---: | :---: | :---: | :---: | :---: |
| **`A1. 드레스 미니멀`**<br/>`Dress Minimal`<br/><sub>12시 더블 바·도핀 중공 바늘의 단정한 클래식 AOD</sub> | **`A2. 나이트 야광 파일럿`**<br/>`Night Lume Pilot`<br/><sub>야광 그린 12시 삼각·소드 팁의 야간 시인성 특화 AOD</sub> | **`A3. 바우하우스 링`**<br/>`Bauhaus Ring`<br/><sub>외곽 링 + 9시 날짜·3시 세계시간 좌우 대칭 바톤 AOD</sub> | **`A4. 빈티지 앰버`**<br/>`Vintage Amber`<br/><sub>눈부심이 적은 저블루라이트 앰버·로마 숫자 AOD</sub> | **`A5. 택티컬 레이더` *(기본)***<br/>`Tactical Radar`<br/><sub>시안 12시 포인트 + 상·하단 1px 레이더 브래킷 AOD</sub> |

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
