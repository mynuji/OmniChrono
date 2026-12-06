# Runner Chrono 970

Garmin Connect IQ용 럭셔리 택티컬 러너 크로노그래프 워치페이스 (`minApiLevel="4.2.0"`, Forerunner 970 454×454 AMOLED 중심 및 다해상도 70여 기종 지원).

## 주요 기능

- **하이브리드 렌더링 아키텍처**: 4× 슈퍼샘플링 정적 다이얼 배경 + `dc.drawBitmap2`/`AffineTransform` 회전 메탈릭 스켈레톤 시침·분침(+ 분리 그림자) + 안티앨리어싱 초침(8Hz 스무스 스윕 / 1초 틱 / 숨김 전환).
- **3개 크로노그래프 서브다이얼**:
  - **9시**: 바디 배터리(링 게이지 + 수치) 및 회복 시간
  - **3시**: 실시간 심박수, 심박 추이 그래프, 원호형 VO2 MAX
  - **6시**: 일일 걸음 수(목표 아크) 및 다가오는 일출(↑) / 일몰(↓) 자동 전환
- **상단 주간 러닝 목표 아크 & 날씨/날짜**: 주간 러닝 거리 달성률 아크, 12시 브랜드 로고(선택)/날짜/기온/날씨 아이콘, 4:30 배터리 및 블루투스 연결 끊김 아이콘.
- **전 세계 듀얼 타임 (7:30 위치)**: 45개 주요 도시(서머타임 자동 반영) 및 `UTC-12`~`UTC+14`(30/45분 단위 포함) 지원. 끄기 설정 시 표시 숨김.
- **터치 길게 누르기(Touch & Hold) 지원**:
  - 9시 / 3시 / 6시 서브다이얼 길게 누르기 → 해당 가민 기본 상세 위젯 실행(`Complications.exitTo`)
  - 그 외 영역(중앙·상단 등) 길게 누르기 → 4초간 시침·분침·초침 일시 숨김 후 자동 복귀
- **AMOLED AOD 저전력 모드**: 픽셀 시프트 포함 미니멀 아웃라인 시침·분침.

## 프로젝트 구조

- `source/`: Monkey C 소스 코드 (`RunnerChronoApp.mc`, `RunnerChronoView.mc`, `RunnerChronoDelegate.mc`, `DataManager.mc`, `SettingsMenu.mc`)
- `resources/`, `resources-kor/`, `resources-round-*`, `resources-rectangle-*`, `resources-176x176/`: 해상도별 다이얼·바늘·아이콘·커스텀 BMFont 및 다국어/설정 리소스
- `tools/generate_assets.swift`, `tools/generate_assets.sh`: macOS Swift CoreGraphics/CoreText 기반 12개 해상도 팩 에셋 생성기

## 빌드 및 실행

1. VS Code에 **Monkey C (Garmin Connect IQ)** 확장과 Connect IQ SDK(4.2.0 이상)를 설치합니다.
2. Command Palette에서 `Monkey C: Build Current Project` 또는 `Run`을 실행해 대상 기기(예: `fr970`) 시뮬레이터에서 확인합니다.
3. 그래픽 에셋을 재생성하려면 macOS에서 `./tools/generate_assets.sh`를 실행합니다.
