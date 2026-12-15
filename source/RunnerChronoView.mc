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

class RunnerChronoView extends WatchUi.WatchFace {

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

    // AMOLED AOD 번인 방지용 8단계 ±3px 비중첩 픽셀 시프트 테이블
    private const AOD_SHIFT_X = [ -3,  0,  3,  0, -2,  2,  2, -2 ];
    private const AOD_SHIFT_Y = [  0, -3,  0,  3, -2, -2,  2,  2 ];

    // 8Hz 핫루프 문자열·레이아웃·폴리곤 캐시 (초당 8회 문자열 포맷·삼각함수·힙 할당 제거)
    private var _cachedHrPoly as Array<Graphics.Point2D>? = null;
    private var _cachedHrPolyVersion as Number = -1;
    private var _cachedHrAccentStart as Number = 0;

    private var _cachedWeeklyKm as Float = -1.0f;
    private var _cachedWeeklyGoal as Float = -1.0f;
    private var _cachedWeeklyLabel as String = "";
    private var _cachedWeeklyIconX as Number = 0;
    private var _cachedWeeklyIconY as Number = 0;
    private var _cachedWeeklyIconCX as Number = 0;
    private var _cachedWeeklyIconCY as Number = 0;
    private var _cachedWeeklyIconXform as Graphics.AffineTransform? = null;
    private var _cachedWeeklyOffDeg as Number = 0;

    private var _cachedStepsVal as Number = -1;
    private var _cachedStepStr as String = "0";
    private var _cachedGoalVal as Number = -1;
    private var _cachedGoalStr as String = "10k";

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

    function reloadSettings() as Void {
        var dz = Properties.getValue("DualZone");
        if (dz instanceof Number && isValidDualZone(dz)) {
            _dualZone = dz;
        } else {
            _dualZone = 0;
        }

        var lang = Properties.getValue("Language");
        if (lang instanceof Number && lang >= 0 && lang <= 7) {
            _language = lang;
        } else {
            _language = 0;
        }

        var tf = Properties.getValue("TimeFormat");
        _timeFormat = (tf instanceof Number && tf == 1) ? 1 : 0;

        var tu = Properties.getValue("TempUnit");
        _tempUnit = (tu instanceof Number && tu == 1) ? 1 : 0;

        var sm = Properties.getValue("SecondMode");
        _secondMode = (sm instanceof Number && sm == 0) ? 0 : 1;

        var c = Properties.getValue("AccentColor");
        if (c instanceof Number) {
            var masked = c & 0xFFFFFF;
            _accentColor = (masked != 0) ? masked : 0xFF6600;
        } else {
            _accentColor = 0xFF6600;
        }

        var s = Properties.getValue("ShowSecondHand");
        if (s instanceof Number) {
            _showSeconds = (s != 0);
        } else if (s instanceof Boolean) {
            _showSeconds = s;
        } else {
            _showSeconds = true;
        }

        var g = Properties.getValue("WeeklyGoalKm");
        if (g instanceof Number) {
            var clampedKm = g;
            if (clampedKm < 1) { clampedKm = 1; }
            if (clampedKm > 1000) { clampedKm = 1000; }
            _weeklyGoalKm = clampedKm.toFloat();
        } else {
            _weeklyGoalKm = 40.0f;
        }

        var sg = Properties.getValue("StepGoal");
        if (sg instanceof Number) {
            var clampedSteps = sg;
            if (clampedSteps < 100) { clampedSteps = 100; }
            if (clampedSteps > 200000) { clampedSteps = 200000; }
            _stepGoal = clampedSteps;
        } else {
            _stepGoal = 10000;
        }

        _data.configure(_language, _timeFormat, _tempUnit);
        syncSweepTimer();
    }

    function shutdown() as Void {
        _isVisible = false;
        clearHideHands(false);
        stopSweepTimer();
        _data.shutdown();
    }

    function onShow() as Void {
        _isVisible = true;
        reloadSettings();
    }

    function onHide() as Void {
        _isVisible = false;
        clearHideHands(false);
        stopSweepTimer();
    }

    private function syncSweepTimer() as Void {
        // 저배터리(15% 이하)에서는 자동으로 8Hz 스윕을 1Hz 틱으로 낮춰 배터리 보호
        var shouldRun = _isVisible && !_isSleeping && !_handsHidden && _showSeconds && (_secondMode == 1) && !_data.isLowBattery();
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
        if (_isSleeping || !_isVisible || _handsHidden || _data.isLowBattery()) {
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

        // 9시 서브다이얼: 바디 배터리
        var dx9 = x - _sub9X;
        var dy9 = y - _sub9Y;
        if ((dx9 * dx9 + dy9 * dy9) <= hitR2) {
            if (hasExitTo && launchComplication(Complications.COMPLICATION_TYPE_BODY_BATTERY)) {
                clearHideHands(false);
                return true;
            }
            toggleHideHands();
            return true;
        }

        // 3시 서브다이얼: 심박수
        var dx3 = x - _sub3X;
        var dy3 = y - _sub3Y;
        if ((dx3 * dx3 + dy3 * dy3) <= hitR2) {
            if (hasExitTo && launchComplication(Complications.COMPLICATION_TYPE_HEART_RATE)) {
                clearHideHands(false);
                return true;
            }
            toggleHideHands();
            return true;
        }

        // 6시 서브다이얼: 걸음 수
        var dx6 = x - _sub6X;
        var dy6 = y - _sub6Y;
        if ((dx6 * dx6 + dy6 * dy6) <= hitR2) {
            if (hasExitTo && launchComplication(Complications.COMPLICATION_TYPE_STEPS)) {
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

        var ds = System.getDeviceSettings();
        _requiresBurnInProtection = (ds != null && (ds has :requiresBurnInProtection)) ? ds.requiresBurnInProtection : true;

        _cachedHrPolyVersion = -1;
        _cachedWeeklyKm = -1.0f;

        loadAssets();
        if (_dialBg != null) {
            _bgX = (_w - _dialBg.getWidth()) / 2;
            _bgY = (_h - _dialBg.getHeight()) / 2;
        }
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

        _dialBg         = WatchUi.loadResource(Rez.Drawables.DialBg) as Graphics.BitmapType;
        _handHour       = WatchUi.loadResource(Rez.Drawables.HandHour) as Graphics.BitmapType;
        _handMin        = WatchUi.loadResource(Rez.Drawables.HandMin) as Graphics.BitmapType;
        _handHourShadow = WatchUi.loadResource(Rez.Drawables.HandHourShadow) as Graphics.BitmapType;
        _handMinShadow  = WatchUi.loadResource(Rez.Drawables.HandMinShadow) as Graphics.BitmapType;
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

        // 배터리 충전/방전 상태 변화에 따라 8Hz 스윕 <-> 1Hz 절전 자동 동기화
        syncSweepTimer();

        // --- 1. 고해상도 정적 다이얼 바탕 이미지 ---
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (_dialBg != null) {
            dc.drawBitmap(_bgX, _bgY, _dialBg);
        }

        // --- 2. 동적 데이터 오버레이 ---
        drawTopWeeklyArc(dc);
        drawTopDateWeather(dc, mainGreg);
        drawSubdial9BodyBatt(dc);
        drawSubdial3HeartRate(dc);
        drawSubdial6StepsSun(dc);
        drawBatteryCorner(dc);
        drawDualTimeCorner(dc);

        // --- 3. 바늘 일시 숨김 모드: 시침·분침·초침을 숨기고 중앙 피벗 핀만 표시 ---
        if (_handsHidden) {
            var pinR = (_r * 0.018f).toNumber();
            if (pinR < 3) { pinR = 3; }
            dc.setColor(0x6E7682, Graphics.COLOR_TRANSPARENT);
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

        if (!drawRotatedBitmapHand(dc, _handHour, _handHourShadow, hourAngle, HOUR_PIVOT_RATIO_Y, _hrDx, _hrDy)) {
            drawHollowVectorHand(dc, hourAngle, _r * 0.64f, _r * 0.062f, false);
        }
        if (!drawRotatedBitmapHand(dc, _handMin, _handMinShadow, minAngle, MIN_PIVOT_RATIO_Y, _mnDx, _mnDy)) {
            drawHollowVectorHand(dc, minAngle, _r * 0.90f, _r * 0.050f, false);
        }

        // --- 5. 초침 (MIP 절전 시 초침만 숨김) + 중앙 메탈릭/오렌지 캡 ---
        if (_showSeconds && !_isSleeping) {
            drawSecondHand(dc, secAngle);
        }
        drawCenterCap(dc);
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
    // AOD (Always-On Display) — AMOLED 번인 방지(±3px 8단계 시프트, 1px 비안티앨리어싱, <1.2% 점등)
    // ========================================================================
    private function drawAodFace(dc as Dc, tInfo as Gregorian.Info) as Void {
        if (_hasAntiAlias) {
            dc.setAntiAlias(false);
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var shiftIdx = tInfo.min % 8;
        var sx = AOD_SHIFT_X[shiftIdx];
        var sy = AOD_SHIFT_Y[shiftIdx];
        var ox = _cx + sx;
        var oy = _cy + sy;

        // 12/3/6/9시 2x2px 저휘도 마커 (±3px 시프트로 연속 분 동일 픽셀 점등 0%)
        dc.setColor(0x464C54, Graphics.COLOR_TRANSPARENT);
        var dotR = (_r * 0.90f).toNumber();
        dc.fillRectangle(ox - 1, oy - dotR - 1, 2, 2);
        dc.fillRectangle(ox + dotR - 1, oy - 1, 2, 2);
        dc.fillRectangle(ox - 1, oy + dotR - 1, 2, 2);
        dc.fillRectangle(ox - dotR - 1, oy - 1, 2, 2);

        var hourAngle = (((tInfo.hour % 12) + (tInfo.min / 60.0)) * (Math.PI / 6.0)).toFloat();
        var minAngle  = (tInfo.min * (Math.PI / 30.0)).toFloat();

        drawHollowVectorHandOffset(dc, ox, oy, hourAngle, _r * 0.62f, _r * 0.052f, true);
        drawHollowVectorHandOffset(dc, ox, oy, minAngle,  _r * 0.88f, _r * 0.042f, true);

        dc.setColor(0x5A626C, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawCircle(ox, oy, (_r * 0.030f).toNumber());
    }

    // ========================================================================
    // 1. 상단 주간 러닝 거리 아크 (2배 굵기, 바깥쪽 확장: 0.853R) + 확대된 주간 목표 텍스트/아이콘
    // ========================================================================
    private function drawTopWeeklyArc(dc as Dc) as Void {
        var arcR = (_r * 0.853f).toNumber();
        var rawRatio = _data.weeklyRunKm / _weeklyGoalKm;
        var goalMet = (rawRatio >= 1.0f);
        var ratio = rawRatio;
        if (ratio < 0.0f) { ratio = 0.0f; }
        if (ratio > 1.0f) { ratio = 1.0f; }

        var penW = (_r * 0.036f).toNumber();
        if (penW < 4) { penW = 4; }

        // 목표 초과 시에도 아크는 목표값(100%=108°)까지만 표시, 0km일 때는 시작점 3° 마커 표시
        var sweep = (108.0f * ratio).toNumber();
        if (sweep < 3) { sweep = 3; }
        if (sweep > 108) { sweep = 108; }

        // 남은 미달성 구간: 연한 회색 점선 아크 (144 - sweep -> 36)
        var remStart = 144 - sweep - 2;
        if (remStart > 36) {
            var dashW = (penW > 3) ? (penW - 2) : penW;
            dc.setPenWidth(dashW);
            dc.setColor(0x4E5664, Graphics.COLOR_TRANSPARENT);
            for (var deg = remStart; deg > 37; deg -= 5) {
                var endD = deg - 2;
                if (endD < 36) { endD = 36; }
                dc.drawArc(_cx, _cy, arcR, Graphics.ARC_CLOCKWISE, deg, endD);
            }
            dc.setPenWidth(1);
        }

        // 달성 구간: 2배 굵어진 선명한 실선 아크 (100% 달성 시 에메랄드 그린 강조)
        var arcColor = goalMet ? 0x2ED573 : _accentColor;
        dc.setPenWidth(penW);
        dc.setColor(arcColor, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(_cx, _cy, arcR, Graphics.ARC_CLOCKWISE, 144, 144 - sweep);
        dc.setPenWidth(1);

        // 확대(+30%)된 주간 목표 텍스트 ("0.0/40km") + 아크 접선 방향 회전 러닝 아이콘 (값 변경 시에만 재계산)
        var kmNow = _data.weeklyRunKm;
        var textR = (_r * 0.742f).toNumber();
        var vfW = _vecFontWeekly;
        var runIcon = _icRun;
        if (_cachedWeeklyKm != kmNow || _cachedWeeklyGoal != _weeklyGoalKm) {
            _cachedWeeklyKm = kmNow;
            _cachedWeeklyGoal = _weeklyGoalKm;
            var kmStr = (kmNow < 0.05f) ? "0" : kmNow.format("%.1f");
            _cachedWeeklyLabel = kmStr + "/" + _weeklyGoalKm.format("%.0f") + "km";
            _cachedWeeklyOffDeg = 0;
            _cachedWeeklyIconXform = null;
            if (vfW != null && _hasDrawRadialText && runIcon != null) {
                var wPx = dc.getTextWidthInPixels(_cachedWeeklyLabel, vfW).toFloat();
                var iconW = runIcon.getWidth();
                var iconH = runIcon.getHeight();
                var radToDeg = 180.0f / Math.PI.toFloat();
                var halfTextDeg = ((wPx / 2.0f) / textR.toFloat()) * radToDeg;
                // 아이콘 자체 여백을 감안해 글자 바로 앞(~4px 간격)에 밀착 배치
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
                    _cachedWeeklyIconXform = xf;
                }
            }
        }

        var label = _cachedWeeklyLabel;
        dc.setColor(goalMet ? 0x6BE6A0 : 0xC8D0DC, Graphics.COLOR_TRANSPARENT);
        if (vfW != null && _hasDrawRadialText) {
            if (runIcon != null) {
                var iconXf = _cachedWeeklyIconXform;
                if (iconXf != null && _hasDrawBitmap2 && _bitmapTransformSupported) {
                    try {
                        if (_hasBilinear) {
                            dc.drawBitmap2(_cachedWeeklyIconCX, _cachedWeeklyIconCY, runIcon, {
                                :transform  => iconXf,
                                :filterMode => Graphics.FILTER_MODE_BILINEAR
                            });
                        } else {
                            dc.drawBitmap2(_cachedWeeklyIconCX, _cachedWeeklyIconCY, runIcon, {
                                :transform => iconXf
                            });
                        }
                    } catch (ex) {
                        dc.drawBitmap(_cachedWeeklyIconX, _cachedWeeklyIconY, runIcon);
                    }
                } else {
                    dc.drawBitmap(_cachedWeeklyIconX, _cachedWeeklyIconY, runIcon);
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
            if (runIcon != null) {
                var iw = runIcon.getWidth();
                var ih = runIcon.getHeight();
                var gap = 5;
                var sx = _cx - ((iw + gap + labelW) / 2);
                dc.drawBitmap(sx, textY - (ih / 2), runIcon);
                dc.drawText(sx + iw + gap, textY, _fontLarge, label, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            } else {
                dc.drawText(_cx, textY, _fontLarge, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }
    }

    // ========================================================================
    // 2. 12시 날짜 + 날씨 아이콘 + 기온
    // ========================================================================
    private function drawTopDateWeather(dc as Dc, now as Gregorian.Info) as Void {
        var dateY = _cy - (_r * 0.505f).toNumber();
        var tempY = _cy - (_r * 0.350f).toNumber();

        // 날짜 (선명한 _fontLarge)
        var dateStr = _data.formatDateString(now);
        var weather = _data.getWeatherSummary();

        dc.setColor(0xF2F5F8, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            _cx,
            dateY,
            _fontLarge,
            dateStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // 날씨 아이콘 + 기온 ("☀️ 13°C" — 확대된 아이콘 & _fontLarge)
        var tempStr = weather[:temp] as String;
        var wxIcon = getWeatherIconBitmap(weather[:icon] as Symbol);
        var tempW = dc.getTextWidthInPixels(tempStr, _fontLarge);

        if (wxIcon != null) {
            var iconW = wxIcon.getWidth();
            var iconH = wxIcon.getHeight();
            var gap = (_r * 0.028f).toNumber();
            var totalW = iconW + gap + tempW;
            var startX = _cx - (totalW / 2);
            dc.drawBitmap(startX, tempY - (iconH / 2), wxIcon);
            dc.setColor(0xF4F7FA, Graphics.COLOR_TRANSPARENT);
            dc.drawText(
                startX + iconW + gap,
                tempY,
                _fontLarge,
                tempStr,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
            );
        } else {
            dc.setColor(0xF4F7FA, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_cx, tempY, _fontLarge, tempStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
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
    // 3. 9시 서브다이얼: ⚡ + 바디 배터리 숫자 + "회복 5h" (간결 구성)
    // ========================================================================
    private function drawSubdial9BodyBatt(dc as Dc) as Void {
        var bb = _data.getBodyBattery();
        var bbVal = (bb != null) ? bb : 0;
        if (bbVal < 0) { bbVal = 0; }
        if (bbVal > 100) { bbVal = 100; }

        if (bbVal > 0) {
            var trackR = (_subR * 0.815f).toNumber();
            var arcW = (_subR * 0.060f).toNumber();
            if (arcW < 2) { arcW = 2; }
            var sweep = (270 * bbVal) / 100;
            if (sweep < 2)   { sweep = 2; }
            if (sweep > 270) { sweep = 270; }
            var endDeg = (225 - sweep + 360) % 360;

            var bbColor = 0x38B2D8; // 50..100: Garmin Body Battery 시안 블루
            if (bbVal <= 25) {
                bbColor = 0xD94038; // 0..25: 저에너지 레드
            } else if (bbVal < 50) {
                bbColor = 0xD98828; // 26..49: 웜 오렌지
            }

            dc.setPenWidth(arcW);
            dc.setColor(bbColor, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(_sub9X, _sub9Y, trackR, Graphics.ARC_CLOCKWISE, 225, endDeg);
            dc.setPenWidth(1);
        }

        // 번개 아이콘 + 바디 배터리 숫자 ("⚡ 78")
        var bbStr = (bb != null) ? bb.format("%d") : "--";
        var numW = dc.getTextWidthInPixels(bbStr, _fontMedium);
        var numY = _sub9Y - (_subR * 0.14f).toNumber();
        var bolt = _icBolt;

        dc.setColor(0xAEB6C2, Graphics.COLOR_TRANSPARENT);
        if (bolt != null) {
            var bw = bolt.getWidth();
            var bh = bolt.getHeight();
            var gap = 4;
            var startX = _sub9X - ((bw + gap + numW) / 2);
            dc.drawBitmap(startX, numY - (bh / 2), bolt);
            dc.drawText(startX + bw + gap, numY, _fontMedium, bbStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.drawText(_sub9X, numY, _fontMedium, bbStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        // 회복 시간 (한/일/중: "회복 5h", 영문/기타: 모래시계 아이콘 + "5h")
        var recDisp = _data.getRecoveryDisplay();
        var recUseIcon = recDisp[:useIcon] as Boolean;
        var recText = recDisp[:text] as String;
        var recY = _sub9Y + (_subR * 0.30f).toNumber();
        var recIcon = _icRecov;
        dc.setColor(0x8C95A2, Graphics.COLOR_TRANSPARENT);
        if (recUseIcon && recIcon != null) {
            var rw = recIcon.getWidth();
            var rh = recIcon.getHeight();
            var rGap = 4;
            var rTextW = dc.getTextWidthInPixels(recText, _fontMicro);
            var rx = _sub9X - ((rw + rGap + rTextW) / 2);
            dc.drawBitmap(rx, recY - (rh / 2), recIcon);
            dc.drawText(rx + rw + rGap, recY, _fontMicro, recText, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.drawText(
                _sub9X,
                recY,
                _fontMicro,
                recText,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
            );
        }
    }

    // ========================================================================
    // 4. 3시 서브다이얼: 상단 정중앙 120° VO2 MAX 동적 아크/곡선 텍스트 + 빨간 하트 심박수 + 추이 그래프
    // ========================================================================
    private function getVo2ZoneColor(vo2 as Number) as Number {
        // Garmin 표준 5구간 VO2 MAX 컬러 스케일 (낮음:적 -> 보통이하:주황 -> 양호:녹 -> 우수:청 -> 최상:보라)
        if (vo2 >= 56) { return 0x9A64D8; }
        if (vo2 >= 49) { return 0x2E98D8; }
        if (vo2 >= 42) { return 0x38B86A; }
        if (vo2 >= 35) { return 0xD97828; }
        return 0xD94038;
    }

    private function drawSubdial3HeartRate(dc as Dc) as Void {
        // 상단 정중앙(90°) 120° 대칭 VO2 MAX 동적 아크 게이지 (150° 시작 -> 30° 종료) + 내부 곡선 라벨
        var vo2 = _data.getVo2Max();
        if (vo2 != null) {
            var vo2Color = getVo2ZoneColor(vo2);

            // VO2 MAX 20..70 범위 정규화 -> 120° 아크 게이지
            var vo2Ratio = (vo2.toFloat() - 20.0f) / 50.0f;
            if (vo2Ratio < 0.05f) { vo2Ratio = 0.05f; }
            if (vo2Ratio > 1.0f)  { vo2Ratio = 1.0f; }
            var vo2Sweep = (120.0f * vo2Ratio).toNumber();
            if (vo2Sweep < 4)   { vo2Sweep = 4; }
            if (vo2Sweep > 120) { vo2Sweep = 120; }

            var vo2ArcR = (_subR * 0.819f).toNumber();
            var vo2ArcW = (_subR * 0.052f).toNumber();
            if (vo2ArcW < 2) { vo2ArcW = 2; }
            dc.setPenWidth(vo2ArcW);
            dc.setColor(vo2Color, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(_sub3X, _sub3Y, vo2ArcR, Graphics.ARC_CLOCKWISE, 150, 150 - vo2Sweep);
            dc.setPenWidth(1);

            dc.setColor(vo2Color, Graphics.COLOR_TRANSPARENT);
            var vfV = _vecFontVo2;
            if (vfV != null && _hasDrawRadialText) {
                dc.drawRadialText(
                    _sub3X,
                    _sub3Y,
                    vfV,
                    "VO2 MAX " + vo2.format("%d"),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER,
                    90,
                    (_subR * 0.655f).toNumber(),
                    Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE
                );
            } else {
                dc.drawText(
                    _sub3X,
                    _sub3Y - (_subR * 0.52f).toNumber(),
                    _fontMicro,
                    "VO2 " + vo2.format("%d"),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
                );
            }
        }

        // 빨간 하트 아이콘 + 현재 심박수 ("❤️ 80", bpm 표기 제거)
        var hr = _data.getCurrentHeartRate();
        var hrNumStr = (hr != null) ? hr.format("%d") : "--";
        var numW = dc.getTextWidthInPixels(hrNumStr, _fontMedium);
        var heart = _icHeart;
        var hw = (heart != null) ? heart.getWidth() : 0;
        var hh = (heart != null) ? heart.getHeight() : 0;
        var hGap = (heart != null) ? 4 : 0;

        var totalW = hw + hGap + numW;
        var startX = _sub3X - (totalW / 2);
        var hrY = _sub3Y - (_subR * 0.14f).toNumber();

        if (heart != null) {
            dc.drawBitmap(startX, hrY - (hh / 2) + 1, heart);
        }
        var numX = startX + hw + hGap;
        dc.setColor(0xAEB6C2, Graphics.COLOR_TRANSPARENT);
        dc.drawText(numX, hrY, _fontMedium, hrNumStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // 심박 이력 반투명 면적 채우기 + 추이 선 그래프 (폴리곤 캐싱으로 8Hz 힙 재할당 제거)
        var pts = _data.getHeartRateHistoryPoints(24);
        var n = pts.size();
        if (n >= 2) {
            var poly = _cachedHrPoly;
            if (poly == null || _cachedHrPolyVersion != _data.hrHistoryVersion) {
                var minHr = 220;
                var maxHr = 40;
                for (var i = 0; i < n; i++) {
                    if (pts[i] < minHr) { minHr = pts[i]; }
                    if (pts[i] > maxHr) { maxHr = pts[i]; }
                }
                if (maxHr <= minHr) { maxHr = minHr + 10; }
                var span = maxHr - minHr;

                var gx = _sub3X - (_subR * 0.65f).toNumber();
                var gw = (_subR * 1.30f).toNumber();
                var gy = _sub3Y + (_subR * 0.56f).toNumber();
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
                _cachedHrAccentStart = (n * 3) / 4;
                poly = built;
            }

            if (_hasCreateColor && _hasSetFill) {
                dc.setFill(Graphics.createColor(52, 136, 146, 160));
            } else {
                dc.setColor(0x1E2228, Graphics.COLOR_TRANSPARENT);
            }
            dc.fillPolygon(poly);

            var accentStart = _cachedHrAccentStart;
            var polyCount = poly.size() - 2;
            dc.setPenWidth(2);
            for (var i = 0; i < polyCount - 1; i++) {
                var p1 = poly[i + 1];
                var p2 = poly[i + 2];
                dc.setColor((i >= accentStart) ? 0xB8561E : 0x7E8792, Graphics.COLOR_TRANSPARENT);
                dc.drawLine(p1[0], p1[1], p2[0], p2[1]);
            }
            dc.setPenWidth(1);
        }
    }

    // ========================================================================
    // 5. 6시 서브다이얼: 발바닥 아이콘 + 걸음 수 + 설정 목표값(동적) + 일몰 시간
    // ========================================================================
    private function drawSubdial6StepsSun(dc as Dc) as Void {
        var st = _data.getStepsInfo();
        var steps = st[:steps] as Number;
        var goal  = (_stepGoal > 0) ? _stepGoal : (st[:goal] as Number);
        if (goal <= 0) { goal = 10000; }
        var weather = _data.getWeatherSummary();

        // 목표값을 넘어도 그래프는 목표값(100% = 220°, 200° -> 340°)으로만 고정 표시 (하단 일출/일몰 영역과 분리)
        var ratio = steps.toFloat() / goal.toFloat();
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
            dc.setColor((ratio >= 1.0f) ? 0x2ED573 : 0xB8561E, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(_sub6X, _sub6Y, arcR, Graphics.ARC_CLOCKWISE, 200, endDeg);
            dc.setPenWidth(1);
        }

        // 동적 눈금 라벨: 200° 시작점 좌측 "0", 340° 종료점 우측 설정된 Max 걸음 목표값 (캐싱)
        if (_cachedGoalVal != goal) {
            _cachedGoalVal = goal;
            _cachedGoalStr = formatGoalCompact(goal);
        }
        var scaleY = _sub6Y + (_subR * 0.16f).toNumber();
        dc.setColor(0x767E8A, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_sub6X + (_subR * 0.50f).toNumber(), scaleY, _fontMicro, _cachedGoalStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 발바닥 아이콘은 상단 중앙, 걸음 수는 아래 중앙에 분리 표시
        if (_cachedStepsVal != steps) {
            _cachedStepsVal = steps;
            _cachedStepStr = formatWithCommas(steps);
        }
        var stepStr = _cachedStepStr;
        var stepFont = _fontMedium;
        var iconY = _sub6Y - (_subR * 0.58f).toNumber();
        var stepY = _sub6Y - (_subR * 0.20f).toNumber();
        var stepsIcon = _icSteps;
        var maxTextW = (_subR * 1.50f).toNumber();
        var stepW = dc.getTextWidthInPixels(stepStr, stepFont);

        if (stepW > maxTextW) {
            stepFont = _fontSmall;
            stepW = dc.getTextWidthInPixels(stepStr, stepFont);
        }
        if (stepW > maxTextW) {
            stepFont = _fontMicro;
            stepW = dc.getTextWidthInPixels(stepStr, stepFont);
        }
        if (stepW > maxTextW) {
            stepFont = Graphics.FONT_XTINY;
        }

        dc.setColor(0xAEB6C2, Graphics.COLOR_TRANSPARENT);
        if (stepsIcon != null) {
            var sh = stepsIcon.getHeight();
            dc.drawBitmap(_sub6X - (stepsIcon.getWidth() / 2), iconY - (sh / 2), stepsIcon);
        }
        dc.drawText(_sub6X, stepY, stepFont, stepStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 다가오는 일출(↑) / 일몰(↓) 자동 전환 + 작고 깔끔한 _fontMicro 시간 표시
        var sunTime = weather[:sunTime] as String;
        var sunAmPm = weather[:sunAmPm] as String;
        var isSunrise = weather[:isSunrise] as Boolean;
        var sunY = _sub6Y + (_subR * 0.59f).toNumber();

        var fullSunStr = (sunAmPm.length() > 0) ? (sunTime + " " + sunAmPm) : sunTime;
        var textW = dc.getTextWidthInPixels(fullSunStr, _fontMicro);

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

        dc.setColor(isSunrise ? 0xC8A452 : 0x8C95A2, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(arrowX, arrowTop, arrowX, arrowBot);
        if (isSunrise) {
            // 상향 화살표 (↑ 일출)
            dc.drawLine(arrowX, arrowTop, arrowX - arrowHead, arrowTop + arrowHead);
            dc.drawLine(arrowX, arrowTop, arrowX + arrowHead, arrowTop + arrowHead);
        } else {
            // 하향 화살표 (↓ 일몰)
            dc.drawLine(arrowX, arrowBot, arrowX - arrowHead, arrowBot - arrowHead);
            dc.drawLine(arrowX, arrowBot, arrowX + arrowHead, arrowBot - arrowHead);
        }
        dc.setPenWidth(1);

        var textX = arrowX + arrowHead + arrowGap;
        dc.setColor(isSunrise ? 0xC8B68A : 0x98A2AE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(textX, sunY, _fontMicro, fullSunStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ========================================================================
    // 6. 4:30 영역: 배터리 아이콘 + 작은 잔량(%) + 연결 끊김 시에만 미니 BT 아이콘
    // ========================================================================
    private function drawBatteryCorner(dc as Dc) as Void {
        var bat = _data.getBatteryInfo();
        var pct = bat[:pct] as Number;
        var connected = bat[:connected] as Boolean;

        var bx = _cx + (_r * 0.485f).toNumber();
        var by = _cy + (_r * 0.480f).toNumber();

        var bw = (_r * 0.108f).toNumber();
        var bh = (_r * 0.058f).toNumber();
        if (bw < 15) { bw = 15; }
        if (bh < 8)  { bh = 8; }

        var pctStr = pct.format("%d") + "%";
        var isCritical = (pct <= 10);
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

        dc.setColor(isCritical ? 0xE53935 : 0x9AA4B0, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawRectangle(iconX, iconY, bw, bh);
        dc.fillRectangle(iconX + bw, iconY + (bh / 4), 2, bh / 2);

        var fillMax = bw - 4;
        var fillW = (fillMax * pct) / 100;
        if (fillW < 1 && pct > 0) { fillW = 1; }
        dc.setColor(isCritical ? 0xE53935 : 0xB4BCC8, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(iconX + 2, iconY + 2, fillW, bh - 4);

        if (showBtOff && btIcon != null) {
            dc.drawBitmap(iconX + bw + 2 + topGap, row1Y - (btH / 2), btIcon);
        }

        // Row 2: 배터리 퍼센트 (선명하게 확대된 _fontSmall, 10% 이하 빨간색 강조)
        var row2Y = by + (_r * 0.066f).toNumber();
        dc.setColor(isCritical ? 0xF0544F : 0xB4BCC8, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            bx,
            row2Y,
            _fontSmall,
            pctStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // ========================================================================
    // 6B. 7:30 영역: 다른 나라 시간 동시 표시 (설정에서 선택 시에만 지역명 + 디지털 시계 표시)
    // ========================================================================
    private function drawDualTimeCorner(dc as Dc) as Void {
        if (_dualZone <= 0) {
            return;
        }

        var dual = _data.getDualTimeDisplay(_dualZone);
        var cityName = dual[:city] as String;
        var timeStr = dual[:time] as String;
        var ampmStr = dual[:ampm] as String;

        // 4:30 배터리 영역의 정확히 좌우 대칭인 7:30 위치
        var dx = _cx - (_r * 0.485f).toNumber();
        var dy = _cy + (_r * 0.480f).toNumber();

        // Row 1: 지역명 (한글: "뉴욕", 기타: "NYC")
        var row1Y = dy - (_r * 0.038f).toNumber();
        var cityFont = _fontMicro;
        var maxCityLabelWidth = (_r * 0.78f).toNumber();
        if (dc.getTextWidthInPixels(cityName, cityFont) > maxCityLabelWidth) {
            cityFont = Graphics.FONT_XTINY;
        }
        dc.setColor(0x8A94A0, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            dx,
            row1Y,
            cityFont,
            cityName,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // Row 2: 디지털 시각 (24h: "07:09", 12h: "7:09 AM")
        var row2Y = dy + (_r * 0.056f).toNumber();
        dc.setColor(0xC2CAD6, Graphics.COLOR_TRANSPARENT);
        if (ampmStr.length() > 0) {
            dc.drawText(
                dx,
                row2Y,
                _fontMicro,
                timeStr + " " + ampmStr,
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
    // 7. drawBitmap2 + AffineTransform 회전 시침 / 분침 (+ 분리 드롭 섀도우)
    // ========================================================================
    private function drawRotatedBitmapHand(
        dc as Dc,
        bmp as Graphics.BitmapType?,
        shadowBmp as Graphics.BitmapType?,
        angle as Float,
        pivotRatioY as Float,
        shadowDx as Number,
        shadowDy as Number
    ) as Boolean {
        if (!_bitmapTransformSupported || !_hasDrawBitmap2 || bmp == null) {
            return false;
        }

        var bw = bmp.getWidth().toFloat();
        var bh = bmp.getHeight().toFloat();
        var px = bw / 2.0f;
        var py = bh * pivotRatioY;

        var xform = new Graphics.AffineTransform();
        xform.rotate(angle);
        xform.translate(-px, -py);

        try {
            if (_hasBilinear) {
                var optsBilinear = {
                    :transform  => xform,
                    :filterMode => Graphics.FILTER_MODE_BILINEAR
                };
                if (shadowBmp != null) {
                    dc.drawBitmap2(_cx + shadowDx, _cy + shadowDy, shadowBmp, optsBilinear);
                }
                dc.drawBitmap2(_cx, _cy, bmp, optsBilinear);
            } else {
                var optsBasic = {
                    :transform => xform
                };
                if (shadowBmp != null) {
                    dc.drawBitmap2(_cx + shadowDx, _cy + shadowDy, shadowBmp, optsBasic);
                }
                dc.drawBitmap2(_cx, _cy, bmp, optsBasic);
            }
            return true;
        } catch (ex) {
            _bitmapTransformSupported = false;
            return false;
        }
    }

    // ========================================================================
    // 8. 초침 (안티앨리어싱 벡터 + 그림자) 및 3D 중앙 캡
    // ========================================================================
    private function drawSecondHand(dc as Dc, angle as Float) as Void {
        var sinA = Math.sin(angle);
        var cosA = Math.cos(angle);
        var len  = _r * 0.955f;
        var tail = _r * 0.235f;

        var x1 = _cx - (sinA * tail).toNumber();
        var y1 = _cy + (cosA * tail).toNumber();
        var x2 = _cx + (sinA * len).toNumber();
        var y2 = _cy - (cosA * len).toNumber();

        var penW = (_r >= 180) ? 3 : 2;

        if (_hasCreateColor && _hasSetStroke) {
            dc.setStroke(Graphics.createColor(110, 0, 0, 0));
        } else {
            dc.setColor(0x101215, Graphics.COLOR_TRANSPARENT);
        }
        dc.setPenWidth(penW);
        dc.drawLine(x1 + 2, y1 + 3, x2 + 2, y2 + 3);

        dc.setColor(_accentColor, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(penW);
        dc.drawLine(x1, y1, x2, y2);
        dc.setPenWidth(1);
    }

    private function drawCenterCap(dc as Dc) as Void {
        var rOuter = (_r * 0.052f).toNumber();
        var rMid   = (_r * 0.036f).toNumber();
        var rInner = (_r * 0.015f).toNumber();
        if (rOuter < 5) { rOuter = 5; }
        if (rMid < 3)   { rMid = 3; }
        if (rInner < 2) { rInner = 2; }

        dc.setColor(0x8A929C, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx, _cy, rOuter);
        dc.setColor(_accentColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx, _cy, rMid);
        dc.setColor(0x181A1E, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx, _cy, rInner);
    }

    // ========================================================================
    // 9. 폴백 / AOD용 진짜 속이 뚫린 스켈레톤 벡터 바늘
    // ========================================================================
    private function drawHollowVectorHand(dc as Dc, angle as Float, length as Float, halfW as Float, aod as Boolean) as Void {
        drawHollowVectorHandOffset(dc, _cx, _cy, angle, length, halfW, aod);
    }

    private function drawHollowVectorHandOffset(
        dc as Dc, ox as Number, oy as Number,
        angle as Float, length as Float, halfW as Float, aod as Boolean
    ) as Void {
        var outerPts = [
            [-halfW * 0.55f,  0.0f],
            [-halfW * 0.90f, -length * 0.18f],
            [-halfW,         -length * 0.78f],
            [ 0.0f,          -length],
            [ halfW,         -length * 0.78f],
            [ halfW * 0.90f, -length * 0.18f],
            [ halfW * 0.55f,  0.0f]
        ] as Array<Graphics.Point2D>;
        var rotOuter = rotatePolygonAt(outerPts, angle, ox, oy);

        if (aod) {
            dc.setColor(0x6C747E, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            for (var i = 0; i < rotOuter.size(); i++) {
                var next = (i + 1) % rotOuter.size();
                dc.drawLine(rotOuter[i][0], rotOuter[i][1], rotOuter[next][0], rotOuter[next][1]);
            }
            return;
        }

        var leftRail = [
            [-halfW * 0.55f,  0.0f],
            [-halfW * 0.90f, -length * 0.18f],
            [-halfW * 0.98f, -length * 0.54f],
            [-halfW * 0.52f, -length * 0.54f],
            [-halfW * 0.36f, -length * 0.16f]
        ] as Array<Graphics.Point2D>;
        var rightRail = [
            [ halfW * 0.55f,  0.0f],
            [ halfW * 0.36f, -length * 0.16f],
            [ halfW * 0.52f, -length * 0.54f],
            [ halfW * 0.98f, -length * 0.54f],
            [ halfW * 0.90f, -length * 0.18f]
        ] as Array<Graphics.Point2D>;
        var tipBase = [
            [-halfW * 0.98f, -length * 0.52f],
            [-halfW,         -length * 0.78f],
            [ 0.0f,          -length],
            [ halfW,         -length * 0.78f],
            [ halfW * 0.98f, -length * 0.52f]
        ] as Array<Graphics.Point2D>;
        var lumePts = [
            [-halfW * 0.54f, -length * 0.56f],
            [-halfW * 0.56f, -length * 0.80f],
            [ 0.0f,          -length * 0.94f],
            [ halfW * 0.56f, -length * 0.80f],
            [ halfW * 0.54f, -length * 0.56f]
        ] as Array<Graphics.Point2D>;

        dc.setColor(0xD6DCE4, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(rotatePolygonAt(leftRail, angle, ox, oy));
        dc.setColor(0x969EA8, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(rotatePolygonAt(rightRail, angle, ox, oy));
        dc.setColor(0xC8D0DA, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(rotatePolygonAt(tipBase, angle, ox, oy));
        dc.setColor(0xC8F0A0, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(rotatePolygonAt(lumePts, angle, ox, oy));
    }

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
