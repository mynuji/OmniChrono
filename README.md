# Runner Chrono 970

<p align="center">
  <img src="docs/screenshots/fr970_device_frame.jpg" alt="Runner Chrono 970 on Forerunner 970" height="320" />
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/preview_454.png" alt="Runner Chrono 970 454x454 Dial Detail" height="320" />
</p>

<p align="center">
  <strong>Luxury Tactical Runner Chronograph Watch Face for Garmin Connect IQ</strong><br/>
  Garmin Connect IQ용 럭셔리 택티컬 러너 크로노그래프 워치페이스<br/>
  <sub>API Level 4.2.0+ · Forerunner 970 (454×454 AMOLED) &amp; 72 Garmin Devices across 12 Resolution Packs</sub>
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
## Screenshots — Multi-Language & Dynamic Gauge States

Actual Garmin Connect IQ Simulator captures on **Forerunner 970 (454×454 AMOLED)** showing automatic localization (`KO / EN / ZH / ES` + `JA / DE / FR`), Dual Time city formatting, and real-time **Body Battery 3-zone color states** (Cyan `≥50` · Amber `26–49` · Red `≤25`):

| 한국어 (Korean · Low BB Red) | English (Mid BB Amber) | 中文 (Chinese · High BB Cyan) | Español (Spanish · Low BB Red) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/screen_ko.jpg" alt="Korean Watch Face" width="190" /> | <img src="docs/screenshots/screen_en.jpg" alt="English Watch Face" width="190" /> | <img src="docs/screenshots/screen_zh.jpg" alt="Chinese Watch Face" width="190" /> | <img src="docs/screenshots/screen_es.jpg" alt="Spanish Watch Face" width="190" /> |
| `12.7 월` · `회복 5h`<br/>`베이징 00:28` · BB `12` (Red) | `MON 07 DEC` · `⏳ 5h`<br/>`BJS 00:27` · BB `28` (Amber) | `12.7 月` · `恢复 5h`<br/>BB `57` (Cyan) · `↓07:57` | `LUN 07 DIC` · `⏳ 5h`<br/>`BJS 00:39` · BB `5` (Red) |

> Connect IQ Store 등록용 영문/한글 소개 문구와 스크린샷 가이드는 [docs/STORE_GUIDE.md](docs/STORE_GUIDE.md)에서 확인할 수 있습니다.

---

<a id="english"></a>
## English

### Overview

**Runner Chrono 970** blends the tactile depth of a Swiss mechanical tri-compax chronograph with essential training and health telemetry for runners. Designed natively around the **Forerunner 970 (454×454 AMOLED)** and automatically scaled across **12 resolution packs (72 Garmin watches)**, it uses a **4× supersampled hybrid rendering architecture** so metallic bevels, guilloché textures, and skeleton hands remain razor-sharp while keeping battery drain minimal.

### Dial Layout & Features

| Zone | Data & Visual Design |
| --- | --- |
| **12 o'clock Outer Arch** | **Weekly Running Distance Goal** (`144° → 36°`, 108° clockwise): bold progress arc (turns emerald green at 100%+), dashed remaining track, curved radial label (`28.5/40km`), and an arc-aligned running icon right in front of the text. |
| **12 o'clock Upper Center** | **Date & Live Weather**: crisp day/date (`MON 07 DEC`) paired with custom multi-state weather icons (Sun, Partly Cloudy, Cloud, Rain, Snow) and current temperature (`°C` / `°F`). |
| **9 o'clock Subdial** | **Body Battery & Recovery Time**: symmetrical `225° → 315°` (270°) clockwise gauge with Garmin zone colors (≥50 Cyan, 26–49 Amber, ≤25 Red), lightning bolt + value, and recovery hours (localized label for KO/JA/ZH, hourglass icon for Western languages). |
| **3 o'clock Subdial** | **VO2 MAX, Live Heart Rate & HR Trend**: top centered `150° → 30°` (120°) VO2 MAX gauge & curved label using the **Garmin 5-zone color scale** (Red / Orange / Green / Blue / Purple), red heart + live HR, and a 24-point shaded HR trend graph highlighting the most recent quarter. |
| **6 o'clock Subdial** | **Daily Steps & Automatic Sunrise/Sunset**: `200° → 340°` (220°) clockwise steps progress arc (turns green at 100%+), dynamic `0` to custom goal (`10k`, etc.) scale labels, footprints icon + comma-formatted steps, and an automatic upcoming **Sunrise (↑) / Sunset (↓)** indicator. |
| **7:30 Corner** | **World Dual Time (Optional)**: displays a second city/timezone (`NYC 20:09`) from **81 choices** — 45 major global cities with automatic DST rules plus `UTC-12` to `UTC+14` (including 30/45-min offsets). Completely hidden when set to `Off`. |
| **4:30 Corner** | **Battery & Bluetooth Status**: clean battery gauge + `%` readout. Turns **full red** (outline, terminal, fill bar, and `%`) at **≤10%** as a critical warning. Displays a compact disconnected Bluetooth icon only when phone connection is lost. |
| **Analog Hands** | **3D Skeleton Metallic Hands**: 2-facet brushed steel hour/minute hands with Super-LumiNova pale-green tips, separated Gaussian drop shadows via `dc.drawBitmap2` + `AffineTransform`, and a crisp orange second hand supporting **8Hz Smooth Sweep**, **1s Tick**, or **Off**. |

### Touch & Hold Gestures

- **Long-press 9 o'clock subdial** → Opens native Garmin **Body Battery** glance (`Complications.exitTo`)
- **Long-press 3 o'clock subdial** → Opens native Garmin **Heart Rate** glance
- **Long-press 6 o'clock subdial** → Opens native Garmin **Steps** glance
- **Long-press anywhere else (center / top)** → Temporarily hides all hands for **4 seconds** so you can read obstructed data clearly (tap-hold again to restore immediately)

### Performance, Battery & AMOLED AOD Optimization

- **Single `Time.now()` per frame** with multi-tier TTL caching (Activity 1s, Battery 5s, Body Battery/Language 60s, HR History 180s, Weather/Sun/VO2 600s) and zero-allocation hot-loop caching for HR polygons, formatted strings, and icon transforms.
- **Automatic Low-Battery Throttling**: when battery drops to **≤15%**, 8Hz smooth sweep automatically steps down to 1Hz to preserve battery life and restores when charged.
- **AMOLED Burn-In Protection (AOD)**: in sleep mode on AMOLED displays (`requiresBurnInProtection`), switches to an ultra-low-power 1px outline-only view (<1.2% lit pixels) with **8-step ±3px non-overlapping pixel shifting** every minute. MIP watches keep the full dial visible without the second hand.
- **Privacy & Stability**: cached GPS coordinates (for offline sunrise/sunset fallback) are quantized to coarse `0.1°` (~11 km) precision with automatic corruption recovery and strict input bounds validation.

### Customization (Garmin Connect Mobile & On-Watch)

- **General**: UI Language (`System`, `EN`, `KO`, `JA`, `ZH`, `ES`, `DE`, `FR`), `24h` / `12h` format, `°C` / `°F`, Second Hand Movement (`8Hz Sweep` / `1s Tick`), Show/Hide Second Hand.
- **World Time & Travel**: 81 Dual Time regions (45 DST-aware cities + full UTC offset range + Off).
- **Style & Goals**: 4 Accent Colors (Tactical Orange, Runner Cyan, Neon Green, Racing Red), Weekly Running Goal (`5–200 km`), Daily Step Goal (`1,000–50,000`).
- **About / Developer**: Developer info, version, and copyable GitHub project link.

---

<a id="한국어"></a>
## 한국어

### 개요

**Runner Chrono 970**은 고급 스위스 기계식 크로노그래프의 깊이감과 러너에게 꼭 필요한 핵심 트레이닝·건강 데이터를 하나로 통합한 Garmin Connect IQ 워치페이스입니다. **Forerunner 970 (454×454 AMOLED)**을 중심으로 설계되었으며 **12개 해상도 팩(72개 가민 기종)**에 자동 대응합니다. **4× 슈퍼샘플링 하이브리드 렌더링**을 적용해 메탈릭 베젤, 기요셰 패턴, 스켈레톤 바늘의 선명도를 극대화하면서도 배터리 소모를 최소화했습니다.

### 다이얼 구성 및 주요 기능

| 위치 | 표시 정보 및 디자인 특징 |
| --- | --- |
| **12시 외곽 아크** | **주간 러닝 목표 거리** (`144° → 36°`, 108° 시계방향): 시인성 높은 굵은 달성 아크(100% 달성 시 에메랄드 그린 전환), 미달성 구간 점선 트랙, 곡선 라벨(`28.5/40km`), 그리고 아크 방향에 맞춰 회전·밀착 배치된 러닝 아이콘. |
| **12시 상단 중앙** | **날짜 & 실시간 날씨**: 선명한 요일/날짜(`MON 07 DEC` / 한글 `12/07(월)` 등 7개 언어 자동 지원) + 커스텀 날씨 아이콘(맑음·구름조금·흐림·비·눈) 및 기온(`°C` / `°F`). |
| **9시 서브다이얼** | **바디 배터리 & 회복 시간**: 좌측 하단부터 대칭 `225° → 315°`(270°) 시계방향 아크(50↑ 시안 / 26–49 앰버 / 25↓ 레드), 번개 아이콘 + 수치, 회복 시간(한·일·중 텍스트 표기, 영문/서구권 모래시계 아이콘). |
| **3시 서브다이얼** | **VO2 MAX · 실시간 심박수 · 심박 추이**: 상단 정중앙 `150° → 30°`(120°) VO2 MAX 아크 & 곡선 라벨(**Garmin 표준 5구간 컬러**: 적·주황·녹·청·보라), 빨간 하트 + 현재 심박수, 최근 구간이 강조된 24포인트 반투명 면적 심박 추이 그래프. |
| **6시 서브다이얼** | **일일 걸음 수 & 일출/일몰 자동 전환**: 하단 텍스트와 겹치지 않는 `200° → 340°`(220°) 시계방향 아크(목표 달성 시 녹색 전환), 동적 `0`~목표값(`10k` 등) 눈금 라벨, 발바닥 아이콘 + 천단위 콤마 걸음 수, 다가오는 **일출(↑) / 일몰(↓)** 자동 표시. |
| **7:30 코너** | **세계 듀얼 타임 (선택)**: 전 세계 **81개 옵션** — 서머타임(DST)이 자동 반영되는 주요 45개 도시 + `UTC-12`~`UTC+14`(30/45분 단위 포함) 지원. `표시 안 함` 선택 시 깔끔하게 숨김. |
| **4:30 코너** | **배터리 & 블루투스 상태**: 배터리 게이지 아이콘 + 잔량(`%`). **10% 이하 시 아이콘 전체(외곽·단자·내부 바)와 퍼센트가 빨간색**으로 경고 표시됩니다. 스마트폰 연결이 끊어졌을 때만 미니 블루투스 끊김 아이콘이 나타납니다. |
| **아날로그 바늘** | **3D 메탈릭 스켈레톤 바늘**: 양면 브러시드 스틸 질감과 야광(Super-LumiNova) 팁이 적용된 시침·분침, `dc.drawBitmap2` + `AffineTransform` 기반 분리 그림자, **8Hz 부드러운 스윕 / 1초 틱 / 숨김** 선택 가능한 오렌지 초침. |

### 터치 길게 누르기 (Touch & Hold)

- **9시 서브다이얼 길게 누르기** → 가민 기본 **바디 배터리** 상세 화면 실행 (`Complications.exitTo`)
- **3시 서브다이얼 길게 누르기** → 가민 기본 **심박수** 상세 화면 실행
- **6시 서브다이얼 길게 누르기** → 가민 기본 **걸음 수** 상세 화면 실행
- **그 외 영역(중앙·상단 등) 길게 누르기** → 바늘에 가려진 데이터를 볼 수 있도록 **4초간 시침·분침·초침 일시 숨김** (다시 길게 누르면 즉시 복귀)

### 성능 · 배터리 · AMOLED AOD · 보안 최적화

- **멀티 티어 TTL 캐싱 & 8Hz 제로 할당**: 프레임당 `Time.now()` 1회 호출, 센서별 최적 갱신 주기(활동 1초 · 배터리 5초 · 바디배터리/언어 60초 · 심박 이력 180초 · 날씨/일출일몰/VO2 600초) 적용 및 심박 폴리곤·문자열·아이콘 회전 변환 캐싱.
- **저배터리 자동 절전**: 배터리 **15% 이하** 시 8Hz 스윕 모드를 자동으로 1Hz로 낮춰 배터리를 보호하고, 충전 시 자동 복원합니다.
- **AMOLED 번인 방지 AOD**: 절전 모드 진입 시 1px 아웃라인(점등 면적 1.2% 미만) + 매분 **8단계 ±3px 비중첩 픽셀 시프트**를 적용합니다. MIP 디스플레이 기기는 초침만 숨긴 채 전체 다이얼을 유지합니다.
- **프라이버시 & 안정성**: 오프라인 일출/일몰 계산용 마지막 위치는 `0.1°`(약 11 km) 단위로 거칠게 양자화해 저장하며, 모든 설정·센서 입력에 범위 검증과 예외 처리를 적용했습니다.

---

### Supported Devices & Architecture / 지원 기기 및 구조

- **Minimum API Level**: `4.2.0`
- **Supported Models (72 devices)**: Forerunner 970 / 965 / 955 / 570 / 265 / 255 / 170 / 165, Fenix 9 / 8 / 7 / E series, Epix (Gen 2) / Pro, Enduro 3 / 4, MARQ Gen 2 / 3, Descent Mk3 / G2, Approach S72 / S70 / S50, Venu 4 / 3 / 2 / Sq 2 / X1, Vivoactive 6 / 5, Instinct 3 / E / Crossover AMOLED.
- **12 Resolution Packs**: Round (`454`, `416`, `390`, `360`, `280`, `260`, `240`, `218`), Rectangle (`448×486`, `320×360`), Instinct (`176×176`).

```text
RunnerChrono970/
├── manifest.xml                 # 72 supported devices, permissions, languages
├── monkey.jungle                # Resource & source configuration
├── source/
│   ├── RunnerChronoApp.mc       # App lifecycle, settings reload, shutdown cleanup
│   ├── RunnerChronoView.mc      # Hybrid renderer, 8Hz sweep, AOD, Touch & Hold
│   ├── RunnerChronoDelegate.mc  # Long-press gesture delegate
│   ├── DataManager.mc           # TTL-cached sensors, VO2 MAX, weather, sun, 81 timezones
│   └── SettingsMenu.mc          # On-watch Menu2 customization UI
├── resources*/                  # 12 resolution asset packs + custom BMFonts + localization
├── docs/
│   ├── preview_454.png          # 454×454 watch face showcase render
│   ├── STORE_GUIDE.md           # Connect IQ Store listing & visual guide (EN/KO)
│   └── screenshots/             # Real Forerunner 970 simulator captures (device frame & EN/KO/ZH/ES)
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
  - Switch `Second Hand Movement` to `1 sec (Tick)` or set `Show Second Hand` to `Off` in Garmin Connect settings. Even in `8Hz Smooth Sweep` mode, it automatically drops to `1Hz` below 15% battery.
  - 설정에서 `초침 이동 방식`을 `1초 단위`로 바꾸거나 `초침 표시`를 `숨김`으로 설정하면 배터리 사용 시간을 크게 늘릴 수 있습니다.

### Changelog

- **v1.0.0**: Initial release — hybrid 4× supersampled chronograph dial, 3 interactive subdials (Body Battery, HR/VO2 MAX, Steps/Sun), bold weekly running goal arch with tangent-rotated icon, 81-zone World Dual Time, Touch & Hold shortcuts + 4s hand-hide, AMOLED burn-in protected AOD, and 72-device multi-resolution support.

---

<a id="support-the-developer--개발자-응원하기"></a>
## Support the Developer / 개발자 응원하기 ☕

### English

**Runner Chrono 970** is developed and maintained with care for fellow runners and Garmin enthusiasts, completely free to use.
If you enjoy wearing this watch face on your daily runs, please consider buying me a cup of coffee — **any support starting from \$1 USD** is deeply appreciated and helps keep updates and new device support coming!

- **PayPal Email**: `myjunu@gmail.com`
- **Direct PayPal Donation Link**: [Donate via PayPal (from \$1 ☕)](https://www.paypal.com/cgi-bin/webscr?cmd=_donations&business=myjunu%40gmail.com&currency_code=USD)

> Thank you so much for your support, feedback, and happy running!

---

### 한국어

**Runner Chrono 970**은 러너와 가민 사용자분들을 위해 정성껏 만들고 무료로 공유하는 워치페이스입니다.
매일의 러닝과 일상에서 이 워치페이스가 마음에 드셨다면, **1달러부터 부담 없이 따뜻한 커피 한 잔**을 선물해 주세요! 보내주신 응원은 지속적인 기능 개선과 최신 가민 기기 지원에 큰 힘이 됩니다.

- **PayPal 주소**: `myjunu@gmail.com`
- **PayPal 바로 후원하기**: [PayPal로 커피 한 잔 후원하기 (1달러부터 ☕)](https://www.paypal.com/cgi-bin/webscr?cmd=_donations&business=myjunu%40gmail.com&currency_code=USD)

> 사용해 주시고 응원해 주셔서 진심으로 감사합니다. 즐겁고 안전한 러닝 되세요!
