import Toybox.Application.Properties;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Timer;
import Toybox.WatchUi;

class OmniChronoView extends WatchUi.WatchFace {

    // generate_assets.swift와 동일한 바늘 회전축(pivot) 세로 비율
    private const HOUR_PIVOT_RATIO_Y = 0.8589744f;
    private const MIN_PIVOT_RATIO_Y  = 0.8942308f;

    // 롤렉스 서브마리너급 28,800 vph = 8Hz (125ms) 등속 스윕 타이머 주기
    private const SWEEP_INTERVAL_MS = 125;
    // 화면 길게 누르기 시 바늘 일시 숨김 유지 시간 (4초)
    private const HIDE_HANDS_MS = 4000;

    private var _data as DataManager;
    private var _isVisible as Boolean = false;
    private var _isSleeping as Boolean = false;
    private var _bitmapTransformSupported as Boolean = true;
    private var _handsHidden as Boolean = false;
    private var _hideHandsTimer as Timer.Timer? = null;

    // 등속 8Hz 스윕 타이머 및 연속 일일 초 기준점 (High-Power 모드 전용)
    private var _sweepTimer as Timer.Timer? = null;
    private var _sweepTimerRunning as Boolean = false;
    private var _sweepAnchored as Boolean = false;
    private var _sweepAnchorTotalSec as Double = 0.0d;
    private var _sweepAnchorMs as Number = 0;

    // 사용자 설정 값
    private var _dualZone as Number = 0;     // 0=표시 안 함, 1..45=세계 도시, 101..127/130..137=UTC 오프셋
    private var _language as Number = 0;     // 0=System, 1..7=개별 언어
    private var _timeFormat as Number = 0;   // 0=24h, 1=12h
    private var _tempUnit as Number = 0;     // 0=Celsius, 1=Fahrenheit
    private var _secondMode as Number = 1;   // 0=1초 단위, 1=부드러운 이동(8Hz, 기본값)
    private var _accentColor as Number = 0xFF6600;
    private var _showSeconds as Boolean = true;
    private var _weeklyGoalKm as Float = 40.0f;
    private var _stepGoal as Number = 10000;

    // 디자인 & 색상 커스터마이징 설정 (v1.1.0)
    private var _dialColorId as Number = 0;
    private var _indexStyleId as Number = 0;
    private var _indexColorId as Number = 1;
    private var _subRingColorId as Number = 0;
    private var _topTextColorId as Number = 0;
    private var _subTextColorId as Number = 0;
    private var _cornerTextColorId as Number = 0;
    private var _handStyleId as Number = 0;
    private var _handColorId as Number = 0;
    private var _secondStyleId as Number = 0;
    private var _unifiedColorId as Number = 0; // 0=Off(다색), 1..8=통합 단일 색상
    (:iconMenu) private var _aodStyleId as Number = 4;

    // 데이터 슬롯 커스터마이징 설정 (v1.2.0, 활성 테마·프리셋과 독립)
    private var _topArcMode as Number = 1;       // 0=Off, 1=Weekly, 2=Steps, 3=WatchBatt, 4=BodyBatt
    private var _sub9Data as Number = 1;         // 0=Off, 1=BB, 2=WatchBatt, 3=Stress, 4=Steps, 5=Weekly
    private var _sub3Data as Number = 1;         // 0=Off, 1=HR+VO2, 2=Stress, 3=BB, 4=WatchBatt
    private var _sub6Data as Number = 1;         // 0=Off, 1=Steps+Sun, 2=Batt+Sun, 3=BB+Sun, 4=SunOnly
    private var _cornerRightMode as Number = 1;  // 0=Off, 1=Bat+BT, 2=BT Only
    private var _isLightDial as Boolean = false;
    private var _useStaticDial as Boolean = true;
    private var _dialBufDirty as Boolean = true;
    private var _customDialRef as Graphics.BufferedBitmapReference? = null;
    private var _hasBufferedBitmap as Boolean = false;
    private var _layoutReady as Boolean = false;

    // 해상도별 커스텀 폰트 (BMFont)
    private var _fontMicro as Graphics.FontType = Graphics.FONT_XTINY;
    private var _fontSmall as Graphics.FontType = Graphics.FONT_XTINY;
    private var _fontMedium as Graphics.FontType = Graphics.FONT_SMALL;
    private var _fontLarge as Graphics.FontType = Graphics.FONT_MEDIUM;

    // 라운드(원호) 커브 텍스트용 벡터 폰트 (CIQ 4.2.4+/System 6+)
    private var _vecFontWeekly as Graphics.VectorFont? = null;
    private var _vecFontVo2 as Graphics.VectorFont? = null;

    // 해상도별 비트맵 리소스 (Graphics Pool)
    private var _dialBg as Graphics.BitmapType? = null;
    private var _handHour as Graphics.BitmapType? = null;
    private var _handMin as Graphics.BitmapType? = null;
    private var _handHourShadow as Graphics.BitmapType? = null;
    private var _handMinShadow as Graphics.BitmapType? = null;
    private var _wxSun as Graphics.BitmapType? = null;
    private var _wxPartly as Graphics.BitmapType? = null;
    private var _wxCloud as Graphics.BitmapType? = null;
    private var _wxRain as Graphics.BitmapType? = null;
    private var _wxSnow as Graphics.BitmapType? = null;
    private var _btOff as Graphics.BitmapType? = null;
    private var _icRun as Graphics.BitmapType? = null;
    private var _icBolt as Graphics.BitmapType? = null;
    private var _icHeart as Graphics.BitmapType? = null;
    private var _icSteps as Graphics.BitmapType? = null;
    private var _icRecov as Graphics.BitmapType? = null;

    // DC/Graphics 기능 플래그 캐시 (8Hz 루프 내 has 리플렉션 반복 제거)
    private var _hasAntiAlias as Boolean = false;
    private var _hasDrawRadialText as Boolean = false;
    private var _hasCreateColor as Boolean = false;
    private var _hasSetFill as Boolean = false;
    private var _hasSetStroke as Boolean = false;
    private var _hasBilinear as Boolean = false;
    private var _hasDrawBitmap2 as Boolean = false;
    private var _requiresBurnInProtection as Boolean = true;

    // AMOLED AOD 번인 방지용 8단계 비중첩 픽셀 시프트 (매분 X>=4px, Y>=3px 동시 이동) + 12시 눈금 고정 삼각함수 테이블
    (:iconMenu) private const AOD_SHIFT_X = [ -4,  4, -2,  2, -4,  4, -1,  3 ];
    (:iconMenu) private const AOD_SHIFT_Y = [ -4,  4, -2,  2, -1,  2, -4,  1 ];
    (:iconMenu) private const AOD_SIN12   = [ 0.0f, 0.5f, 0.8660254f, 1.0f, 0.8660254f, 0.5f, 0.0f, -0.5f, -0.8660254f, -1.0f, -0.8660254f, -0.5f ];
    (:iconMenu) private const AOD_COS12   = [ 1.0f, 0.8660254f, 0.5f, 0.0f, -0.5f, -0.8660254f, -1.0f, -0.8660254f, -0.5f, 0.0f, 0.5f, 0.8660254f ];

    // 8Hz 핫루프 문자열·레이아웃·폴리곤 캐시 (초당 8회 문자열 포맷·삼각함수·힙 할당 제거)
    private var _cachedHrPoly as Array<Graphics.Point2D>? = null;
    private var _cachedHrPolyVersion as Number = -1;
    private var _cachedHrPolyX as Number = -1;
    private var _cachedHrAccentStart as Number = 0;

    // 9시/3시 동시 스트레스 배치 시에도 힙 스래싱이 없도록 좌·우 폴리곤 캐시 분리
    private var _cachedStressPolyL as Array<Graphics.Point2D>? = null;
    private var _cachedStressVerL as Number = -1;
    private var _cachedStressPolyR as Array<Graphics.Point2D>? = null;
    private var _cachedStressVerR as Number = -1;
    private var _cachedStressAccentStart as Number = 0;
    private var _cachedStressVal as Number = -999;
    private var _cachedStressStr as String = "--";

    private var _cachedTopArcKey as Number = -999999;
    private var _cachedWeeklyLabel as String = "";
    private var _cachedWeeklyIconX as Number = 0;
    private var _cachedWeeklyIconY as Number = 0;
    private var _cachedWeeklyIconCX as Number = 0;
    private var _cachedWeeklyIconCY as Number = 0;
    private var _cachedWeeklyIconOpts as { :transform as Graphics.AffineTransform, :filterMode as Graphics.FilterMode } or { :transform as Graphics.AffineTransform } or Null = null;
    private var _cachedWeeklyOffDeg as Number = 0;

    private var _cachedStepsVal as Number = -1;
    private var _cachedStepStr as String = "0";
    private var _cachedStepFont as Graphics.FontType = Graphics.FONT_SMALL;
    private var _cachedStepFontSide as Graphics.FontType = Graphics.FONT_SMALL;
    private var _cachedGoalVal as Number = -1;
    private var _cachedGoalStr as String = "10k";
    private var _cachedGoalSlashStr as String = "/10k";
    private var _cachedSubWeeklyKey as Number = -1;
    private var _cachedSubWeeklyKmStr as String = "0km";
    private var _cachedSubWeeklyGoalStr as String = "/40k";

    // 추가 8Hz 핫루프 텍스트·폭·변환행렬·RGBA 캐시 (초당 8회 문자열 포맷·폭 측정·힙 할당 제거)
    private var _cachedTempStr as String = "";
    private var _cachedTempW as Number = 0;
    private var _cachedBbVal as Number = -999;
    private var _cachedBbStr as String = "--";
    private var _cachedBbW as Number = 0;
    private var _cachedRecText as String = "";
    private var _cachedRecW as Number = 0;
    private var _cachedVo2Val as Number = -1;
    private var _cachedVo2Str as String = "";
    private var _cachedHrVal as Number = -999;
    private var _cachedHrStr as String = "--";
    private var _cachedHrW as Number = 0;
    private var _cachedSunTime as String = "";
    private var _cachedSunAmPm as String = "";
    private var _cachedSunFullStr as String = "";
    private var _cachedSunW as Number = 0;
    private var _cachedRiseStr as String = "";
    private var _cachedRiseW as Number = 0;
    private var _cachedSetStr as String = "";
    private var _cachedSetW as Number = 0;
    private var _cachedBatPct as Number = -1;
    private var _cachedBatStr as String = "";
    private var _cachedBatDaysVal as Number = -999;
    private var _cachedBatDaysStr as String = "BATT";
    private var _cachedBatTopStr as String = "BATT";
    private var _cachedDualCity as String = "";
    private var _cachedDualCityFont as Graphics.FontType = Graphics.FONT_XTINY;
    private var _cachedDualTime as String = "";
    private var _cachedDualAmPm as String = "";
    private var _cachedDualFullTime as String = "";
    private var _cachedHrAreaFillDark as Number? = null;
    private var _cachedHrAreaFillLight as Number? = null;
    private var _cachedHrAngleStep as Number = -99999;
    private var _cachedHrOpts as { :transform as Graphics.AffineTransform, :filterMode as Graphics.FilterMode } or { :transform as Graphics.AffineTransform } or Null = null;
    private var _cachedMnAngleStep as Number = -99999;
    private var _cachedMnOpts as { :transform as Graphics.AffineTransform, :filterMode as Graphics.FilterMode } or { :transform as Graphics.AffineTransform } or Null = null;
    private var _lowBatDarkOverride as Boolean = false;

    // 8Hz 핫루프용 텍스트·통합 단일 색상 캐시 (설정/저배터리 전환 시 1회만 갱신)
    private var _uniPrimary as Number = -1;
    private var _uniMuted as Number = -1;
    private var _uniDark as Number = -1;
    private var _colTopText as Number = 0xF2F5F8;
    private var _colWeeklyText as Number = 0xC8D0DC;
    private var _colSubMain as Number = 0xAEB6C2;
    private var _colSubMuted as Number = 0x8C95A2;
    private var _colSubMuted6 as Number = 0x767E8A;
    private var _colCornerMain as Number = 0xB4BCC8;
    private var _colCornerFrame as Number = 0x9AA4B0;
    private var _colDualCity as Number = 0x8A94A0;
    private var _colDualTime as Number = 0xC2CAD6;

    // 기하학 좌표 (generate_assets.swift 비율과 1:1 일치 — onLayout에서 1회 산출)
    private var _w as Number = 454;
    private var _h as Number = 454;
    private var _cx as Number = 227;
    private var _cy as Number = 227;
    private var _r  as Number = 227;
    private var _bgX as Number = 0;
    private var _bgY as Number = 0;
    private var _hrDx as Number = 4;
    private var _hrDy as Number = 6;
    private var _mnDx as Number = 5;
    private var _mnDy as Number = 7;
    private var _subR as Number = 66;
    private var _sub9X as Number = 127;
    private var _sub9Y as Number = 228;
    private var _sub3X as Number = 327;
    private var _sub3Y as Number = 228;
    private var _sub6X as Number = 227;
    private var _sub6Y as Number = 330;

    function initialize() {
        WatchFace.initialize();
        _data = new DataManager();
        reloadSettings();
    }

    private function safeGetProp(key as String) as Object? {
        try {
            return Properties.getValue(key);
        } catch (ex) {
            return null;
        }
    }

    function reloadSettings() as Void {
        var dz = safeGetProp("DualZone");
        if (dz instanceof Number && isValidDualZone(dz)) {
            _dualZone = dz;
        } else {
            _dualZone = 0;
        }

        var lang = safeGetProp("Language");
        if (lang instanceof Number && lang >= 0 && lang <= 7) {
            _language = lang;
        } else {
            _language = 0;
        }

        var tf = safeGetProp("TimeFormat");
        _timeFormat = (tf instanceof Number && tf == 1) ? 1 : 0;

        var tu = safeGetProp("TempUnit");
        _tempUnit = (tu instanceof Number && tu == 1) ? 1 : 0;

        var sm = safeGetProp("SecondMode");
        _secondMode = (sm instanceof Number && sm == 0) ? 0 : 1;

        // 테마 프리셋(P1~P8) 활성화 시 프리셋을 디자인·색상의 단일 기준(Source of Truth)으로 적용
        // (Garmin Connect / 시뮬레이터에서 12시 아크·서브다이얼·세계시간 등 다른 설정만 변경·저장할 때
        //  미갱신 설정 폼의 기본 디자인 값이 함께 전송되어 기존 테마가 초기화되는 문제 원천 차단)
        var presetId = ThemeConfig.clampId(safeGetProp("DesignPreset"), ThemeConfig.PRESET_COUNT, 0);
        var presetRow = (presetId >= 1) ? ThemeConfig.loadPresetRow(presetId) : null;

        var prevAccent = _accentColor;
        var rawAccent = safeGetProp("AccentColor");
        var propAccent = 0xFF6600;
        if (rawAccent instanceof Number) {
            var masked = rawAccent & 0xFFFFFF;
            propAccent = (masked != 0) ? masked : 0xFF6600;
        }

        var s = safeGetProp("ShowSecondHand");
        if (s instanceof Number) {
            _showSeconds = (s != 0);
        } else if (s instanceof Boolean) {
            _showSeconds = s;
        } else {
            _showSeconds = true;
        }

        var g = safeGetProp("WeeklyGoalKm");
        if (g instanceof Number) {
            var clampedKm = g;
            if (clampedKm < 1) { clampedKm = 1; }
            if (clampedKm > 1000) { clampedKm = 1000; }
            _weeklyGoalKm = clampedKm.toFloat();
        } else {
            _weeklyGoalKm = 40.0f;
        }

        var sg = safeGetProp("StepGoal");
        if (sg instanceof Number) {
            var clampedSteps = sg;
            if (clampedSteps < 100) { clampedSteps = 100; }
            if (clampedSteps > 200000) { clampedSteps = 200000; }
            _stepGoal = clampedSteps;
        } else {
            _stepGoal = 10000;
        }

        // 디자인 & 색상 커스터마이징 설정 로드 + 바탕화면↔눈금 동일 색상 자동 차단 보정
        var propDial    = ThemeConfig.clampId(safeGetProp("DialColor"),        ThemeConfig.DIAL_HEX.size(), 0);
        var propIdxSty  = ThemeConfig.clampId(safeGetProp("IndexStyle"),       ThemeConfig.INDEX_STYLE_COUNT, 0);
        var propIdxCol  = ThemeConfig.clampId(safeGetProp("IndexColor"),       ThemeConfig.INDEX_COLOR_HEX.size(), 1);
        var propSubRing = ThemeConfig.clampId(safeGetProp("SubdialRingColor"), ThemeConfig.SUBDIAL_RING_HEX.size(), 0);
        var propTopTxt  = ThemeConfig.clampId(safeGetProp("TopTextColor"),     ThemeConfig.TEXT_COLOR_HEX.size(), 0);
        var propSubTxt  = ThemeConfig.clampId(safeGetProp("SubTextColor"),     ThemeConfig.TEXT_COLOR_HEX.size(), 0);
        var propCorTxt  = ThemeConfig.clampId(safeGetProp("CornerTextColor"),  ThemeConfig.TEXT_COLOR_HEX.size(), 0);
        var propHandSty = ThemeConfig.clampId(safeGetProp("HandStyle"),        ThemeConfig.HAND_STYLE_COUNT, 0);
        var propHandCol = ThemeConfig.clampId(safeGetProp("HandColor"),        ThemeConfig.HAND_COLOR_LIGHT.size(), 0);
        var propSecSty  = ThemeConfig.clampId(safeGetProp("SecondStyle"),      ThemeConfig.SECOND_STYLE_COUNT, 0);

        var newDial = propDial;
        var newIdxSty = propIdxSty;
        var safeIdxCol = propIdxCol;
        var newSubRing = propSubRing;

        if (presetRow != null) {
            // 프리셋 우선 적용 + Properties가 어긋났으면 워치 내 설정 메뉴 표시 일치를 위해 자동 재동기화
            newDial            = presetRow[0];
            newIdxSty          = presetRow[1];
            safeIdxCol         = ThemeConfig.resolveSafeIndexColor(newDial, presetRow[2]);
            newSubRing         = presetRow[3];
            _topTextColorId    = presetRow[4];
            _subTextColorId    = presetRow[5];
            _cornerTextColorId = presetRow[6];
            _handStyleId       = presetRow[7];
            _handColorId       = presetRow[8];
            _secondStyleId     = presetRow[9];
            _accentColor       = presetRow[10];

            var drifted = (
                propDial != newDial || propIdxSty != newIdxSty || propIdxCol != safeIdxCol ||
                propSubRing != newSubRing || propTopTxt != _topTextColorId || propSubTxt != _subTextColorId ||
                propCorTxt != _cornerTextColorId || propHandSty != _handStyleId || propHandCol != _handColorId ||
                propSecSty != _secondStyleId || propAccent != _accentColor
            );
            if (drifted) {
                ThemeConfig.applyPresetToProperties(presetId);
            }
        } else {
            safeIdxCol = ThemeConfig.resolveSafeIndexColor(newDial, propIdxCol);
            if (safeIdxCol != propIdxCol) {
                try {
                    Properties.setValue("IndexColor", safeIdxCol);
                } catch (ex) {
                }
            }
            _topTextColorId    = propTopTxt;
            _subTextColorId    = propSubTxt;
            _cornerTextColorId = propCorTxt;
            _handStyleId       = propHandSty;
            _handColorId       = propHandCol;
            _secondStyleId     = propSecSty;
            _accentColor       = propAccent;
        }

        var rawUni = ThemeConfig.clampId(safeGetProp("UnifiedColor"), ThemeConfig.UNIFIED_COLOR_COUNT, 0);
        var newUni = ThemeConfig.resolveSafeUnifiedColor(newDial, rawUni);

        if (newDial != _dialColorId || newIdxSty != _indexStyleId || safeIdxCol != _indexColorId ||
            newSubRing != _subRingColorId || _accentColor != prevAccent || newUni != _unifiedColorId) {
            _dialBufDirty = true;
        }
        if (newUni != _unifiedColorId) {
            _cachedTopArcKey = -999999;
        }

        _dialColorId       = newDial;
        _indexStyleId      = newIdxSty;
        _indexColorId      = safeIdxCol;
        _subRingColorId    = newSubRing;
        _unifiedColorId    = newUni;
        reloadAodStyle();

        // v1.2.0 데이터 슬롯 설정 로드 (서브다이얼 구성이 바뀌면 다이얼 베이스 버퍼 갱신)
        var newTopArc = ThemeConfig.clampId(safeGetProp("TopArcMode"),      ThemeConfig.TOP_ARC_COUNT, 1);
        var newSub9   = ThemeConfig.clampId(safeGetProp("Sub9Data"),        ThemeConfig.SUB9_DATA_COUNT, 1);
        var newSub3   = ThemeConfig.clampId(safeGetProp("Sub3Data"),        ThemeConfig.SUB3_DATA_COUNT, 1);
        var newSub6   = ThemeConfig.clampId(safeGetProp("Sub6Data"),        ThemeConfig.SUB6_DATA_COUNT, 1);
        var newCorner = ThemeConfig.clampId(safeGetProp("CornerRightMode"), ThemeConfig.CORNER_RIGHT_COUNT, 1);

        if (newSub9 != _sub9Data || newSub3 != _sub3Data || newSub6 != _sub6Data) {
            _dialBufDirty = true;
        }
        if (newTopArc != _topArcMode) {
            _cachedTopArcKey = -999999;
        }
        _topArcMode      = newTopArc;
        _sub9Data        = newSub9;
        _sub3Data        = newSub3;
        _sub6Data        = newSub6;
        _cornerRightMode = newCorner;

        _isLightDial       = ThemeConfig.isLightDial(_dialColorId);
        _useStaticDial     = ThemeConfig.isDefaultStaticDial(_dialColorId, _indexStyleId, _indexColorId, _subRingColorId) &&
                             (_unifiedColorId == 0) &&
                             (_sub9Data == 1) && (_sub3Data == 1) && (_sub6Data == 1);

        // 현재 활성 슬롯에 필요한 Complication만 선택 구독 + 6시 숨김 시 일출/일몰 조회 스킵
        var compMask = 0;
        if (_sub9Data == 1 || _sub3Data == 3) { compMask |= 1; }  // Recovery Time
        if (_topArcMode == 1 || _sub9Data == 5) { compMask |= 2; } // Weekly Run Distance
        if (_sub3Data == 1) { compMask |= 4; }                     // VO2 MAX
        if (_topArcMode == 4 || _sub9Data == 1 || _sub3Data == 3 || _sub6Data == 3) { compMask |= 8; } // Body Battery
        if (_sub9Data == 3 || _sub3Data == 2) { compMask |= 16; }  // Stress
        _data.syncComplicationSubscriptions(compMask);

        _data.configure(_language, _timeFormat, _tempUnit, (_sub6Data != 0));
        refreshResolvedColors();
        if (_layoutReady) {
            syncHandBitmaps();
            if (_dialBufDirty) {
                rebuildDialCache();
            }
        }
        syncSweepTimer();
    }

    private function refreshResolvedColors() as Void {
        var effDialId = _lowBatDarkOverride ? 0 : _dialColorId;
        var effUni = (_unifiedColorId > 0) ? ThemeConfig.resolveSafeUnifiedColor(effDialId, _unifiedColorId) : 0;
        if (effUni > 0) {
            _uniPrimary     = ThemeConfig.getUnifiedPrimary(effUni);
            _uniMuted       = ThemeConfig.getUnifiedMuted(effUni);
            _uniDark        = ThemeConfig.getUnifiedDark(effUni);
            _colTopText     = _uniPrimary;
            _colWeeklyText  = _uniPrimary;
            _colSubMain     = _uniPrimary;
            _colSubMuted    = _uniMuted;
            _colSubMuted6   = _uniMuted;
            _colCornerMain  = _uniPrimary;
            _colCornerFrame = _uniMuted;
            _colDualCity    = _uniMuted;
            _colDualTime    = _uniPrimary;
        } else {
            _uniPrimary     = -1;
            _uniMuted       = -1;
            _uniDark        = -1;
            _colTopText     = ThemeConfig.resolveTextColor(_topTextColorId,    effDialId, 0xF2F5F8, 0x111827);
            _colWeeklyText  = ThemeConfig.resolveTextColor(_topTextColorId,    effDialId, 0xC8D0DC, 0x1F2937);
            _colSubMain     = ThemeConfig.resolveTextColor(_subTextColorId,    effDialId, 0xAEB6C2, 0x111827);
            _colSubMuted    = ThemeConfig.resolveTextColor(_subTextColorId,    effDialId, 0x8C95A2, 0x4B5563);
            _colSubMuted6   = ThemeConfig.resolveTextColor(_subTextColorId,    effDialId, 0x767E8A, 0x4B5563);
            _colCornerMain  = ThemeConfig.resolveTextColor(_cornerTextColorId, effDialId, 0xB4BCC8, 0x1F2937);
            _colCornerFrame = ThemeConfig.resolveTextColor(_cornerTextColorId, effDialId, 0x9AA4B0, 0x374151);
            _colDualCity    = ThemeConfig.resolveTextColor(_cornerTextColorId, effDialId, 0x8A94A0, 0x4B5563);
            _colDualTime    = ThemeConfig.resolveTextColor(_cornerTextColorId, effDialId, 0xC2CAD6, 0x111827);
        }
    }

    function shutdown() as Void {
        _isVisible = false;
        clearHideHands(false);
        stopSweepTimer();
        _data.shutdown();
    }

    function onShow() as Void {
        _isVisible = true;
        syncSweepTimer();
    }

    function onHide() as Void {
        _isVisible = false;
        clearHideHands(false);
        stopSweepTimer();
    }

    private function syncSweepTimer() as Void {
        // 저배터리(15% 이하)에서는 초침·스윕 타이머 자동 중단으로 배터리 보호
        var shouldRun = _isVisible && !_isSleeping && !_handsHidden && _showSeconds && (_secondMode == 1) && !_data.isLowBatteryFast();
        if (shouldRun && !_sweepTimerRunning) {
            if (_sweepTimer == null) {
                _sweepTimer = new Timer.Timer();
            }
            var t = _sweepTimer;
            if (t != null) {
                try {
                    _sweepAnchored = false;
                    t.start(method(:onSweepTick), SWEEP_INTERVAL_MS, true);
                    _sweepTimerRunning = true;
                } catch (ex) {
                    _sweepTimerRunning = false;
                }
            }
        } else if (!shouldRun && _sweepTimerRunning) {
            stopSweepTimer();
        }
    }

    private function stopSweepTimer() as Void {
        var t = _sweepTimer;
        if (t != null && _sweepTimerRunning) {
            try {
                t.stop();
            } catch (ex) {
            }
        }
        _sweepTimerRunning = false;
        _sweepAnchored = false;
    }

    function onSweepTick() as Void {
        if (_isSleeping || !_isVisible || _handsHidden || _data.isLowBatteryFast()) {
            stopSweepTimer();
            return;
        }
        WatchUi.requestUpdate();
    }

    // 화면 길게 누르기(onPress) 처리:
    // - 9시(바디배터리) / 3시(심박) / 6시(걸음 수) 서브다이얼 내부: 해당 상세 위젯 열기
    // - 그 외 영역(중앙/상단 등): 4초간 시침·분침·초침 일시 숨김 (다시 누르면 즉시 복귀)
    function handlePress(x as Number, y as Number) as Boolean {
        if (_isSleeping || x < 0 || x > _w || y < 0 || y > _h) {
            return false;
        }
        var hitR2 = _subR * _subR;

        var hasExitTo = (Toybox has :Complications) && (Complications has :exitTo);

        // 9시 서브다이얼: 현재 설정된 데이터 위젯 열기 (숨김이면 바늘 숨김 토글)
        var dx9 = x - _sub9X;
        var dy9 = y - _sub9Y;
        if (_sub9Data != 0 && (dx9 * dx9 + dy9 * dy9) <= hitR2) {
            if (hasExitTo && launchSideSlotComplication(_sub9Data, false)) {
                clearHideHands(false);
                return true;
            }
            toggleHideHands();
            return true;
        }

        // 3시 서브다이얼: 현재 설정된 데이터 위젯 열기
        var dx3 = x - _sub3X;
        var dy3 = y - _sub3Y;
        if (_sub3Data != 0 && (dx3 * dx3 + dy3 * dy3) <= hitR2) {
            if (hasExitTo && launchSideSlotComplication(_sub3Data, true)) {
                clearHideHands(false);
                return true;
            }
            toggleHideHands();
            return true;
        }

        // 6시 서브다이얼: 현재 설정된 데이터 위젯 열기
        var dx6 = x - _sub6X;
        var dy6 = y - _sub6Y;
        if (_sub6Data != 0 && _sub6Data != 4 && (dx6 * dx6 + dy6 * dy6) <= hitR2) {
            var ok6 = false;
            if (hasExitTo) {
                if (_sub6Data == 1) { ok6 = launchComplication(Complications.COMPLICATION_TYPE_STEPS); }
                else if (_sub6Data == 2 && (Complications has :COMPLICATION_TYPE_BATTERY)) { ok6 = launchComplication(Complications.COMPLICATION_TYPE_BATTERY); }
                else if (_sub6Data == 3) { ok6 = launchComplication(Complications.COMPLICATION_TYPE_BODY_BATTERY); }
            }
            if (ok6) {
                clearHideHands(false);
                return true;
            }
            toggleHideHands();
            return true;
        }

        // 그 외 영역 길게 누르기: 바늘 4초 일시 숨김 / 즉시 복귀 토글
        toggleHideHands();
        return true;
    }

    private function launchSideSlotComplication(slotMode as Number, isSub3 as Boolean) as Boolean {
        if (!isSub3) {
            if (slotMode == 1) { return launchComplication(Complications.COMPLICATION_TYPE_BODY_BATTERY); }
            if (slotMode == 2 && (Complications has :COMPLICATION_TYPE_BATTERY)) { return launchComplication(Complications.COMPLICATION_TYPE_BATTERY); }
            if (slotMode == 3 && (Complications has :COMPLICATION_TYPE_STRESS))  { return launchComplication(Complications.COMPLICATION_TYPE_STRESS); }
            if (slotMode == 4) { return launchComplication(Complications.COMPLICATION_TYPE_STEPS); }
            if (slotMode == 5) { return launchComplication(Complications.COMPLICATION_TYPE_WEEKLY_RUN_DISTANCE); }
        } else {
            if (slotMode == 1) { return launchComplication(Complications.COMPLICATION_TYPE_HEART_RATE); }
            if (slotMode == 2 && (Complications has :COMPLICATION_TYPE_STRESS))  { return launchComplication(Complications.COMPLICATION_TYPE_STRESS); }
            if (slotMode == 3) { return launchComplication(Complications.COMPLICATION_TYPE_BODY_BATTERY); }
            if (slotMode == 4 && (Complications has :COMPLICATION_TYPE_BATTERY)) { return launchComplication(Complications.COMPLICATION_TYPE_BATTERY); }
        }
        return false;
    }

    private function launchComplication(compType as Complications.Type) as Boolean {
        if (!(Toybox has :Complications) || !(Complications has :exitTo)) {
            return false;
        }
        try {
            var cid = new Complications.Id(compType);
            Complications.exitTo(cid);
            return true;
        } catch (ex) {
            return false;
        }
    }

    private function toggleHideHands() as Void {
        if (_handsHidden) {
            clearHideHands(true);
            return;
        }
        _handsHidden = true;
        stopSweepTimer();
        stopHideHandsTimer();
        if (_hideHandsTimer == null) {
            _hideHandsTimer = new Timer.Timer();
        }
        var t = _hideHandsTimer;
        if (t != null) {
            try {
                t.start(method(:onHideHandsTimeout), HIDE_HANDS_MS, false);
            } catch (ex) {
            }
        }
        WatchUi.requestUpdate();
    }

    function onHideHandsTimeout() as Void {
        clearHideHands(true);
    }

    private function clearHideHands(redraw as Boolean) as Void {
        stopHideHandsTimer();
        if (_handsHidden) {
            _handsHidden = false;
            syncSweepTimer();
            if (redraw) {
                WatchUi.requestUpdate();
            }
        }
    }

    private function stopHideHandsTimer() as Void {
        var t = _hideHandsTimer;
        if (t != null) {
            try {
                t.stop();
            } catch (ex) {
            }
        }
    }

    function onLayout(dc as Dc) as Void {
        _w = dc.getWidth();
        _h = dc.getHeight();
        _cx = _w / 2;
        _cy = _h / 2;
        _r  = (_w < _h ? _w : _h) / 2;

        _subR  = (_r * 0.315f).toNumber();
        var offSide = (_r * 0.495f).toNumber();
        var offSideY = (_r * 0.020f).toNumber();
        var offDown = (_r * 0.505f).toNumber();

        _sub9X = _cx - offSide; _sub9Y = _cy + offSideY;
        _sub3X = _cx + offSide; _sub3Y = _cy + offSideY;
        _sub6X = _cx;           _sub6Y = _cy + offDown;
        _hrDx  = (_r * 0.016f).toNumber();
        _hrDy  = (_r * 0.025f).toNumber();
        _mnDx  = (_r * 0.020f).toNumber();
        _mnDy  = (_r * 0.032f).toNumber();

        _hasAntiAlias      = (dc has :setAntiAlias);
        _hasDrawRadialText = (dc has :drawRadialText);
        _hasCreateColor    = (Graphics has :createColor);
        _hasSetFill        = (dc has :setFill);
        _hasSetStroke      = (dc has :setStroke);
        _hasBilinear       = (Graphics has :FILTER_MODE_BILINEAR);
        _hasDrawBitmap2    = (dc has :drawBitmap2) && (Graphics has :AffineTransform);
        _hasBufferedBitmap = (Graphics has :createBufferedBitmap);

        var ds = System.getDeviceSettings();
        _requiresBurnInProtection = (ds != null && (ds has :requiresBurnInProtection)) ? ds.requiresBurnInProtection : true;

        _cachedHrPolyVersion = -1;
        _cachedHrPolyX = -1;
        _cachedStressVerL = -1;
        _cachedStressVerR = -1;
        _cachedStressVal = -999;
        _cachedTopArcKey = -999999;
        _cachedSubWeeklyKey = -1;
        _cachedTempStr = "";
        _cachedBbVal = -999;
        _cachedRecText = "";
        _cachedVo2Val = -1;
        _cachedHrVal = -999;
        _cachedStepsVal = -1;
        _cachedGoalVal = -1;
        _cachedSunTime = "";
        _cachedSunAmPm = "";
        _cachedSunFullStr = "";
        _cachedRiseStr = "";
        _cachedSetStr = "";
        _cachedBatPct = -1;
        _cachedBatDaysVal = -999;
        _cachedDualCity = "";
        _cachedWeeklyIconOpts = null;
        _cachedHrAngleStep = -99999;
        _cachedMnAngleStep = -99999;
        _cachedHrOpts = null;
        _cachedMnOpts = null;

        loadAssets();
        _layoutReady = true;
        syncHandBitmaps();
        _dialBufDirty = true;
        rebuildDialCache();
    }

    private function loadAssets() as Void {
        _fontMicro      = WatchUi.loadResource(Rez.Fonts.FontMicro) as Graphics.FontType;
        _fontSmall      = WatchUi.loadResource(Rez.Fonts.FontSmall) as Graphics.FontType;
        _fontMedium     = WatchUi.loadResource(Rez.Fonts.FontMedium) as Graphics.FontType;
        _fontLarge      = WatchUi.loadResource(Rez.Fonts.FontLarge) as Graphics.FontType;

        var weeklyPx = (_r * 0.132f).toNumber();
        if (weeklyPx < 18) { weeklyPx = 18; }
        var vo2Px = (_subR * 0.238f).toNumber();
        if (vo2Px < 12) { vo2Px = 12; }
        _vecFontWeekly = loadVectorFont(weeklyPx);
        _vecFontVo2    = loadVectorFont(vo2Px);

        _wxSun          = WatchUi.loadResource(Rez.Drawables.WxSun) as Graphics.BitmapType;
        _wxPartly       = WatchUi.loadResource(Rez.Drawables.WxPartly) as Graphics.BitmapType;
        _wxCloud        = WatchUi.loadResource(Rez.Drawables.WxCloud) as Graphics.BitmapType;
        _wxRain         = WatchUi.loadResource(Rez.Drawables.WxRain) as Graphics.BitmapType;
        _wxSnow         = WatchUi.loadResource(Rez.Drawables.WxSnow) as Graphics.BitmapType;
        _btOff          = WatchUi.loadResource(Rez.Drawables.BtOff) as Graphics.BitmapType;
        _icRun          = WatchUi.loadResource(Rez.Drawables.IcRun) as Graphics.BitmapType;
        _icBolt         = WatchUi.loadResource(Rez.Drawables.IcBolt) as Graphics.BitmapType;
        _icHeart        = WatchUi.loadResource(Rez.Drawables.IcHeart) as Graphics.BitmapType;
        _icSteps        = WatchUi.loadResource(Rez.Drawables.IcSteps) as Graphics.BitmapType;
        _icRecov        = WatchUi.loadResource(Rez.Drawables.IcRecov) as Graphics.BitmapType;
    }

    // 커스텀 바늘/밝은 다이얼 사용 시 미사용 바늘 비트맵 4종을 해제하여 Graphics Pool 절약
    private function syncHandBitmaps() as Void {
        var effLight = _isLightDial && !_lowBatDarkOverride;
        var needBmpHands = (_handStyleId == 0 && _handColorId == 0 && !effLight && _unifiedColorId == 0);
        if (needBmpHands) {
            if (_handHour == null) {
                try {
                    _handHour       = WatchUi.loadResource(Rez.Drawables.HandHour) as Graphics.BitmapType;
                    _handMin        = WatchUi.loadResource(Rez.Drawables.HandMin) as Graphics.BitmapType;
                    _handHourShadow = WatchUi.loadResource(Rez.Drawables.HandHourShadow) as Graphics.BitmapType;
                    _handMinShadow  = WatchUi.loadResource(Rez.Drawables.HandMinShadow) as Graphics.BitmapType;
                } catch (ex) {
                    _handHour = null;
                    _handMin = null;
                    _handHourShadow = null;
                    _handMinShadow = null;
                }
            }
        } else {
            _handHour = null;
            _handMin = null;
            _handHourShadow = null;
            _handMinShadow = null;
            _cachedHrOpts = null;
            _cachedMnOpts = null;
        }
    }

    private function getSub9Track() as Number {
        if (_sub9Data == 0) { return 0; }
        if (_sub9Data == 3) { return 2; }
        return 1;
    }

    private function getSub3Track() as Number {
        if (_sub3Data == 0) { return 0; }
        if (_sub3Data == 1 || _sub3Data == 2) { return 2; }
        return 1;
    }

    private function getSub6Track() as Number {
        if (_sub6Data == 0) { return 0; }
        if (_sub6Data == 4) { return 4; }
        return 3;
    }

    // 기본 정적 다이얼(_dialBg)과 커스텀 다이얼 오프스크린 버퍼(_customDialRef)를 상호 배타적으로 관리 (Graphics Pool 절약)
    private function rebuildDialCache() as Void {
        _dialBufDirty = false;
        var effDialId  = _lowBatDarkOverride ? 0 : _dialColorId;
        var effIdxCol  = _lowBatDarkOverride ? ThemeConfig.resolveSafeIndexColor(0, _indexColorId) : _indexColorId;
        var useStatic  = _useStaticDial && !_lowBatDarkOverride;

        if (useStatic) {
            _customDialRef = null;
            if (_dialBg == null) {
                try {
                    _dialBg = WatchUi.loadResource(Rez.Drawables.DialBg) as Graphics.BitmapType;
                } catch (ex) {
                    _dialBg = null;
                }
            }
            if (_dialBg != null) {
                _bgX = (_w - _dialBg.getWidth()) / 2;
                _bgY = (_h - _dialBg.getHeight()) / 2;
            }
            return;
        }

        // 커스텀 다이얼 활성화: 기본 비트맵 해제 후 단일 BufferedBitmap에 1회 합성
        _dialBg = null;
        if (_hasBufferedBitmap) {
            try {
                if (_customDialRef == null) {
                    _customDialRef = Graphics.createBufferedBitmap({ :width => _w, :height => _h });
                }
                var ref = _customDialRef;
                if (ref != null) {
                    var bmp = ref.get();
                    if (bmp instanceof Graphics.BufferedBitmap) {
                        var bdc = bmp.getDc();
                        DialRenderer.drawCustomDial(
                            bdc, _w, _h, _cx, _cy, _r,
                            _subR, _sub9X, _sub9Y, _sub3X, _sub3Y, _sub6X, _sub6Y,
                            effDialId, _indexStyleId, effIdxCol, _subRingColorId,
                            _accentColor, _fontSmall, _fontMicro, _hasAntiAlias,
                            getSub9Track(), getSub3Track(), getSub6Track(),
                            _uniPrimary, _uniMuted
                        );
                        return;
                    }
                }
            } catch (ex) {
                _customDialRef = null;
            }
        }
    }

    private function loadVectorFont(pxSize as Number) as Graphics.VectorFont? {
        if (!(Graphics has :getVectorFont)) {
            return null;
        }
        var faces = [
            "RobotoCondensedRegular",
            "RobotoRegular",
            "BionicRegular",
            "Swiss721Regular",
            "RobotoCondensedBold",
            "RobotoBold",
            "BionicBold",
            "Swiss721Bold",
            "NotoSansRegular"
        ] as Array<String>;
        try {
            var vf = Graphics.getVectorFont({ :face => faces, :size => pxSize });
            if (vf != null) {
                return vf;
            }
        } catch (ex) {
        }
        return null;
    }

    function onUpdate(dc as Dc) as Void {
        var nowMoment = Time.now();
        _data.beginFrame(nowMoment);
        var mainGreg = Gregorian.info(nowMoment, Time.FORMAT_SHORT);

        // --- AOD (절전 모드): AMOLED 기기는 번인 방지용 초저전력 1px 픽셀시프트 아웃라인 ---
        if (_isSleeping && _requiresBurnInProtection) {
            drawAodFace(dc, mainGreg);
            return;
        }

        if (_hasAntiAlias) {
            dc.setAntiAlias(true);
        }

        // 저배터리(15% 이하) 상태 갱신 (15초 TTL 캐시) 및 AMOLED 밝은 다이얼 자동 다크 절전 전환
        var isLowBat = _data.isLowBattery();
        var wantDarkOverride = isLowBat && _requiresBurnInProtection && _isLightDial;
        if (wantDarkOverride != _lowBatDarkOverride) {
            _lowBatDarkOverride = wantDarkOverride;
            _dialBufDirty = true;
            refreshResolvedColors();
            syncHandBitmaps();
        }
        syncSweepTimer();

        var effDialId = _lowBatDarkOverride ? 0 : _dialColorId;
        var effLight  = _isLightDial && !_lowBatDarkOverride;
        var useStatic = _useStaticDial && !_lowBatDarkOverride;

        // --- 1. 다이얼 바탕 (기본 정적 비트맵 또는 커스텀 캐시 버퍼 / 폴백 직그리기) ---
        if (_dialBufDirty) {
            rebuildDialCache();
        }
        if (useStatic) {
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
            dc.clear();
            if (_dialBg != null) {
                dc.drawBitmap(_bgX, _bgY, _dialBg);
            }
        } else {
            var drewBuf = false;
            var ref = _customDialRef;
            if (ref != null) {
                var bmp = ref.get();
                if (bmp instanceof Graphics.BufferedBitmap) {
                    dc.drawBitmap(0, 0, bmp);
                    drewBuf = true;
                }
            }
            if (!drewBuf) {
                var effIdxCol = _lowBatDarkOverride ? ThemeConfig.resolveSafeIndexColor(0, _indexColorId) : _indexColorId;
                DialRenderer.drawCustomDial(
                    dc, _w, _h, _cx, _cy, _r,
                    _subR, _sub9X, _sub9Y, _sub3X, _sub3Y, _sub6X, _sub6Y,
                    effDialId, _indexStyleId, effIdxCol, _subRingColorId,
                    _accentColor, _fontSmall, _fontMicro, _hasAntiAlias,
                    getSub9Track(), getSub3Track(), getSub6Track(),
                    _uniPrimary, _uniMuted
                );
            }
        }

        // --- 2. 동적 데이터 오버레이 (v1.2.0 5개 슬롯 자유 커스터마이징) ---
        drawTopWeeklyArc(dc, effDialId, effLight);
        drawTopDateWeather(dc, mainGreg, effDialId);
        drawSideSubdialSlot(dc, _sub9X, _sub9Y, _sub9Data, false, effDialId, effLight);
        drawSideSubdialSlot(dc, _sub3X, _sub3Y, _sub3Data, true, effDialId, effLight);
        drawBottomSubdialSlot(dc, effDialId, effLight);
        drawBatteryCorner(dc, effDialId);
        drawDualTimeCorner(dc, effDialId);

        // --- 3. 바늘 일시 숨김 모드: 시침·분침·초침을 숨기고 중앙 피벗 핀만 표시 ---
        if (_handsHidden) {
            var pinR = (_r * 0.018f).toNumber();
            if (pinR < 3) { pinR = 3; }
            dc.setColor(effLight ? 0x374151 : 0x6E7682, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(_cx, _cy, pinR);
            dc.setColor(0x181A1E, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(_cx, _cy, pinR - 1);
            return;
        }

        // --- 4. 시침 / 분침 / 초침 각도 계산 (단일 연속 시간 totalSec에서 3개 바늘 동시 산출) ---
        var totalSec = computeContinuousTotalSec(mainGreg);
        var secPart  = totalSec - (Math.floor(totalSec / 60.0d) * 60.0d);
        var minPart  = (totalSec / 60.0d) - (Math.floor(totalSec / 3600.0d) * 60.0d);
        var hourPart = (totalSec / 3600.0d) - (Math.floor(totalSec / 43200.0d) * 12.0d);

        var hourAngle = (hourPart * (Math.PI / 6.0d)).toFloat();
        var minAngle  = (minPart  * (Math.PI / 30.0d)).toFloat();
        var secAngle  = (secPart  * (Math.PI / 30.0d)).toFloat();

        if (_handStyleId == 0 && _handColorId == 0 && !effLight && _uniPrimary < 0) {
            if (!drawRotatedBitmapHand(dc, _handHour, _handHourShadow, hourAngle, HOUR_PIVOT_RATIO_Y, _hrDx, _hrDy, false)) {
                HandRenderer.drawHand(dc, _cx, _cy, hourAngle, _r * 0.62f, _r * 0.056f, 0, 0, false, false, _hrDx, _hrDy, _hasCreateColor, _hasSetFill, -1, -1);
            }
            if (!drawRotatedBitmapHand(dc, _handMin, _handMinShadow, minAngle, MIN_PIVOT_RATIO_Y, _mnDx, _mnDy, true)) {
                HandRenderer.drawHand(dc, _cx, _cy, minAngle, _r * 0.88f, _r * 0.045f, 0, 0, true, false, _mnDx, _mnDy, _hasCreateColor, _hasSetFill, -1, -1);
            }
        } else {
            HandRenderer.drawHand(dc, _cx, _cy, hourAngle, _r * 0.62f, _r * 0.056f, _handStyleId, _handColorId, false, effLight, _hrDx, _hrDy, _hasCreateColor, _hasSetFill, _uniPrimary, _uniDark);
            HandRenderer.drawHand(dc, _cx, _cy, minAngle,  _r * 0.88f, _r * 0.045f, _handStyleId, _handColorId, true,  effLight, _mnDx, _mnDy, _hasCreateColor, _hasSetFill, _uniPrimary, _uniDark);
        }

        // --- 5. 초침 (6종 디자인, 절전·저배터리(<=15%) 시 자동 숨김) + 중앙 메탈릭/강조 캡 ---
        if (_showSeconds && !_isSleeping && !isLowBat) {
            var secCol = (_uniPrimary >= 0) ? _uniPrimary : _accentColor;
            HandRenderer.drawSecondHand(dc, _cx, _cy, _r, secAngle, _secondStyleId, secCol, effLight, _hasCreateColor, _hasSetStroke, _hasSetFill);
        }
        drawCenterCap(dc, effLight);
    }

    // 단일 연속 초(0..86400) 계산: 시침·분침·초침이 같은 연속 기준을 공유해 분 경계(59->00) 역전 원천 차단
    private function computeContinuousTotalSec(tInfo as Gregorian.Info) as Double {
        var clkTotal = (tInfo.hour * 3600 + tInfo.min * 60 + tInfo.sec).toDouble();
        if (!_sweepTimerRunning || _secondMode != 1 || !_showSeconds || _isSleeping) {
            return clkTotal;
        }

        var nowMs = System.getTimer();
        if (!_sweepAnchored) {
            _sweepAnchorTotalSec = clkTotal;
            _sweepAnchorMs = nowMs;
            _sweepAnchored = true;
            return clkTotal;
        }

        var elapsedMs = nowMs - _sweepAnchorMs;
        if (elapsedMs < 0) {
            _sweepAnchorTotalSec = clkTotal;
            _sweepAnchorMs = nowMs;
            return clkTotal;
        }

        var contTotal = _sweepAnchorTotalSec + (elapsedMs.toDouble() / 1000.0d);
        while (contTotal >= 86400.0d) {
            contTotal -= 86400.0d;
            _sweepAnchorTotalSec -= 86400.0d;
        }

        var diff = contTotal - clkTotal;
        if (diff > 43200.0d)  { diff -= 86400.0d; }
        if (diff < -43200.0d) { diff += 86400.0d; }

        if (diff > 2.0d || diff < -1.5d) {
            _sweepAnchorTotalSec = clkTotal;
            _sweepAnchorMs = nowMs;
            return clkTotal;
        }

        return contTotal;
    }

    // ========================================================================
    // AOD (Always-On Display) — 활성 테마와 독립된 5종 전용 디자인 (A1..A5, 기본값 A1)
    // 서브다이얼·초침 제거 / 순수 블랙(#000000) / 시침·분침 + 날짜·요일 + 세계시간 / 매분 비중첩 픽셀 시프트
    // ========================================================================
    (:iconMenu)
    private function reloadAodStyle() as Void {
        _aodStyleId = ThemeConfig.clampId(safeGetProp("AodStyle"), ThemeConfig.AOD_STYLE_COUNT, 4);
    }

    (:noIconMenu)
    private function reloadAodStyle() as Void {
    }

    (:noIconMenu)
    private function drawAodFace(dc as Dc, tInfo as Gregorian.Info) as Void {
    }

    (:iconMenu)
    private function drawAodFace(dc as Dc, tInfo as Gregorian.Info) as Void {
        if (_hasAntiAlias) {
            dc.setAntiAlias(false);
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var shiftIdx = tInfo.min % 8;
        var ox = _cx + AOD_SHIFT_X[shiftIdx];
        var oy = _cy + AOD_SHIFT_Y[shiftIdx];
        var rf = _r.toFloat();
        var justC = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        var st = _aodStyleId;
        var hasWorld = (_dualZone > 0);
        var worldCity = "";
        var worldTime = "";
        if (hasWorld) {
            var dual = _data.getDualTimeDisplay(_dualZone);
            worldCity = dual[:city] as String;
            var wt = dual[:time] as String;
            var wap = dual[:ampm] as String;
            worldTime = (wap.length() > 0) ? (wt + " " + wap) : wt;
        }

        dc.setPenWidth(1);

        var handShape = :sword;
        var hrCol = 0x808A98;
        var mnCol = 0x909AA8;
        var tipCol = -1;
        var capCol = 0x9E5824;

        if (st == 0) {
            // A1. Dress Minimal
            for (var h = 0; h < 12; h++) {
                var sinA = AOD_SIN12[h];
                var cosA = AOD_COS12[h];
                if (h == 0) {
                    dc.setColor(0x9E5824, Graphics.COLOR_TRANSPARENT);
                    var y1 = oy - (rf * 0.95f).toNumber();
                    var y2 = oy - (rf * 0.87f).toNumber();
                    dc.drawLine(ox - 3, y1, ox - 3, y2);
                    dc.drawLine(ox + 3, y1, ox + 3, y2);
                } else if ((h % 3) == 0) {
                    dc.setColor(0x565F6D, Graphics.COLOR_TRANSPARENT);
                    dc.drawLine(
                        ox + (sinA * rf * 0.88f).toNumber(), oy - (cosA * rf * 0.88f).toNumber(),
                        ox + (sinA * rf * 0.95f).toNumber(), oy - (cosA * rf * 0.95f).toNumber()
                    );
                } else {
                    dc.setColor(0x404854, Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(
                        ox + (sinA * rf * 0.92f).toNumber() - 1,
                        oy - (cosA * rf * 0.92f).toNumber() - 1, 2, 2
                    );
                }
            }
            dc.setColor(0x6E7785, Graphics.COLOR_TRANSPARENT);
            dc.drawText(ox, oy - (rf * 0.44f).toNumber(), _fontMicro, _data.formatDateString(tInfo), justC);
            if (hasWorld) {
                dc.setColor(0x586270, Graphics.COLOR_TRANSPARENT);
                dc.drawText(ox, oy + (rf * 0.46f).toNumber(), _fontMicro, worldCity + "  " + worldTime, justC);
            }
            handShape = :dauphine;
            hrCol = 0x808A98; mnCol = 0x909AA8; capCol = 0x9E5824;

        } else if (st == 1) {
            // A2. Night Lume Pilot
            for (var h = 0; h < 12; h++) {
                var sinA = AOD_SIN12[h];
                var cosA = AOD_COS12[h];
                if (h == 0) {
                    dc.setColor(0x58A668, Graphics.COLOR_TRANSPARENT);
                    var ty = oy - (rf * 0.95f).toNumber();
                    var by = oy - (rf * 0.86f).toNumber();
                    var hw = (rf * 0.044f).toNumber();
                    dc.drawLine(ox, ty, ox - hw, by);
                    dc.drawLine(ox - hw, by, ox + hw, by);
                    dc.drawLine(ox + hw, by, ox, ty);
                } else if ((h % 3) == 0) {
                    dc.setColor(0x4B8258, Graphics.COLOR_TRANSPARENT);
                    dc.drawLine(
                        ox + (sinA * rf * 0.87f).toNumber(), oy - (cosA * rf * 0.87f).toNumber(),
                        ox + (sinA * rf * 0.95f).toNumber(), oy - (cosA * rf * 0.95f).toNumber()
                    );
                } else {
                    dc.setColor(0x3B6345, Graphics.COLOR_TRANSPARENT);
                    dc.drawCircle(
                        ox + (sinA * rf * 0.91f).toNumber(),
                        oy - (cosA * rf * 0.91f).toNumber(), 2
                    );
                }
            }
            dc.setColor(0x5C8F68, Graphics.COLOR_TRANSPARENT);
            dc.drawText(ox, oy - (rf * 0.44f).toNumber(), _fontMicro, _data.formatDateString(tInfo), justC);
            if (hasWorld) {
                dc.setColor(0x2B4A34, Graphics.COLOR_TRANSPARENT);
                var divY = oy + (rf * 0.34f).toNumber();
                var divW = (rf * 0.15f).toNumber();
                dc.drawLine(ox - divW, divY, ox + divW, divY);
                dc.setColor(0x5A7864, Graphics.COLOR_TRANSPARENT);
                dc.drawText(ox, oy + (rf * 0.47f).toNumber(), _fontMicro, worldCity + "  " + worldTime, justC);
            }
            handShape = :sword;
            hrCol = 0x6A7A70; mnCol = 0x76887D; tipCol = 0x58A668; capCol = 0x58A668;

        } else if (st == 2) {
            // A3. Bauhaus Ring (좌측 9시 날짜/요일 스택 · 우측 3시 세계시간 스택 · 시/분침 2색 구분)
            dc.setColor(0x252B34, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(ox, oy, (rf * 0.95f).toNumber());

            for (var h = 0; h < 12; h++) {
                var sinA = AOD_SIN12[h];
                var cosA = AOD_COS12[h];
                if ((h % 3) == 0) {
                    var lbl = (h == 0) ? "12" : h.format("%d");
                    dc.setColor((h == 0) ? 0x967F4E : 0x586170, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(
                        ox + (sinA * rf * 0.84f).toNumber(),
                        oy - (cosA * rf * 0.84f).toNumber(),
                        _fontMicro, lbl, justC
                    );
                } else {
                    dc.setColor(0x3C4450, Graphics.COLOR_TRANSPARENT);
                    dc.drawLine(
                        ox + (sinA * rf * 0.90f).toNumber(), oy - (cosA * rf * 0.90f).toNumber(),
                        ox + (sinA * rf * 0.95f).toNumber(), oy - (cosA * rf * 0.95f).toNumber()
                    );
                }
            }
            var splitDate = _data.formatAodDateSplit(tInfo);
            var sideX = (rf * 0.44f).toNumber();
            var lineOff = (rf * 0.055f).toNumber();
            if (lineOff < 8) { lineOff = 8; }
            dc.setColor(0x586270, Graphics.COLOR_TRANSPARENT);
            dc.drawText(ox - sideX, oy - lineOff, _fontMicro, splitDate[:dow] as String, justC);
            dc.setColor(0x7A8494, Graphics.COLOR_TRANSPARENT);
            dc.drawText(ox - sideX, oy + lineOff, _fontMicro, splitDate[:md] as String, justC);
            if (hasWorld) {
                dc.setColor(0x857044, Graphics.COLOR_TRANSPARENT);
                dc.drawText(ox + sideX, oy - lineOff, _fontMicro, worldCity, justC);
                dc.setColor(0x7A8494, Graphics.COLOR_TRANSPARENT);
                dc.drawText(ox + sideX, oy + lineOff, _fontMicro, worldTime, justC);
            }
            handShape = :baton;
            hrCol = 0x967F4E; mnCol = 0x8892A2; capCol = 0x967F4E;

        } else if (st == 3) {
            // A4. Vintage Amber (저블루라이트 앰버 단색 + 로마 카디널)
            for (var h = 0; h < 12; h++) {
                var sinA = AOD_SIN12[h];
                var cosA = AOD_COS12[h];
                if ((h % 3) == 0) {
                    var rom = (h == 0) ? "XII" : ((h == 3) ? "III" : ((h == 6) ? "VI" : "IX"));
                    dc.setColor((h == 0) ? 0xA46A2C : 0x704A22, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(
                        ox + (sinA * rf * 0.86f).toNumber(),
                        oy - (cosA * rf * 0.86f).toNumber(),
                        _fontMicro, rom, justC
                    );
                } else {
                    dc.setColor(0x54381A, Graphics.COLOR_TRANSPARENT);
                    dc.drawLine(
                        ox + (sinA * rf * 0.90f).toNumber(), oy - (cosA * rf * 0.90f).toNumber(),
                        ox + (sinA * rf * 0.95f).toNumber(), oy - (cosA * rf * 0.95f).toNumber()
                    );
                }
            }
            dc.setColor(0x8F5E29, Graphics.COLOR_TRANSPARENT);
            dc.drawText(ox, oy - (rf * 0.44f).toNumber(), _fontMicro, _data.formatDateString(tInfo), justC);
            if (hasWorld) {
                dc.setColor(0x764E23, Graphics.COLOR_TRANSPARENT);
                dc.drawText(ox, oy + (rf * 0.46f).toNumber(), _fontMicro, worldCity + "  " + worldTime, justC);
            }
            handShape = :sword;
            hrCol = 0x96622B; mnCol = 0xA87032; capCol = 0xA87032;

        } else {
            // A5. Tactical Radar (시안 12시 포인트 + 상·하단 1px 아크 브래킷)
            for (var h = 0; h < 12; h++) {
                var isCard = ((h % 3) == 0);
                var sinA = AOD_SIN12[h];
                var cosA = AOD_COS12[h];
                var rIn = rf * (isCard ? 0.87f : 0.90f);
                dc.setColor((h == 0) ? 0x3296B8 : (isCard ? 0x506070 : 0x35404C), Graphics.COLOR_TRANSPARENT);
                dc.drawLine(
                    ox + (sinA * rIn).toNumber(), oy - (cosA * rIn).toNumber(),
                    ox + (sinA * rf * 0.95f).toNumber(), oy - (cosA * rf * 0.95f).toNumber()
                );
            }
            var brR = (rf * 0.64f).toNumber();
            dc.setColor(0x2A4E5E, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(ox, oy, brR, Graphics.ARC_CLOCKWISE, 122, 58);
            dc.setColor(0x6C8494, Graphics.COLOR_TRANSPARENT);
            dc.drawText(ox, oy - (rf * 0.45f).toNumber(), _fontMicro, _data.formatDateString(tInfo), justC);
            if (hasWorld) {
                dc.setColor(0x2A4E5E, Graphics.COLOR_TRANSPARENT);
                dc.drawArc(ox, oy, brR, Graphics.ARC_COUNTER_CLOCKWISE, 238, 302);
                dc.setColor(0x528096, Graphics.COLOR_TRANSPARENT);
                dc.drawText(ox, oy + (rf * 0.46f).toNumber(), _fontMicro, worldCity + " · " + worldTime, justC);
            }
            handShape = :sword;
            hrCol = 0x728290; mnCol = 0x8598A8; capCol = 0x3296B8;
        }

        // 공통: 초침 제외 · 1px 중공 아웃라인 시침/분침 + 중앙 1px 링
        var hourAngle = (((tInfo.hour % 12) + (tInfo.min / 60.0)) * (Math.PI / 6.0)).toFloat();
        var minAngle  = (tInfo.min * (Math.PI / 30.0)).toFloat();

        drawAodHand(dc, ox, oy, hourAngle, rf * 0.58f, rf * 0.048f, handShape, hrCol, tipCol);
        drawAodHand(dc, ox, oy, minAngle,  rf * 0.85f, rf * 0.040f, handShape, mnCol, tipCol);

        dc.setColor(capCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        var capR = (rf * 0.028f).toNumber();
        if (capR < 4) { capR = 4; }
        dc.drawCircle(ox, oy, capR);
    }

    // ========================================================================
    // 1. 상단 12시 108° 아크 슬롯 (v1.2.0: 0=숨김, 1=주간 러닝 거리, 2=일일 걸음 수, 3=시계 배터리, 4=바디 배터리)
    // ========================================================================
    private function drawTopWeeklyArc(dc as Dc, effDialId as Number, effLight as Boolean) as Void {
        if (_topArcMode == 0) {
            return;
        }

        var rawRatio = 0.0f;
        var arcColor = _accentColor;
        var goalMet = false;
        var cacheKey = 0;
        var topIcon = _icRun;

        if (_topArcMode == 1) {
            // 주간 러닝 거리 (기본)
            var kmNow = _data.weeklyRunKm;
            rawRatio = kmNow / _weeklyGoalKm;
            goalMet = (rawRatio >= 1.0f);
            arcColor = goalMet ? 0x2ED573 : _accentColor;
            cacheKey = 10000000 + (kmNow * 10.0f).toNumber() * 2000 + _weeklyGoalKm.toNumber();
            topIcon = _icRun;
        } else if (_topArcMode == 2) {
            // 일일 걸음 수
            var st = _data.getStepsInfo();
            var steps = st[:steps] as Number;
            var goal = (_stepGoal > 0) ? _stepGoal : (st[:goal] as Number);
            if (goal <= 0) { goal = 10000; }
            rawRatio = steps.toFloat() / goal.toFloat();
            goalMet = (rawRatio >= 1.0f);
            arcColor = goalMet ? 0x2ED573 : _accentColor;
            cacheKey = 20000000 + (steps * 17) + (goal / 100);
            topIcon = _icSteps;
        } else if (_topArcMode == 3) {
            // 시계 배터리
            var bat = _data.getBatteryInfo();
            var pct = bat[:pct] as Number;
            rawRatio = pct.toFloat() / 100.0f;
            arcColor = (pct <= 15) ? 0xE53935 : ((pct <= 35) ? 0xD98828 : 0x2ED573);
            cacheKey = 30000000 + pct;
            topIcon = null;
        } else {
            // 바디 배터리
            var bb = _data.getBodyBattery();
            var bbVal = (bb != null) ? bb : 0;
            if (bbVal < 0) { bbVal = 0; }
            if (bbVal > 100) { bbVal = 100; }
            rawRatio = bbVal.toFloat() / 100.0f;
            arcColor = (bbVal <= 25) ? 0xD94038 : ((bbVal < 50) ? 0xD98828 : 0x38B2D8);
            cacheKey = 40000000 + ((bb != null) ? bbVal : -1);
            topIcon = _icBolt;
        }

        if (_uniPrimary >= 0) {
            arcColor = _uniPrimary;
            topIcon = null;
        }

        var arcR = (_r * 0.853f).toNumber();
        var ratio = rawRatio;
        if (ratio < 0.0f) { ratio = 0.0f; }
        if (ratio > 1.0f) { ratio = 1.0f; }

        var penW = (_r * 0.036f).toNumber();
        if (penW < 4) { penW = 4; }

        var sweep = (108.0f * ratio).toNumber();
        if (sweep < 3) { sweep = 3; }
        if (sweep > 108) { sweep = 108; }

        // 남은 미달성 구간: 점선 아크
        var remStart = 144 - sweep - 2;
        if (remStart > 36) {
            var dashW = (penW > 3) ? (penW - 2) : penW;
            dc.setPenWidth(dashW);
            dc.setColor((_uniPrimary >= 0) ? _uniDark : (effLight ? 0xAEB8C6 : 0x4E5664), Graphics.COLOR_TRANSPARENT);
            for (var deg = remStart; deg > 37; deg -= 9) {
                var endD = deg - 5;
                if (endD < 36) { endD = 36; }
                dc.drawArc(_cx, _cy, arcR, Graphics.ARC_CLOCKWISE, deg, endD);
            }
            dc.setPenWidth(1);
        }

        // 달성 구간 실선 아크
        dc.setPenWidth(penW);
        dc.setColor(arcColor, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(_cx, _cy, arcR, Graphics.ARC_CLOCKWISE, 144, 144 - sweep);
        dc.setPenWidth(1);

        // 숫자형 시 표시(I2/I3/I4/I6)일 때 상단 아크가 글자 뒷편에 깔리도록 상단 숫자 재출력
        if (_indexStyleId == 1 || _indexStyleId == 2 || _indexStyleId == 3 || _indexStyleId == 5) {
            var effIdxCol = _lowBatDarkOverride ? ThemeConfig.resolveSafeIndexColor(0, _indexColorId) : _indexColorId;
            DialRenderer.drawTopNumericOverlay(
                dc, _cx, _cy, _r,
                effDialId, _indexStyleId, effIdxCol, _accentColor, _uniPrimary,
                _fontSmall, _fontMicro
            );
        }

        // 곡선 라벨 + 접선 회전 아이콘 (값/모드 변경 시에만 재계산)
        var textR = (_r * 0.742f).toNumber();
        var vfW = _vecFontWeekly;
        if (_cachedTopArcKey != cacheKey) {
            _cachedTopArcKey = cacheKey;
            if (_topArcMode == 1) {
                var kmNow2 = _data.weeklyRunKm;
                var kmStr = (kmNow2 < 0.05f) ? "0" : kmNow2.format("%.1f");
                _cachedWeeklyLabel = kmStr + "/" + _weeklyGoalKm.format("%.0f") + "km";
            } else if (_topArcMode == 2) {
                var st2 = _data.getStepsInfo();
                var steps2 = st2[:steps] as Number;
                var goal2 = (_stepGoal > 0) ? _stepGoal : (st2[:goal] as Number);
                if (goal2 <= 0) { goal2 = 10000; }
                _cachedWeeklyLabel = formatWithCommas(steps2) + "/" + formatGoalCompact(goal2);
            } else if (_topArcMode == 3) {
                var bat2 = _data.getBatteryInfo();
                var pct2 = bat2[:pct] as Number;
                _cachedWeeklyLabel = "BATT " + pct2.format("%d") + "%";
            } else {
                var bb2 = _data.getBodyBattery();
                _cachedWeeklyLabel = (bb2 != null) ? (bb2.format("%d") + "/100") : "--/100";
            }
            _cachedWeeklyOffDeg = 0;
            _cachedWeeklyIconOpts = null;
            if (vfW != null && _hasDrawRadialText && topIcon != null) {
                var wPx = dc.getTextWidthInPixels(_cachedWeeklyLabel, vfW).toFloat();
                var iconW = topIcon.getWidth();
                var iconH = topIcon.getHeight();
                var radToDeg = 180.0f / Math.PI.toFloat();
                var halfTextDeg = ((wPx / 2.0f) / textR.toFloat()) * radToDeg;
                var iconCenterStepDeg = (((iconW.toFloat() * 0.42f) + 3.0f) / textR.toFloat()) * radToDeg;
                var iconTotalSpanDeg = (((iconW.toFloat() * 0.85f) + 3.0f) / textR.toFloat()) * radToDeg;
                _cachedWeeklyOffDeg = (iconTotalSpanDeg / 2.0f).toNumber();
                var iconAngleDeg = 90.0f - _cachedWeeklyOffDeg.toFloat() + halfTextDeg + iconCenterStepDeg;
                var iconRad = iconAngleDeg * Math.PI / 180.0d;
                _cachedWeeklyIconCX = _cx + (Math.cos(iconRad) * textR).toNumber();
                _cachedWeeklyIconCY = _cy - (Math.sin(iconRad) * textR).toNumber();
                _cachedWeeklyIconX = _cachedWeeklyIconCX - (iconW / 2);
                _cachedWeeklyIconY = _cachedWeeklyIconCY - (iconH / 2);
                if (_hasDrawBitmap2 && _bitmapTransformSupported) {
                    var iconRotRad = ((90.0d - iconAngleDeg.toDouble()) * Math.PI / 180.0d).toFloat();
                    var xf = new Graphics.AffineTransform();
                    xf.rotate(iconRotRad);
                    xf.translate(-(iconW.toFloat() / 2.0f), -(iconH.toFloat() / 2.0f));
                    _cachedWeeklyIconOpts = _hasBilinear
                        ? { :transform => xf, :filterMode => Graphics.FILTER_MODE_BILINEAR }
                        : { :transform => xf };
                }
            }
        }

        var label = _cachedWeeklyLabel;
        var weeklyTextCol = (_uniPrimary >= 0) ? _uniPrimary : (goalMet ? (effLight ? 0x15803D : 0x6BE6A0) : _colWeeklyText);
        dc.setColor(weeklyTextCol, Graphics.COLOR_TRANSPARENT);
        if (vfW != null && _hasDrawRadialText) {
            if (topIcon != null) {
                var iconOpts = _cachedWeeklyIconOpts;
                if (iconOpts != null && _hasDrawBitmap2 && _bitmapTransformSupported) {
                    try {
                        dc.drawBitmap2(_cachedWeeklyIconCX, _cachedWeeklyIconCY, topIcon, iconOpts);
                    } catch (ex) {
                        dc.drawBitmap(_cachedWeeklyIconX, _cachedWeeklyIconY, topIcon);
                    }
                } else {
                    dc.drawBitmap(_cachedWeeklyIconX, _cachedWeeklyIconY, topIcon);
                }
            }
            dc.drawRadialText(
                _cx,
                _cy,
                vfW,
                label,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER,
                90 - _cachedWeeklyOffDeg,
                textR,
                Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE
            );
        } else {
            var textY = _cy - (_r * 0.742f).toNumber();
            var labelW = dc.getTextWidthInPixels(label, _fontLarge);
            if (topIcon != null) {
                var iw = topIcon.getWidth();
                var ih = topIcon.getHeight();
                var gap = 5;
                var sx = _cx - ((iw + gap + labelW) / 2);
                dc.drawBitmap(sx, textY - (ih / 2), topIcon);
                dc.drawText(sx + iw + gap, textY, _fontLarge, label, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            } else {
                dc.drawText(_cx, textY, _fontLarge, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }
    }

    // ========================================================================
    // 2. 12시 날짜 + 날씨 아이콘 + 기온 (상단 아크 숨김 시 상단 여백에 맞춰 자연스럽게 상향 배치)
    // ========================================================================
    private function drawTopDateWeather(dc as Dc, now as Gregorian.Info, effDialId as Number) as Void {
        var dateY = _cy - (_r * ((_topArcMode == 0) ? 0.555f : 0.505f)).toNumber();
        var tempY = _cy - (_r * ((_topArcMode == 0) ? 0.395f : 0.350f)).toNumber();

        // 날짜 (선명한 _fontLarge)
        var dateStr = _data.formatDateString(now);
        var weather = _data.getWeatherSummary();
        var topCol = _colTopText;

        dc.setColor(topCol, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            _cx,
            dateY,
            _fontLarge,
            dateStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // 날씨 아이콘 + 기온 (폭 캐싱으로 8Hz 중복 측정 제거; 통합 단일 색상 모드에서는 단색 벡터 아이콘 사용)
        var tempStr = weather[:temp] as String;
        var wxSym = weather[:icon] as Symbol;
        if (!tempStr.equals(_cachedTempStr)) {
            _cachedTempStr = tempStr;
            _cachedTempW = dc.getTextWidthInPixels(tempStr, _fontLarge);
        }
        var tempW = _cachedTempW;
        var gap = (_r * 0.028f).toNumber();

        if (_uniPrimary >= 0) {
            var iconSz = (_r * 0.115f).toNumber();
            if (iconSz < 16) { iconSz = 16; }
            var totalW = iconSz + gap + tempW;
            var startX = _cx - (totalW / 2);
            drawMonoWeatherIcon(dc, startX, tempY, iconSz, wxSym);
            dc.setColor(topCol, Graphics.COLOR_TRANSPARENT);
            dc.drawText(
                startX + iconSz + gap,
                tempY,
                _fontLarge,
                tempStr,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
            );
            return;
        }

        var wxIcon = getWeatherIconBitmap(wxSym);
        if (wxIcon != null) {
            var iconW = wxIcon.getWidth();
            var iconH = wxIcon.getHeight();
            var totalW = iconW + gap + tempW;
            var startX = _cx - (totalW / 2);
            dc.drawBitmap(startX, tempY - (iconH / 2), wxIcon);
            dc.setColor(topCol, Graphics.COLOR_TRANSPARENT);
            dc.drawText(
                startX + iconW + gap,
                tempY,
                _fontLarge,
                tempStr,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
            );
        } else {
            dc.setColor(topCol, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_cx, tempY, _fontLarge, tempStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    // 통합 단일 색상 모드용 경량 단색 벡터 날씨 아이콘 (8Hz 무할당)
    private function drawMonoWeatherIcon(dc as Dc, ix as Number, cy as Number, sz as Number, key as Symbol) as Void {
        var cx = ix + (sz / 2);
        if (key == :sun) {
            var sr = (sz * 0.24f).toNumber();
            if (sr < 3) { sr = 3; }
            var r1 = sr + 2;
            var r2 = (sz * 0.46f).toNumber();
            var d1 = (r1 * 0.707f).toNumber();
            var d2 = (r2 * 0.707f).toNumber();
            dc.setColor(_uniMuted, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawLine(cx, cy - r1, cx, cy - r2);
            dc.drawLine(cx, cy + r1, cx, cy + r2);
            dc.drawLine(cx - r1, cy, cx - r2, cy);
            dc.drawLine(cx + r1, cy, cx + r2, cy);
            dc.drawLine(cx - d1, cy - d1, cx - d2, cy - d2);
            dc.drawLine(cx + d1, cy - d1, cx + d2, cy - d2);
            dc.drawLine(cx - d1, cy + d1, cx - d2, cy + d2);
            dc.drawLine(cx + d1, cy + d1, cx + d2, cy + d2);
            dc.setColor(_uniPrimary, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, sr);
            return;
        }
        var cOffY = (key == :rain || key == :snow) ? -(sz * 0.10f).toNumber() : (sz * 0.04f).toNumber();
        var cY = cy + cOffY;
        var cr = (sz * 0.22f).toNumber();
        if (cr < 3) { cr = 3; }
        if (key == :partly) {
            dc.setColor(_uniMuted, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx + (sz * 0.16f).toNumber(), cY - (sz * 0.18f).toNumber(), cr);
        }
        dc.setColor(_uniPrimary, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - (sz * 0.20f).toNumber(), cY + (cr / 4), (cr * 3) / 4);
        dc.fillCircle(cx, cY - (cr / 3), cr);
        dc.fillCircle(cx + (sz * 0.20f).toNumber(), cY + (cr / 4), (cr * 3) / 4);
        dc.fillRectangle(cx - (sz * 0.20f).toNumber(), cY + (cr / 4), (sz * 0.40f).toNumber(), (cr * 3) / 4);

        if (key == :rain || key == :snow) {
            var py = cY + cr + 2;
            var step = (sz * 0.22f).toNumber();
            dc.setColor(_uniMuted, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            for (var i = -1; i <= 1; i++) {
                var dx = cx + (i * step);
                if (key == :rain) {
                    dc.drawLine(dx, py, dx - 2, py + 4);
                } else {
                    dc.fillCircle(dx, py + 2, 1);
                }
            }
        }
    }

    private function getWeatherIconBitmap(key as Symbol) as Graphics.BitmapType? {
        if (key == :sun)   { return _wxSun; }
        if (key == :cloud) { return _wxCloud; }
        if (key == :rain)  { return _wxRain; }
        if (key == :snow)  { return _wxSnow; }
        return _wxPartly;
    }

    // ========================================================================
    // 3. 9시·3시 공용 서브다이얼 슬롯 디스패처 (v1.2.0)
    // ========================================================================
    private function drawSideSubdialSlot(
        dc as Dc,
        sx as Number,
        sy as Number,
        slotMode as Number,
        isSub3 as Boolean,
        effDialId as Number,
        effLight as Boolean
    ) as Void {
        if (slotMode == 0) {
            return;
        }
        if (!isSub3) {
            if (slotMode == 1) { drawSubdialBodyBattAt(dc, sx, sy); }
            else if (slotMode == 2) { drawSubdialWatchBattAt(dc, sx, sy); }
            else if (slotMode == 3) { drawSubdialStressAt(dc, sx, sy, false, effLight); }
            else if (slotMode == 4) { drawSubdialStepsGaugeAt(dc, sx, sy); }
            else if (slotMode == 5) { drawSubdialWeeklyGaugeAt(dc, sx, sy); }
        } else {
            if (slotMode == 1) { drawSubdialHeartRateAt(dc, sx, sy, effLight); }
            else if (slotMode == 2) { drawSubdialStressAt(dc, sx, sy, true, effLight); }
            else if (slotMode == 3) { drawSubdialBodyBattAt(dc, sx, sy); }
            else if (slotMode == 4) { drawSubdialWatchBattAt(dc, sx, sy); }
        }
    }

    private function drawGauge270Arc(dc as Dc, sx as Number, sy as Number, ratio as Float, color as Number) as Void {
        var r = ratio;
        if (r <= 0.0f) { return; }
        if (r > 1.0f) { r = 1.0f; }
        var trackR = (_subR * 0.815f).toNumber();
        var arcW = (_subR * 0.060f).toNumber();
        if (arcW < 2) { arcW = 2; }
        var sweep = (270.0f * r).toNumber();
        if (sweep < 2)   { sweep = 2; }
        if (sweep > 270) { sweep = 270; }
        var endDeg = (225 - sweep + 360) % 360;
        dc.setPenWidth(arcW);
        dc.setColor((_uniPrimary >= 0) ? _uniPrimary : color, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(sx, sy, trackR, Graphics.ARC_CLOCKWISE, 225, endDeg);
        dc.setPenWidth(1);
    }

    // 바디 배터리 + 회복시간 (9시/3시 공용)
    private function drawSubdialBodyBattAt(dc as Dc, sx as Number, sy as Number) as Void {
        var bb = _data.getBodyBattery();
        var bbVal = (bb != null) ? bb : 0;
        if (bbVal < 0) { bbVal = 0; }
        if (bbVal > 100) { bbVal = 100; }

        if (bbVal > 0) {
            var bbColor = (bbVal <= 25) ? 0xD94038 : ((bbVal < 50) ? 0xD98828 : 0x38B2D8);
            drawGauge270Arc(dc, sx, sy, bbVal.toFloat() / 100.0f, bbColor);
        }

        var bbKey = (bb != null) ? bb : -1;
        if (_cachedBbVal != bbKey) {
            _cachedBbVal = bbKey;
            _cachedBbStr = (bb != null) ? bb.format("%d") : "--";
            _cachedBbW = dc.getTextWidthInPixels(_cachedBbStr, _fontMedium);
        }
        var numY = sy - (_subR * 0.14f).toNumber();
        var bolt = (_uniPrimary >= 0) ? null : _icBolt;

        dc.setColor(_colSubMain, Graphics.COLOR_TRANSPARENT);
        if (bolt != null) {
            var bw = bolt.getWidth();
            var bh = bolt.getHeight();
            var startX = sx - ((bw + 4 + _cachedBbW) / 2);
            dc.drawBitmap(startX, numY - (bh / 2), bolt);
            dc.drawText(startX + bw + 4, numY, _fontMedium, _cachedBbStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.drawText(sx, numY, _fontMedium, _cachedBbStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        var recDisp = _data.getRecoveryDisplay();
        var recUseIcon = recDisp[:useIcon] as Boolean;
        var recText = recDisp[:text] as String;
        var recY = sy + (_subR * 0.30f).toNumber();
        var recIcon = (_uniPrimary >= 0) ? null : _icRecov;
        dc.setColor(_colSubMuted, Graphics.COLOR_TRANSPARENT);
        if (recUseIcon && recIcon != null) {
            if (!recText.equals(_cachedRecText)) {
                _cachedRecText = recText;
                _cachedRecW = dc.getTextWidthInPixels(recText, _fontMicro);
            }
            var rw = recIcon.getWidth();
            var rh = recIcon.getHeight();
            var rx = sx - ((rw + 4 + _cachedRecW) / 2);
            dc.drawBitmap(rx, recY - (rh / 2), recIcon);
            dc.drawText(rx + rw + 4, recY, _fontMicro, recText, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.drawText(sx, recY, _fontMicro, recText, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    // 걸음 수 문자열 및 6시/9시 별도 폰트 캐시 갱신 (동시 배치 시 폰트 충돌 방지 + 8Hz 무할당)
    private function ensureStepsCache(dc as Dc, steps as Number, goal as Number) as Void {
        if (_cachedStepsVal != steps) {
            _cachedStepsVal = steps;
            _cachedStepStr = formatWithCommas(steps);
            var maxW6 = (_subR * 1.50f).toNumber();
            var sf6 = _fontMedium;
            if (dc.getTextWidthInPixels(_cachedStepStr, sf6) > maxW6) {
                sf6 = _fontSmall;
                if (dc.getTextWidthInPixels(_cachedStepStr, sf6) > maxW6) {
                    sf6 = _fontMicro;
                    if (dc.getTextWidthInPixels(_cachedStepStr, sf6) > maxW6) {
                        sf6 = Graphics.FONT_XTINY;
                    }
                }
            }
            _cachedStepFont = sf6;

            var maxW9 = (_subR * 1.45f).toNumber();
            var sf9 = _fontSmall;
            if (dc.getTextWidthInPixels(_cachedStepStr, sf9) > maxW9) {
                sf9 = _fontMicro;
            }
            _cachedStepFontSide = sf9;
        }
        if (_cachedGoalVal != goal) {
            _cachedGoalVal = goal;
            _cachedGoalStr = formatGoalCompact(goal);
            _cachedGoalSlashStr = "/" + _cachedGoalStr;
        }
    }

    // 배터리 잔여일수 문자열 캐시 갱신 (8Hz 매 프레임 format/결합 할당 제거)
    private function ensureBatteryDaysCache(dKey as Number) as Void {
        if (_cachedBatDaysVal != dKey) {
            _cachedBatDaysVal = dKey;
            if (dKey >= 0) {
                _cachedBatDaysStr = dKey.format("%d") + "d";
                _cachedBatTopStr  = "BATT " + _cachedBatDaysStr;
            } else {
                _cachedBatDaysStr = "BATT";
                _cachedBatTopStr  = "BATT";
            }
        }
    }

    // 시계 배터리 + 예상 잔여일수 (9시/3시 공용)
    private function drawSubdialWatchBattAt(dc as Dc, sx as Number, sy as Number) as Void {
        var bat = _data.getBatteryInfo();
        var pct = bat[:pct] as Number;
        var daysObj = bat[:days];
        var batCol = (_uniPrimary >= 0) ? _uniPrimary : ((pct <= 15) ? 0xE53935 : ((pct <= 35) ? 0xD98828 : 0x2ED573));
        drawGauge270Arc(dc, sx, sy, pct.toFloat() / 100.0f, batCol);

        // 미니 배터리 아이콘
        var bw = (_subR * 0.34f).toNumber();
        var bh = (_subR * 0.18f).toNumber();
        if (bw < 14) { bw = 14; }
        if (bh < 8)  { bh = 8; }
        var ix = sx - (bw / 2);
        var iy = sy - (_subR * 0.44f).toNumber() - (bh / 2);
        dc.setColor(batCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawRectangle(ix, iy, bw, bh);
        dc.fillRectangle(ix + bw, iy + (bh / 4), 2, bh / 2);
        var fw = ((bw - 4) * pct) / 100;
        if (fw < 1 && pct > 0) { fw = 1; }
        dc.fillRectangle(ix + 2, iy + 2, fw, bh - 4);

        if (_cachedBatPct != pct) {
            _cachedBatPct = pct;
            _cachedBatStr = pct.format("%d") + "%";
        }
        dc.setColor((_uniPrimary < 0 && pct <= 10) ? 0xF0544F : _colSubMain, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx, sy - (_subR * 0.04f).toNumber(), _fontSmall, _cachedBatStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        ensureBatteryDaysCache((daysObj instanceof Number) ? daysObj : -1);
        dc.setColor(_colSubMuted, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx, sy + (_subR * 0.34f).toNumber(), _fontMicro, _cachedBatDaysStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // 일일 걸음 수 270° 게이지 (9시용)
    private function drawSubdialStepsGaugeAt(dc as Dc, sx as Number, sy as Number) as Void {
        var st = _data.getStepsInfo();
        var steps = st[:steps] as Number;
        var goal = (_stepGoal > 0) ? _stepGoal : (st[:goal] as Number);
        if (goal <= 0) { goal = 10000; }
        var ratio = steps.toFloat() / goal.toFloat();
        drawGauge270Arc(dc, sx, sy, ratio, (ratio >= 1.0f) ? 0x2ED573 : 0xB8561E);

        ensureStepsCache(dc, steps, goal);
        var stepsIcon = (_uniPrimary >= 0) ? null : _icSteps;
        if (stepsIcon != null) {
            dc.drawBitmap(sx - (stepsIcon.getWidth() / 2), sy - (_subR * 0.44f).toNumber() - (stepsIcon.getHeight() / 2), stepsIcon);
        }
        dc.setColor(_colSubMain, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx, sy - (_subR * 0.04f).toNumber(), _cachedStepFontSide, _cachedStepStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(_colSubMuted, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx, sy + (_subR * 0.34f).toNumber(), _fontMicro, _cachedGoalSlashStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // 주간 러닝 거리 270° 게이지 (9시용, 8Hz 무할당 문자열 캐시)
    private function drawSubdialWeeklyGaugeAt(dc as Dc, sx as Number, sy as Number) as Void {
        var kmNow = _data.weeklyRunKm;
        var ratio = kmNow / _weeklyGoalKm;
        drawGauge270Arc(dc, sx, sy, ratio, (ratio >= 1.0f) ? 0x2ED573 : _accentColor);

        var runIcon = (_uniPrimary >= 0) ? null : _icRun;
        if (runIcon != null) {
            dc.drawBitmap(sx - (runIcon.getWidth() / 2), sy - (_subR * 0.44f).toNumber() - (runIcon.getHeight() / 2), runIcon);
        }
        var wkKey = (kmNow * 10.0f).toNumber() * 2000 + _weeklyGoalKm.toNumber();
        if (_cachedSubWeeklyKey != wkKey) {
            _cachedSubWeeklyKey = wkKey;
            _cachedSubWeeklyKmStr = (kmNow < 0.05f) ? "0km" : (kmNow.format("%.1f") + "km");
            _cachedSubWeeklyGoalStr = "/" + _weeklyGoalKm.format("%.0f") + "k";
        }
        dc.setColor(_colSubMain, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx, sy - (_subR * 0.04f).toNumber(), _fontSmall, _cachedSubWeeklyKmStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(_colSubMuted, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx, sy + (_subR * 0.34f).toNumber(), _fontMicro, _cachedSubWeeklyGoalStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ========================================================================
    // 4. 심박 + VO2 MAX / 스트레스 + 24pt 추이 그래프 공용 서브다이얼 렌더러
    // ========================================================================
    private function getVo2ZoneColor(vo2 as Number) as Number {
        if (vo2 >= 56) { return 0x9A64D8; }
        if (vo2 >= 49) { return 0x2E98D8; }
        if (vo2 >= 42) { return 0x38B86A; }
        if (vo2 >= 35) { return 0xD97828; }
        return 0xD94038;
    }

    private function getStressZoneColor(s as Number) as Number {
        if (s <= 25) { return 0x2E98D8; } // Rest Blue
        if (s <= 50) { return 0xF59E0B; } // Low Amber
        if (s <= 75) { return 0xD97828; } // Medium Orange
        return 0xD94038;                  // High Red
    }

    private function drawTop120LabelArc(dc as Dc, sx as Number, sy as Number, ratio as Float, color as Number, label as String) as Void {
        var r = ratio;
        if (r < 0.05f) { r = 0.05f; }
        if (r > 1.0f)  { r = 1.0f; }
        var sweep = (120.0f * r).toNumber();
        if (sweep < 4)   { sweep = 4; }
        if (sweep > 120) { sweep = 120; }

        var arcR = (_subR * 0.819f).toNumber();
        var arcW = (_subR * 0.052f).toNumber();
        if (arcW < 2) { arcW = 2; }
        var effCol = (_uniPrimary >= 0) ? _uniPrimary : color;
        dc.setPenWidth(arcW);
        dc.setColor(effCol, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(sx, sy, arcR, Graphics.ARC_CLOCKWISE, 150, 150 - sweep);
        dc.setPenWidth(1);

        var vfV = _vecFontVo2;
        if (vfV != null && _hasDrawRadialText) {
            dc.drawRadialText(
                sx, sy, vfV, label,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER,
                90, (_subR * 0.655f).toNumber(),
                Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE
            );
        } else {
            dc.drawText(sx, sy - (_subR * 0.52f).toNumber(), _fontMicro, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    private function drawSparklineChart(
        dc as Dc,
        poly as Array<Graphics.Point2D>,
        accentStart as Number,
        accentCol as Number,
        effLight as Boolean
    ) as Void {
        if (_hasCreateColor && _hasSetFill) {
            if (effLight) {
                var fL = _cachedHrAreaFillLight;
                if (fL == null) {
                    fL = Graphics.createColor(42, 40, 52, 70);
                    _cachedHrAreaFillLight = fL;
                }
                dc.setFill(fL);
            } else {
                var fD = _cachedHrAreaFillDark;
                if (fD == null) {
                    fD = Graphics.createColor(52, 136, 146, 160);
                    _cachedHrAreaFillDark = fD;
                }
                dc.setFill(fD);
            }
        } else {
            dc.setColor(effLight ? 0xC4CDD8 : 0x1E2228, Graphics.COLOR_TRANSPARENT);
        }
        dc.fillPolygon(poly);

        var polyCount = poly.size() - 2;
        var baseLineCol = (_uniPrimary >= 0) ? _uniMuted : (effLight ? 0x4B5563 : 0x7E8792);
        var effAccent = (_uniPrimary >= 0) ? _uniPrimary : accentCol;
        dc.setPenWidth(2);
        dc.setColor(baseLineCol, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < polyCount - 1; i++) {
            if (i == accentStart) {
                dc.setColor(effAccent, Graphics.COLOR_TRANSPARENT);
            }
            var p1 = poly[i + 1];
            var p2 = poly[i + 2];
            dc.drawLine(p1[0], p1[1], p2[0], p2[1]);
        }
        dc.setPenWidth(1);
    }

    private function drawSubdialHeartRateAt(dc as Dc, sx as Number, sy as Number, effLight as Boolean) as Void {
        var vo2 = _data.getVo2Max();
        if (vo2 != null) {
            if (_cachedVo2Val != vo2) {
                _cachedVo2Val = vo2;
                _cachedVo2Str = (_vecFontVo2 != null && _hasDrawRadialText) ? ("VO2 MAX " + vo2.format("%d")) : ("VO2 " + vo2.format("%d"));
            }
            drawTop120LabelArc(dc, sx, sy, (vo2.toFloat() - 20.0f) / 50.0f, getVo2ZoneColor(vo2), _cachedVo2Str);
        }

        var hr = _data.getCurrentHeartRate();
        var hrKey = (hr != null) ? hr : -1;
        if (_cachedHrVal != hrKey) {
            _cachedHrVal = hrKey;
            _cachedHrStr = (hr != null) ? hr.format("%d") : "--";
            _cachedHrW = dc.getTextWidthInPixels(_cachedHrStr, _fontMedium);
        }
        var heart = (_uniPrimary >= 0) ? null : _icHeart;
        var hw = (heart != null) ? heart.getWidth() : 0;
        var hh = (heart != null) ? heart.getHeight() : 0;
        var hGap = (heart != null) ? 4 : 0;
        var startX = sx - ((hw + hGap + _cachedHrW) / 2);
        var hrY = sy - (_subR * 0.14f).toNumber();

        if (heart != null) {
            dc.drawBitmap(startX, hrY - (hh / 2) + 1, heart);
        }
        dc.setColor(_colSubMain, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX + hw + hGap, hrY, _fontMedium, _cachedHrStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        var pts = _data.getHeartRateHistoryPoints(24);
        var n = pts.size();
        if (n >= 2) {
            var poly = _cachedHrPoly;
            if (poly == null || _cachedHrPolyVersion != _data.hrHistoryVersion || _cachedHrPolyX != sx) {
                var minHr = 220;
                var maxHr = 40;
                for (var i = 0; i < n; i++) {
                    if (pts[i] < minHr) { minHr = pts[i]; }
                    if (pts[i] > maxHr) { maxHr = pts[i]; }
                }
                if (maxHr <= minHr) { maxHr = minHr + 10; }
                var span = maxHr - minHr;

                var gx = sx - (_subR * 0.65f).toNumber();
                var gw = (_subR * 1.30f).toNumber();
                var gy = sy + (_subR * 0.56f).toNumber();
                var gh = (_subR * 0.44f).toNumber();

                var built = new Array<Graphics.Point2D>[n + 2];
                built[0] = [ gx, gy ];
                for (var i = 0; i < n; i++) {
                    var px = gx + (i * gw) / (n - 1);
                    var py = gy - ((pts[i] - minHr) * gh) / span;
                    built[i + 1] = [ px, py ];
                }
                built[n + 1] = [ gx + gw, gy ];

                _cachedHrPoly = built;
                _cachedHrPolyVersion = _data.hrHistoryVersion;
                _cachedHrPolyX = sx;
                _cachedHrAccentStart = (n * 3) / 4;
                poly = built;
            }
            drawSparklineChart(dc, poly, _cachedHrAccentStart, 0xB8561E, effLight);
        }
    }

    // 스트레스 + 24pt 추이 그래프 (9시/3시 별도 폴리곤 캐시로 동시 배치 시 힙 스래싱 원천 차단)
    private function drawSubdialStressAt(dc as Dc, sx as Number, sy as Number, isSub3 as Boolean, effLight as Boolean) as Void {
        var sv = _data.getCurrentStress();
        var sKey = (sv != null) ? sv : -1;
        if (_cachedStressVal != sKey) {
            _cachedStressVal = sKey;
            _cachedStressStr = (sv != null) ? sv.format("%d") : "--";
        }
        var sVal = (sv != null) ? sv : 0;
        var sCol = (sv != null) ? getStressZoneColor(sVal) : 0x7E8792;
        var zoneLabel = "STRESS";
        if (sv != null) {
            if (sVal <= 25) { zoneLabel = "STRESS REST"; }
            else if (sVal <= 50) { zoneLabel = "STRESS LOW"; }
            else if (sVal <= 75) { zoneLabel = "STRESS MED"; }
            else { zoneLabel = "STRESS HIGH"; }
        }
        drawTop120LabelArc(dc, sx, sy, sVal.toFloat() / 100.0f, sCol, zoneLabel);

        var numY = sy - (_subR * 0.14f).toNumber();
        dc.setColor(_colSubMain, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx, numY, _fontMedium, _cachedStressStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var pts = _data.getStressHistoryPoints(24);
        var n = pts.size();
        if (n >= 2) {
            var poly = isSub3 ? _cachedStressPolyR : _cachedStressPolyL;
            var polyVer = isSub3 ? _cachedStressVerR : _cachedStressVerL;
            if (poly == null || polyVer != _data.stressHistoryVersion) {
                var gx = sx - (_subR * 0.65f).toNumber();
                var gw = (_subR * 1.30f).toNumber();
                var gy = sy + (_subR * 0.56f).toNumber();
                var gh = (_subR * 0.44f).toNumber();

                var built = new Array<Graphics.Point2D>[n + 2];
                built[0] = [ gx, gy ];
                for (var i = 0; i < n; i++) {
                    var px = gx + (i * gw) / (n - 1);
                    var py = gy - (pts[i] * gh) / 100;
                    built[i + 1] = [ px, py ];
                }
                built[n + 1] = [ gx + gw, gy ];

                if (isSub3) {
                    _cachedStressPolyR = built;
                    _cachedStressVerR = _data.stressHistoryVersion;
                } else {
                    _cachedStressPolyL = built;
                    _cachedStressVerL = _data.stressHistoryVersion;
                }
                _cachedStressAccentStart = (n * 3) / 4;
                poly = built;
            }
            drawSparklineChart(dc, poly, _cachedStressAccentStart, sCol, effLight);
        }
    }

    // ========================================================================
    // 5. 6시 서브다이얼 슬롯 (v1.2.0: 0=숨김, 1=걸음+일출일몰, 2=배터리+일출일몰, 3=바디배터리+일출일몰, 4=일출/일몰만)
    // ========================================================================
    private function drawBottomSubdialSlot(dc as Dc, effDialId as Number, effLight as Boolean) as Void {
        if (_sub6Data == 0) {
            return;
        }
        var weather = _data.getWeatherSummary();

        if (_sub6Data == 4) {
            // 일출 / 일몰 전용 2줄 스택 (지평선+태양+화살표 벡터 아이콘 + 시각 폭 캐싱 -> 8Hz 무할당)
            var riseStr = weather[:riseTime] as String;
            var setStr  = weather[:setTime] as String;
            if (!riseStr.equals(_cachedRiseStr)) {
                _cachedRiseStr = riseStr;
                _cachedRiseW = dc.getTextWidthInPixels(riseStr, _fontMicro);
            }
            if (!setStr.equals(_cachedSetStr)) {
                _cachedSetStr = setStr;
                _cachedSetW = dc.getTextWidthInPixels(setStr, _fontMicro);
            }
            drawSunIconTextRow(dc, _sub6Y - (_subR * 0.27f).toNumber(), riseStr, _cachedRiseW, true, effDialId, effLight);
            drawSunIconTextRow(dc, _sub6Y + (_subR * 0.27f).toNumber(), setStr, _cachedSetW, false, effDialId, effLight);
            return;
        }

        var ratio = 0.0f;
        var arcCol = 0xB8561E;

        if (_sub6Data == 1) {
            var st = _data.getStepsInfo();
            var steps = st[:steps] as Number;
            var goal = (_stepGoal > 0) ? _stepGoal : (st[:goal] as Number);
            if (goal <= 0) { goal = 10000; }
            ratio = steps.toFloat() / goal.toFloat();
            arcCol = (ratio >= 1.0f) ? 0x2ED573 : 0xB8561E;

            ensureStepsCache(dc, steps, goal);
            var scaleY = _sub6Y + (_subR * 0.16f).toNumber();
            dc.setColor(_colSubMuted6, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_sub6X + (_subR * 0.50f).toNumber(), scaleY, _fontMicro, _cachedGoalStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            var stepsIcon = (_uniPrimary >= 0) ? null : _icSteps;
            dc.setColor(_colSubMain, Graphics.COLOR_TRANSPARENT);
            if (stepsIcon != null) {
                dc.drawBitmap(_sub6X - (stepsIcon.getWidth() / 2), _sub6Y - (_subR * 0.58f).toNumber() - (stepsIcon.getHeight() / 2), stepsIcon);
            }
            dc.drawText(_sub6X, _sub6Y - (_subR * 0.20f).toNumber(), _cachedStepFont, _cachedStepStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        } else if (_sub6Data == 2) {
            var bat = _data.getBatteryInfo();
            var pct = bat[:pct] as Number;
            var daysObj = bat[:days];
            ratio = pct.toFloat() / 100.0f;
            arcCol = (_uniPrimary >= 0) ? _uniPrimary : ((pct <= 15) ? 0xE53935 : ((pct <= 35) ? 0xD98828 : 0x2ED573));
            if (_cachedBatPct != pct) {
                _cachedBatPct = pct;
                _cachedBatStr = pct.format("%d") + "%";
            }
            ensureBatteryDaysCache((daysObj instanceof Number) ? daysObj : -1);
            dc.setColor(arcCol, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_sub6X, _sub6Y - (_subR * 0.50f).toNumber(), _fontMicro, _cachedBatTopStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor((_uniPrimary < 0 && pct <= 10) ? 0xF0544F : _colSubMain, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_sub6X, _sub6Y - (_subR * 0.12f).toNumber(), _fontMedium, _cachedBatStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        } else {
            var bb = _data.getBodyBattery();
            var bbVal = (bb != null) ? bb : 0;
            if (bbVal < 0) { bbVal = 0; }
            if (bbVal > 100) { bbVal = 100; }
            ratio = bbVal.toFloat() / 100.0f;
            arcCol = (bbVal <= 25) ? 0xD94038 : ((bbVal < 50) ? 0xD98828 : 0x38B2D8);
            var bbKey = (bb != null) ? bb : -1;
            if (_cachedBbVal != bbKey) {
                _cachedBbVal = bbKey;
                _cachedBbStr = (bb != null) ? bb.format("%d") : "--";
                _cachedBbW = dc.getTextWidthInPixels(_cachedBbStr, _fontMedium);
            }
            var bolt = (_uniPrimary >= 0) ? null : _icBolt;
            if (bolt != null) {
                dc.drawBitmap(_sub6X - (bolt.getWidth() / 2), _sub6Y - (_subR * 0.54f).toNumber() - (bolt.getHeight() / 2), bolt);
            }
            dc.setColor(_colSubMain, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_sub6X, _sub6Y - (_subR * 0.14f).toNumber(), _fontMedium, _cachedBbStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        // 220° 하단 서브다이얼 아크
        if (ratio < 0.0f) { ratio = 0.0f; }
        if (ratio > 1.0f) { ratio = 1.0f; }
        var sweep = (220.0f * ratio).toNumber();
        if (sweep > 220) { sweep = 220; }
        if (sweep > 0) {
            var arcR = (_subR * 0.805f).toNumber();
            var arcW = (_subR * 0.048f).toNumber();
            if (arcW < 2) { arcW = 2; }
            var endDeg = (200 - sweep + 360) % 360;
            dc.setPenWidth(arcW);
            dc.setColor((_uniPrimary >= 0) ? _uniPrimary : arcCol, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(_sub6X, _sub6Y, arcR, Graphics.ARC_CLOCKWISE, 200, endDeg);
            dc.setPenWidth(1);
        }

        drawSunRow(dc, _sub6Y + (_subR * 0.59f).toNumber(), weather, effDialId, effLight);
    }

    // 6시 하단 일출/일몰 (전 테마 단일 코드: 상단 중앙 5방향 방사형 반원 태양 + 하단 ↑/↓ 화살표 및 시각)
    private function drawSunRow(dc as Dc, sunY as Number, weather as Dictionary, effDialId as Number, effLight as Boolean) as Void {
        var sunTime = weather[:sunTime] as String;
        var sunAmPm = weather[:sunAmPm] as String;
        var isSunrise = weather[:isSunrise] as Boolean;

        // 1. 시각 바로 위 중앙에 일출(골드)/일몰(선셋 코랄) 동적 컬러 5방향 방사형 반원 태양 아이콘
        drawHorizonSunIcon(dc, _sub6X, _sub6Y + (_subR * 0.324f).toNumber(), isSunrise, effLight);

        if (!sunTime.equals(_cachedSunTime) || !sunAmPm.equals(_cachedSunAmPm)) {
            _cachedSunTime = sunTime;
            _cachedSunAmPm = sunAmPm;
            _cachedSunFullStr = (sunAmPm.length() > 0) ? (sunTime + " " + sunAmPm) : sunTime;
            _cachedSunW = dc.getTextWidthInPixels(_cachedSunFullStr, _fontMicro);
        }
        var fullSunStr = _cachedSunFullStr;
        var textW = _cachedSunW;

        var arrowH = (_subR * 0.22f).toNumber();
        if (arrowH < 8) { arrowH = 8; }
        var arrowHead = (arrowH * 0.44f).toNumber();
        if (arrowHead < 4) { arrowHead = 4; }
        var arrowGap = (_subR * 0.06f).toNumber();
        if (arrowGap < 3) { arrowGap = 3; }

        var totalW = (arrowHead * 2) + arrowGap + textW;
        var arrowX = _sub6X - (totalW / 2) + arrowHead;
        var arrowTop = sunY - (arrowH / 2);
        var arrowBot = sunY + (arrowH / 2);

        dc.setColor((_uniPrimary >= 0) ? _uniPrimary : (isSunrise ? (effLight ? 0xB45309 : 0xE8B84A) : (effLight ? 0xC2410C : 0xD88254)), Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(arrowX, arrowTop, arrowX, arrowBot);
        if (isSunrise) {
            dc.drawLine(arrowX, arrowTop, arrowX - arrowHead, arrowTop + arrowHead);
            dc.drawLine(arrowX, arrowTop, arrowX + arrowHead, arrowTop + arrowHead);
        } else {
            dc.drawLine(arrowX, arrowBot, arrowX - arrowHead, arrowBot - arrowHead);
            dc.drawLine(arrowX, arrowBot, arrowX + arrowHead, arrowBot - arrowHead);
        }
        dc.setPenWidth(1);

        var textX = arrowX + arrowHead + arrowGap;
        var sunTextCol = (_uniPrimary >= 0)
            ? _uniMuted
            : ((_subTextColorId != 0)
                ? ThemeConfig.resolveTextColor(_subTextColorId, effDialId, 0x98A2AE, 0x374151)
                : (isSunrise ? (effLight ? 0x9A6B16 : 0xD8B86A) : (effLight ? 0x9A3412 : 0xC89472)));
        dc.setColor(sunTextCol, Graphics.COLOR_TRANSPARENT);
        dc.drawText(textX, sunY, _fontMicro, fullSunStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // 6시 중앙 5방향 방사형 햇살 + 발광 투톤 반원 태양 + 지평선 아이콘 (전 테마 공용, 8Hz 무할당)
    private function drawHorizonSunIcon(
        dc as Dc,
        cx as Number,
        cy as Number,
        isSunrise as Boolean,
        effLight as Boolean
    ) as Void {
        var sz = _subR.toFloat() * 0.155f;
        if (sz < 5.5f) { sz = 5.5f; }
        var horizY = cy + (sz * 0.24f).toNumber();
        var halfBar = (sz * 1.12f).toNumber();
        var sunR = (sz * 0.52f).toNumber();
        if (sunR < 3) { sunR = 3; }

        var domeOuter = (_uniPrimary >= 0) ? _uniPrimary : (isSunrise
            ? (effLight ? 0xB45309 : 0xE8B438)
            : (effLight ? 0xC2410C : 0xE2703A));
        var domeCore  = (_uniPrimary >= 0) ? _uniPrimary : (isSunrise
            ? (effLight ? 0xF59E0B : 0xFFF099)
            : (effLight ? 0xFB923C : 0xFFB46E));
        var rayCol    = (_uniPrimary >= 0) ? _uniMuted : (isSunrise
            ? (effLight ? 0xB45309 : 0xD4A636)
            : (effLight ? 0x9A3412 : 0xCF6A38));
        var barCol    = (_uniPrimary >= 0) ? _uniMuted : (isSunrise
            ? (effLight ? 0x92400E : 0xB0862E)
            : (effLight ? 0x7C2D12 : 0xA85832));

        // 1. 5방향 방사형 햇살 (-150°, -120°, -90°, -60°, -30°)
        var r1 = sz * 0.74f;
        var r2 = sz * 1.08f;
        dc.setColor(rayCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth((sz >= 9.0f) ? 2 : 1);
        dc.drawLine(cx, horizY - r1.toNumber(), cx, horizY - r2.toNumber());
        var x60a = (r1 * 0.5f).toNumber();   var y60a = (r1 * 0.866f).toNumber();
        var x60b = (r2 * 0.5f).toNumber();   var y60b = (r2 * 0.866f).toNumber();
        dc.drawLine(cx - x60a, horizY - y60a, cx - x60b, horizY - y60b);
        dc.drawLine(cx + x60a, horizY - y60a, cx + x60b, horizY - y60b);
        var x30a = (r1 * 0.866f).toNumber(); var y30a = (r1 * 0.5f).toNumber();
        var x30b = (r2 * 0.866f).toNumber(); var y30b = (r2 * 0.5f).toNumber();
        dc.drawLine(cx - x30a, horizY - y30a, cx - x30b, horizY - y30b);
        dc.drawLine(cx + x30a, horizY - y30a, cx + x30b, horizY - y30b);

        // 2. 발광 솔리드 반원 태양 돔
        dc.setColor(domeOuter, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawArc(cx, horizY, sunR, Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
        dc.drawLine(cx - sunR + 1, horizY - 1, cx + sunR - 1, horizY - 1);
        if (sunR >= 4) {
            dc.setColor(domeCore, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, horizY, sunR - 2, Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
            dc.drawLine(cx - sunR + 2, horizY - 2, cx + sunR - 2, horizY - 2);
        }

        // 3. 지평선 가로 바
        dc.setColor(barCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth((sz >= 9.0f) ? 2 : 1);
        dc.drawLine(cx - halfBar, horizY, cx + halfBar, horizY);
        dc.setPenWidth(1);
    }

    // 사실적 벡터 일출/일몰 아이콘(지평선+반사광 + 발광 반원 태양 + 4방향 방사형 햇살 + 상승/하강 화살표) + 시각 중앙 정렬 (8Hz 무할당)
    private function drawSunIconTextRow(
        dc as Dc,
        centerY as Number,
        timeStr as String,
        textW as Number,
        isSunrise as Boolean,
        effDialId as Number,
        effLight as Boolean
    ) as Void {
        var iconW = (_subR * 0.34f).toNumber();
        if (iconW < 15) { iconW = 15; }
        var iconH = (_subR * 0.26f).toNumber();
        if (iconH < 13) { iconH = 13; }
        var gap = (_subR * 0.055f).toNumber();
        if (gap < 3) { gap = 3; }

        var totalW = iconW + gap + textW;
        var iconX = _sub6X - (totalW / 2);

        drawSunEventIcon(dc, iconX, centerY, iconW, iconH, isSunrise, effLight);

        var textX = iconX + iconW + gap;
        var sunTextCol = (_uniPrimary >= 0)
            ? _uniMuted
            : ((_subTextColorId != 0)
                ? ThemeConfig.resolveTextColor(_subTextColorId, effDialId, 0x98A2AE, 0x374151)
                : (isSunrise ? (effLight ? 0x9A6B16 : 0xD8B86A) : (effLight ? 0x9A3412 : 0xC89472)));
        dc.setColor(sunTextCol, Graphics.COLOR_TRANSPARENT);
        dc.drawText(textX, centerY, _fontMicro, timeStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawSunEventIcon(
        dc as Dc,
        ix as Number,
        iy as Number,
        iconW as Number,
        iconH as Number,
        isSunrise as Boolean,
        effLight as Boolean
    ) as Void {
        var cx = ix + (iconW / 2);
        var horizY = iy + (iconH * 0.34f).toNumber();
        var sunR = (iconW * 0.22f).toNumber();
        if (sunR < 3) { sunR = 3; }

        var sunCol = (_uniPrimary >= 0) ? _uniPrimary : (isSunrise
            ? (effLight ? 0xD97706 : 0xF5B731)  // 일출 외곽 골드
            : (effLight ? 0xC2410C : 0xE86F3A)); // 일몰 외곽 선셋 오렌지
        var coreCol = (_uniPrimary >= 0) ? _uniPrimary : (isSunrise
            ? (effLight ? 0xFDE047 : 0xFFF0A6)  // 일출 밝은 코어
            : (effLight ? 0xFB923C : 0xFFB36B)); // 일몰 따뜻한 코어
        var rayCol = (_uniPrimary >= 0) ? _uniMuted : (isSunrise
            ? (effLight ? 0xB45309 : 0xE8B43C)
            : (effLight ? 0x9A3412 : 0xD86C3A));
        var horizCol = (_uniPrimary >= 0) ? _uniMuted : (effLight ? 0x4B5563 : 0x8E97A4);

        // 1. 태양 주변 4방향 방사형 햇살 (삼각함수 없이 고정 비율 적용: 165° / 132° / 48° / 15°)
        var rIn  = sunR.toFloat() + 2.0f;
        var rOut = sunR.toFloat() + ((iconW >= 20) ? 5.2f : 4.0f);
        dc.setColor(rayCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        // 좌측 하단(165°) & 우측 하단(15°)
        var lx1 = (rIn * 0.966f).toNumber();
        var ly1 = (rIn * 0.259f).toNumber();
        var lx2 = (rOut * 0.966f).toNumber();
        var ly2 = (rOut * 0.259f).toNumber();
        dc.drawLine(cx - lx1, horizY - ly1, cx - lx2, horizY - ly2);
        dc.drawLine(cx + lx1, horizY - ly1, cx + lx2, horizY - ly2);
        // 좌측 상단(132°) & 우측 상단(48°)
        var ux1 = (rIn * 0.669f).toNumber();
        var uy1 = (rIn * 0.743f).toNumber();
        var ux2 = (rOut * 0.669f).toNumber();
        var uy2 = (rOut * 0.743f).toNumber();
        dc.drawLine(cx - ux1, horizY - uy1, cx - ux2, horizY - uy2);
        dc.drawLine(cx + ux1, horizY - uy1, cx + ux2, horizY - uy2);

        // 2. 발광하는 솔리드 반원 태양 돔 (외곽 링 + 밝은 중심 코어)
        dc.setColor(sunCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawArc(cx, horizY, sunR, Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
        dc.drawLine(cx - sunR + 1, horizY - 1, cx + sunR - 1, horizY - 1);
        if (sunR >= 4) {
            dc.setColor(coreCol, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, horizY, sunR - 2, Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
            dc.drawLine(cx - sunR + 2, horizY - 2, cx + sunR - 2, horizY - 2);
        }

        // 3. 지평선 가로 바 + 수면 반사광 하이라이트
        dc.setColor(horizCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth((iconW >= 18) ? 2 : 1);
        dc.drawLine(ix, horizY, ix + iconW, horizY);
        if (iconH >= 14) {
            dc.setColor(rayCol, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            var refW = sunR + 1;
            dc.drawLine(cx - refW, horizY + 2, cx + refW, horizY + 2);
        }

        // 4. 태양 위 중앙 상승(일출 ↑) / 하강(일몰 ↓) 화살표
        var arrTop = iy - (iconH / 2);
        var arrBot = horizY - sunR - 2;
        if (arrBot - arrTop < 4) {
            arrTop = arrBot - 4;
        }
        var head = (iconW >= 20) ? 3 : 2;
        dc.setColor(coreCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth((iconW >= 20) ? 2 : 1);
        dc.drawLine(cx, arrTop, cx, arrBot);
        if (isSunrise) {
            dc.drawLine(cx, arrTop, cx - head, arrTop + head);
            dc.drawLine(cx, arrTop, cx + head, arrTop + head);
        } else {
            dc.drawLine(cx, arrBot, cx - head, arrBot - head);
            dc.drawLine(cx, arrBot, cx + head, arrBot - head);
        }
        dc.setPenWidth(1);
    }

    // ========================================================================
    // 6. 4:30 영역 (v1.2.0: 0=숨김, 1=배터리+BT, 2=BT 끊김 아이콘만)
    // ========================================================================
    private function drawBatteryCorner(dc as Dc, effDialId as Number) as Void {
        if (_cornerRightMode == 0) {
            return;
        }
        var bat = _data.getBatteryInfo();
        var pct = bat[:pct] as Number;
        var connected = bat[:connected] as Boolean;

        var bx = _cx + (_r * 0.485f).toNumber();
        var by = _cy + (_r * 0.480f).toNumber();

        if (_cornerRightMode == 2) {
            var btOnly = _btOff;
            if (!connected && btOnly != null) {
                dc.drawBitmap(bx - (btOnly.getWidth() / 2), by - (btOnly.getHeight() / 2), btOnly);
            }
            return;
        }

        var bw = (_r * 0.108f).toNumber();
        var bh = (_r * 0.058f).toNumber();
        if (bw < 15) { bw = 15; }
        if (bh < 8)  { bh = 8; }

        if (_cachedBatPct != pct) {
            _cachedBatPct = pct;
            _cachedBatStr = pct.format("%d") + "%";
        }
        var pctStr = _cachedBatStr;
        var isCritical = (_uniPrimary < 0 && pct <= 10);
        var showBtOff = (!connected && _btOff != null);

        // Row 1: 배터리 아이콘 (10% 이하 시 외곽·단자·내부 전체 빨간색) + 연결 끊김 시 미니 BT 아이콘
        var row1Y = by - (_r * 0.036f).toNumber();
        var btIcon = _btOff;
        var btW = (showBtOff && btIcon != null) ? btIcon.getWidth() : 0;
        var btH = (showBtOff && btIcon != null) ? btIcon.getHeight() : 0;
        var topGap = showBtOff ? (_r * 0.028f).toNumber() : 0;
        var topW = bw + 2 + topGap + btW;
        var iconX = bx - (topW / 2);
        var iconY = row1Y - (bh / 2);

        var cornerMainCol  = _colCornerMain;
        var cornerFrameCol = _colCornerFrame;

        dc.setColor(isCritical ? 0xE53935 : cornerFrameCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawRectangle(iconX, iconY, bw, bh);
        dc.fillRectangle(iconX + bw, iconY + (bh / 4), 2, bh / 2);

        var fillMax = bw - 4;
        var fillW = (fillMax * pct) / 100;
        if (fillW < 1 && pct > 0) { fillW = 1; }
        dc.setColor(isCritical ? 0xE53935 : cornerMainCol, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(iconX + 2, iconY + 2, fillW, bh - 4);

        if (showBtOff && btIcon != null) {
            dc.drawBitmap(iconX + bw + 2 + topGap, row1Y - (btH / 2), btIcon);
        }

        // Row 2: 배터리 퍼센트 (선명하게 확대된 _fontSmall, 10% 이하 빨간색 강조)
        var row2Y = by + (_r * 0.066f).toNumber();
        dc.setColor(isCritical ? 0xF0544F : cornerMainCol, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            bx,
            row2Y,
            _fontSmall,
            pctStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // ========================================================================
    // 6B. 7:30 영역: 다른 나라 시간 동시 표시 (폭·문자열 캐싱으로 8Hz 중복 할당 제거)
    // ========================================================================
    private function drawDualTimeCorner(dc as Dc, effDialId as Number) as Void {
        if (_dualZone <= 0) {
            return;
        }

        var dual = _data.getDualTimeDisplay(_dualZone);
        var cityName = dual[:city] as String;
        var timeStr = dual[:time] as String;
        var ampmStr = dual[:ampm] as String;

        var dx = _cx - (_r * 0.485f).toNumber();
        var dy = _cy + (_r * 0.480f).toNumber();

        // Row 1: 지역명 (폰트 크기 캐싱)
        var row1Y = dy - (_r * 0.038f).toNumber();
        if (!cityName.equals(_cachedDualCity)) {
            _cachedDualCity = cityName;
            var cf = _fontMicro;
            if (dc.getTextWidthInPixels(cityName, cf) > (_r * 0.78f).toNumber()) {
                cf = Graphics.FONT_XTINY;
            }
            _cachedDualCityFont = cf;
        }
        dc.setColor(_colDualCity, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            dx,
            row1Y,
            _cachedDualCityFont,
            cityName,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // Row 2: 디지털 시각 (문자열 결합 캐싱)
        var row2Y = dy + (_r * 0.056f).toNumber();
        dc.setColor(_colDualTime, Graphics.COLOR_TRANSPARENT);
        if (ampmStr.length() > 0) {
            if (!timeStr.equals(_cachedDualTime) || !ampmStr.equals(_cachedDualAmPm)) {
                _cachedDualTime = timeStr;
                _cachedDualAmPm = ampmStr;
                _cachedDualFullTime = timeStr + " " + ampmStr;
            }
            dc.drawText(
                dx,
                row2Y,
                _fontMicro,
                _cachedDualFullTime,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
            );
        } else {
            dc.drawText(
                dx,
                row2Y,
                _fontSmall,
                timeStr,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
            );
        }
    }

    // ========================================================================
    // 7. drawBitmap2 + AffineTransform 회전 시침 / 분침 (0.2° 양자화 행렬 캐싱으로 8Hz 힙 할당 95% 제거)
    // ========================================================================
    private function drawRotatedBitmapHand(
        dc as Dc,
        bmp as Graphics.BitmapType?,
        shadowBmp as Graphics.BitmapType?,
        angle as Float,
        pivotRatioY as Float,
        shadowDx as Number,
        shadowDy as Number,
        isMinute as Boolean
    ) as Boolean {
        if (!_bitmapTransformSupported || !_hasDrawBitmap2 || bmp == null) {
            return false;
        }

        // 0.2° 단위 양자화: 시침은 ~24초, 분침은 ~2초 동안 동일 AffineTransform/Dictionary 재사용
        var step = (angle * 286.4789f).toNumber();
        var opts = isMinute ? _cachedMnOpts : _cachedHrOpts;
        var prevStep = isMinute ? _cachedMnAngleStep : _cachedHrAngleStep;

        if (opts == null || prevStep != step) {
            var bw = bmp.getWidth().toFloat();
            var bh = bmp.getHeight().toFloat();
            var px = bw / 2.0f;
            var py = bh * pivotRatioY;

            var xform = new Graphics.AffineTransform();
            xform.rotate(angle);
            xform.translate(-px, -py);

            opts = _hasBilinear
                ? { :transform => xform, :filterMode => Graphics.FILTER_MODE_BILINEAR }
                : { :transform => xform };

            if (isMinute) {
                _cachedMnAngleStep = step;
                _cachedMnOpts = opts;
            } else {
                _cachedHrAngleStep = step;
                _cachedHrOpts = opts;
            }
        }

        try {
            if (shadowBmp != null) {
                dc.drawBitmap2(_cx + shadowDx, _cy + shadowDy, shadowBmp, opts);
            }
            dc.drawBitmap2(_cx, _cy, bmp, opts);
            return true;
        } catch (ex) {
            _bitmapTransformSupported = false;
            return false;
        }
    }

    // ========================================================================
    // 8. 3D 중앙 캡 (밝은/어두운 다이얼 자동 적응)
    // ========================================================================
    private function drawCenterCap(dc as Dc, effLight as Boolean) as Void {
        var rOuter = (_r * 0.052f).toNumber();
        var rMid   = (_r * 0.036f).toNumber();
        var rInner = (_r * 0.015f).toNumber();
        if (rOuter < 5) { rOuter = 5; }
        if (rMid < 3)   { rMid = 3; }
        if (rInner < 2) { rInner = 2; }

        dc.setColor((_uniPrimary >= 0) ? _uniMuted : (effLight ? 0x374151 : 0x8A929C), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx, _cy, rOuter);
        dc.setColor((_uniPrimary >= 0) ? _uniPrimary : _accentColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx, _cy, rMid);
        dc.setColor(0x181A1E, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx, _cy, rInner);
    }

    // ========================================================================
    // 9. AOD용 1px 중공 아웃라인 바늘 (dauphine / baton / sword + 선택 야광 팁)
    // ========================================================================
    (:iconMenu)
    private function drawAodHand(
        dc as Dc, ox as Number, oy as Number,
        angle as Float, length as Float, halfW as Float,
        shape as Symbol, col as Number, tipCol as Number
    ) as Void {
        var pts;
        if (shape == :dauphine) {
            pts = [
                [ 0.0f,          length * 0.12f],
                [-halfW * 1.05f, -length * 0.08f],
                [ 0.0f,          -length],
                [ halfW * 1.05f, -length * 0.08f]
            ] as Array<Graphics.Point2D>;
        } else if (shape == :baton) {
            pts = [
                [-halfW * 0.65f,  0.0f],
                [-halfW * 0.65f, -length],
                [ halfW * 0.65f, -length],
                [ halfW * 0.65f,  0.0f]
            ] as Array<Graphics.Point2D>;
        } else {
            pts = [
                [-halfW * 0.50f,  0.0f],
                [-halfW * 0.85f, -length * 0.18f],
                [-halfW * 0.95f, -length * 0.76f],
                [ 0.0f,          -length],
                [ halfW * 0.95f, -length * 0.76f],
                [ halfW * 0.85f, -length * 0.18f],
                [ halfW * 0.50f,  0.0f]
            ] as Array<Graphics.Point2D>;
        }
        drawHollowPoly(dc, rotatePolygonAt(pts, angle, ox, oy), col);

        if (tipCol >= 0) {
            var tipPts = [
                [-halfW * 0.50f, -length * 0.62f],
                [-halfW * 0.52f, -length * 0.80f],
                [ 0.0f,          -length * 0.94f],
                [ halfW * 0.52f, -length * 0.80f],
                [ halfW * 0.50f, -length * 0.62f]
            ] as Array<Graphics.Point2D>;
            drawHollowPoly(dc, rotatePolygonAt(tipPts, angle, ox, oy), tipCol);
        }
    }

    (:iconMenu)
    private function drawHollowPoly(dc as Dc, rot as Array<Graphics.Point2D>, col as Number) as Void {
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        var n = rot.size();
        for (var i = 0; i < n; i++) {
            var next = (i + 1) % n;
            dc.drawLine(rot[i][0], rot[i][1], rot[next][0], rot[next][1]);
        }
    }

    (:iconMenu)
    private function rotatePolygonAt(pts as Array<Graphics.Point2D>, angle as Float, ox as Number, oy as Number) as Array<Graphics.Point2D> {
        var cosA = Math.cos(angle);
        var sinA = Math.sin(angle);
        var res = new Array<Graphics.Point2D>[pts.size()];
        for (var i = 0; i < pts.size(); i++) {
            var px = pts[i][0].toFloat();
            var py = pts[i][1].toFloat();
            res[i] = [ (px * cosA - py * sinA + ox).toNumber(), (px * sinA + py * cosA + oy).toNumber() ];
        }
        return res;
    }

    private function isValidDualZone(z as Number) as Boolean {
        if (z == 0) { return true; }
        if (z >= 1 && z <= 45) { return true; }
        if (z >= 101 && z <= 127) { return true; }
        if (z >= 130 && z <= 137) { return true; }
        return false;
    }

    private function formatGoalCompact(goal as Number) as String {
        if (goal >= 1000) {
            if (goal % 1000 == 0) {
                return (goal / 1000).format("%d") + "k";
            }
            return (goal.toFloat() / 1000.0f).format("%.1f") + "k";
        }
        return goal.format("%d");
    }

    private function formatWithCommas(val as Number) as String {
        var safeVal = (val < 0) ? 0 : val;
        var s = safeVal.format("%d");
        var len = s.length();
        if (len <= 3) { return s; }
        var out = "";
        for (var i = 0; i < len; i++) {
            if (i > 0 && ((len - i) % 3 == 0)) {
                out += ",";
            }
            out += s.substring(i, i + 1);
        }
        return out;
    }

    function onEnterSleep() as Void {
        _isSleeping = true;
        clearHideHands(false);
        stopSweepTimer();
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _isSleeping = false;
        syncSweepTimer();
        WatchUi.requestUpdate();
    }
}
