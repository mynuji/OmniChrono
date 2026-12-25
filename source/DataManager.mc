import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Application.Storage;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

class DataManager {

    private const SUN_DAY_OFFSETS  = [ -86400, 0, 86400 ];
    private const ZONE_CITY_COUNT  = 46; // 0=Off, 1..45=세계 주요 도시
    private const FRAC_ZONE_COUNT  = 8;  // 130..137=분단위 UTC 오프셋

    // 선택된 단일 듀얼타임 지역 스칼라 캐시 (전체 46도시 테이블 상주 제거 -> 힙 대폭 절약)
    private var _dzMetaZoneId as Number = -1;
    private var _dzMetaLang as Number = -1;
    private var _dzMetaOffsetMin as Number = 0;
    private var _dzMetaDstRule as Number = 0;
    private var _dzMetaShortName as String = "";

    // 사용자 설정 캐시
    private var _languagePref as Number = 0; // 0=System
    private var _timeFormat as Number = 0;   // 0=24h, 1=12h
    private var _tempUnit as Number = 0;     // 0=Celsius, 1=Fahrenheit
    private var _needSun as Boolean = true;  // 6시 숨김(Bi-Compax) 시 일출/일몰 조회 스킵

    // Complications 캐시 값 (활성 슬롯에 필요한 항목만 선택 구독하여 불필요한 콜백 웨이크업 차단)
    private var _compSubMask as Number = -1;
    public var recoveryHours as Number? = null;
    public var weeklyRunKm as Float = 0.0f;
    public var vo2Max as Number? = null;
    private var _compBodyBattery as Number? = null;
    private var _compStress as Number? = null;

    // 단계별 배터리 최적화용 다중 TTL 캐시 (8Hz 스윕 시 센서/시스템/플래시 과호출 차단)
    private var _frameMoment as Time.Moment? = null;
    private var _frameSec as Number = -1;

    private var _lastLangRefreshSec as Number = -1;
    private var _cachedLang as Number = 1;
    private var _cachedDateKey as Number = -1;
    private var _cachedDateStr as String = "";
    (:iconMenu) private var _cachedAodDateKey as Number = -1;
    (:iconMenu) private var _cachedAodDateDict as Dictionary = { :dow => "", :md => "" };
    private var _cachedRecKey as Number = -1;
    private var _cachedRecDict as Dictionary = { :useIcon => true, :text => "--h" };
    private var _cachedDualKey as Number = -1;
    private var _cachedDualZone as Number = -1;
    private var _cachedDualDict as Dictionary = { :city => "", :time => "", :ampm => "" };

    private var _lastActRefreshSec as Number = -1;
    private var _lastHrFallbackSec as Number = -1;
    private var _cachedHr as Number? = null;
    private var _cachedActStress as Number? = null;
    private var _cachedSteps as Number = 0;
    private var _cachedStepGoal as Number = 10000;
    private var _cachedStepsDict as Dictionary = { :steps => 0, :goal => 10000 };

    private var _lastBbRefreshSec as Number = -1;
    private var _cachedBodyBattery as Number? = null;

    private var _lastBatRefreshSec as Number = -1;
    private var _cachedBatteryDict as Dictionary = { :pct => 100, :connected => true, :days => null };
    private var _cachedBatteryPct as Number = 100;

    private var _lastHrRefreshSec as Number = -1;
    private var _cachedHrHistory as Array<Number> = [] as Array<Number>;
    public var hrHistoryVersion as Number = 0;

    private var _lastStressValSec as Number = -1;
    private var _cachedStress as Number? = null;
    private var _lastStressHistSec as Number = -1;
    private var _cachedStressHistory as Array<Number> = [] as Array<Number>;
    public var stressHistoryVersion as Number = 0;

    private var _lastWeatherRefreshSec as Number = -1;
    private var _cachedSunEventSec as Number = -1;
    private var _cachedWeatherReady as Boolean = false;
    private var _cachedWeatherDict as Dictionary = {
        :temp      => "--°C",
        :icon      => :partly,
        :sunTime   => "--:--",
        :sunAmPm   => "",
        :isSunrise => false,
        :riseLabel => "↑ --:--",
        :setLabel  => "↓ --:--"
    };
    private var _lastVo2RefreshSec as Number = -1;

    // 개인정보 보호 + 플래시 쓰기 최소화용 저정밀(0.1° ≈ 11km) 위치 캐시
    private var _storageLocLoaded as Boolean = false;
    private var _cachedStorageLoc as Position.Location? = null;
    private var _savedCoarseLat as Double? = null;
    private var _savedCoarseLon as Double? = null;

    function initialize() {
        // Complication 구독은 OmniChronoView.reloadSettings()에서 활성 슬롯 비트마스크 기준으로 선택 구독
    }

    function shutdown() as Void {
        _compSubMask = -1;
        if ((Toybox has :Complications) && (Complications has :unsubscribeFromAllUpdates)) {
            try {
                Complications.unsubscribeFromAllUpdates();
            } catch (ex) {
            }
        }
    }

    function beginFrame(nowMoment as Time.Moment) as Void {
        _frameMoment = nowMoment;
        _frameSec = nowMoment.value();
    }

    private function getFrameMoment() as Time.Moment {
        var m = _frameMoment;
        if (m != null) {
            return m;
        }
        return Time.now();
    }

    private function getFrameSec() as Number {
        if (_frameSec >= 0) {
            return _frameSec;
        }
        return Time.now().value();
    }

    function configure(languagePref as Number, timeFormat as Number, tempUnit as Number, needSun as Boolean) as Void {
        var safeLang = (languagePref >= 0 && languagePref <= 7) ? languagePref : 0;
        var safeTf   = (timeFormat == 1) ? 1 : 0;
        var safeTu   = (tempUnit == 1) ? 1 : 0;
        var sunEnabledNow = (!_needSun && needSun);
        if (_languagePref != safeLang || _timeFormat != safeTf || _tempUnit != safeTu || sunEnabledNow) {
            _languagePref = safeLang;
            _timeFormat = safeTf;
            _tempUnit = safeTu;
            _needSun = needSun;
            _lastLangRefreshSec = -1;
            _cachedDateKey = -1;
            resetAodDateCache();
            _cachedRecKey = -1;
            _cachedDualKey = -1;
            _cachedWeatherReady = false;
            _lastWeatherRefreshSec = -1;
            _cachedSunEventSec = -1;
        } else {
            _needSun = needSun;
        }
    }

    // 실제 표시 언어 코드 반환 (1..7, 60초 캐싱)
    function resolveLanguage() as Number {
        if (_languagePref >= 1 && _languagePref <= 7) {
            return _languagePref;
        }
        var nowSec = getFrameSec();
        if (_lastLangRefreshSec >= 0 && nowSec >= _lastLangRefreshSec && (nowSec - _lastLangRefreshSec) < 60) {
            return _cachedLang;
        }
        var resolved = 1;
        var ds = System.getDeviceSettings();
        if (ds != null && (ds has :systemLanguage)) {
            var sl = ds.systemLanguage;
            if (sl == System.LANGUAGE_KOR) { resolved = 2; }
            else if (sl == System.LANGUAGE_JPN) { resolved = 3; }
            else if (sl == System.LANGUAGE_CHS || sl == System.LANGUAGE_CHT) { resolved = 4; }
            else if (sl == System.LANGUAGE_SPA) { resolved = 5; }
            else if (sl == System.LANGUAGE_DEU) { resolved = 6; }
            else if (sl == System.LANGUAGE_FRE) { resolved = 7; }
        }
        _cachedLang = resolved;
        _lastLangRefreshSec = nowSec;
        return resolved;
    }

    private function lookupDowName(lang as Number, dow as Number) as String {
        var idx = 0;
        if (lang == 2) { idx = 1; }
        else if (lang == 3 || lang == 4) { idx = 2; }
        else if (lang == 5) { idx = 3; }
        else if (lang == 6) { idx = 4; }
        else if (lang == 7) { idx = 5; }
        var tbl = Application.loadResource(Rez.JsonData.DowByLang) as Array<Array<String>>;
        return tbl[idx][dow];
    }

    private function lookupMonName(lang as Number, mon as Number) as String {
        var idx = 0;
        if (lang == 5) { idx = 1; }
        else if (lang == 6) { idx = 2; }
        else if (lang == 7) { idx = 3; }
        var tbl = Application.loadResource(Rez.JsonData.MonByLang) as Array<Array<String>>;
        return tbl[idx][mon];
    }

    // 12시 날짜 문자열 (한글: "12.6  일", 영문: "SUN 06 DEC" 등 — 일자/언어 단위 캐싱)
    function formatDateString(now as Gregorian.Info) as String {
        var dow = (now.day_of_week instanceof Number) ? (now.day_of_week as Number) : 1;
        var mon = (now.month instanceof Number) ? (now.month as Number) : 1;
        var day = now.day;
        if (dow < 1 || dow > 7) { dow = 1; }
        if (mon < 1 || mon > 12) { mon = 1; }
        if (day < 1 || day > 31) { day = 1; }

        var lang = resolveLanguage();
        var key = (mon * 10000) + (day * 100) + (dow * 10) + lang;
        if (_cachedDateKey == key && _cachedDateStr.length() > 0) {
            return _cachedDateStr;
        }

        var dowStr = lookupDowName(lang, dow);
        var result = (lang == 2 || lang == 3 || lang == 4)
            ? (mon.format("%d") + "." + day.format("%d") + "  " + dowStr)
            : (dowStr + " " + day.format("%02d") + " " + lookupMonName(lang, mon));
        _cachedDateKey = key;
        _cachedDateStr = result;
        return result;
    }

    // AOD 좌측 2줄 날짜/요일 분리 포맷 (A3 Bauhaus Ring용 — 딕셔너리 재사용)
    (:iconMenu)
    private function resetAodDateCache() as Void {
        _cachedAodDateKey = -1;
    }

    (:noIconMenu)
    private function resetAodDateCache() as Void {
    }

    (:iconMenu)
    function formatAodDateSplit(now as Gregorian.Info) as Dictionary {
        var dow = (now.day_of_week instanceof Number) ? (now.day_of_week as Number) : 1;
        var mon = (now.month instanceof Number) ? (now.month as Number) : 1;
        var day = now.day;
        if (dow < 1 || dow > 7) { dow = 1; }
        if (mon < 1 || mon > 12) { mon = 1; }
        if (day < 1 || day > 31) { day = 1; }

        var lang = resolveLanguage();
        var key = (mon * 10000) + (day * 100) + (dow * 10) + lang;
        if (_cachedAodDateKey == key) {
            return _cachedAodDateDict;
        }

        _cachedAodDateDict[:dow] = lookupDowName(lang, dow);
        _cachedAodDateDict[:md]  = (lang == 2 || lang == 3 || lang == 4)
            ? (mon.format("%d") + "." + day.format("%d"))
            : (day.format("%02d") + " " + lookupMonName(lang, mon));
        _cachedAodDateKey = key;
        return _cachedAodDateDict;
    }

    // 9시 서브다이얼 회복 시간 표시 정보 (캐싱 + 딕셔너리 재사용 — 힙 할당 제거)
    function getRecoveryDisplay() as Dictionary {
        var lang = resolveLanguage();
        var rec = recoveryHours;
        var recVal = (rec != null) ? rec : -1;
        var key = (recVal * 16) + lang;
        if (_cachedRecKey == key) {
            return _cachedRecDict;
        }
        var hrStr = (rec != null) ? (rec.format("%d") + "h") : "--h";
        if (lang == 2) {
            _cachedRecDict[:useIcon] = false;
            _cachedRecDict[:text] = (rec != null) ? ("회복 " + hrStr) : "회복 --";
        } else if (lang == 3) {
            _cachedRecDict[:useIcon] = false;
            _cachedRecDict[:text] = (rec != null) ? ("回復 " + hrStr) : "回復 --";
        } else if (lang == 4) {
            _cachedRecDict[:useIcon] = false;
            _cachedRecDict[:text] = (rec != null) ? ("恢复 " + hrStr) : "恢复 --";
        } else {
            _cachedRecDict[:useIcon] = true;
            _cachedRecDict[:text] = hrStr;
        }
        _cachedRecKey = key;
        return _cachedRecDict;
    }

    // 12시간 / 24시간제 디지털 시간 포맷터 (입력 범위 정규화 포함)
    function formatDigitalTime(hour24 as Number, min as Number) as Dictionary {
        var safeHr = ((hour24 % 24) + 24) % 24;
        var safeMin = ((min % 60) + 60) % 60;
        if (_timeFormat == 1) {
            var isPm = (safeHr >= 12);
            var h12 = safeHr % 12;
            if (h12 == 0) { h12 = 12; }
            return {
                :time => h12.format("%d") + ":" + safeMin.format("%02d"),
                :ampm => isPm ? "PM" : "AM"
            };
        }
        return {
            :time => safeHr.format("%02d") + ":" + safeMin.format("%02d"),
            :ampm => ""
        };
    }

    // 7:30 듀얼 타임 표시 정보 (분 단위 캐싱 + 딕셔너리 재사용)
    function getDualTimeDisplay(zoneId as Number) as Dictionary {
        var nowMoment = getFrameMoment();
        var minuteBucket = nowMoment.value() / 60;
        if (_cachedDualKey == minuteBucket && _cachedDualZone == zoneId) {
            return _cachedDualDict;
        }
        var dualGreg = getZoneGregorianForMoment(zoneId, nowMoment);
        var formatted = formatDigitalTime(dualGreg.hour, dualGreg.min);
        _cachedDualDict[:city] = getZoneShortName(zoneId);
        _cachedDualDict[:time] = formatted[:time] as String;
        _cachedDualDict[:ampm] = formatted[:ampm] as String;
        _cachedDualKey = minuteBucket;
        _cachedDualZone = zoneId;
        return _cachedDualDict;
    }

    // 선택된 단일 듀얼타임 지역 메타데이터만 1회 로드하여 캐싱 (전체 46도시 배열 상주 제거)
    private function ensureDualZoneMeta(zoneId as Number) as Void {
        var lang = resolveLanguage();
        if (_dzMetaZoneId == zoneId && _dzMetaLang == lang) {
            return;
        }
        _dzMetaZoneId = zoneId;
        _dzMetaLang = lang;
        _dzMetaOffsetMin = 0;
        _dzMetaDstRule = 0;
        _dzMetaShortName = "";

        if (zoneId >= 1 && zoneId < ZONE_CITY_COUNT) {
            var offs = Application.loadResource(Rez.JsonData.ZoneOffsetMin) as Array<Number>;
            var dsts = Application.loadResource(Rez.JsonData.ZoneDstRule) as Array<Number>;
            var names = Application.loadResource((lang == 2) ? Rez.JsonData.ZoneCodesKo : Rez.JsonData.ZoneCodesEn) as Array<String>;
            _dzMetaOffsetMin = offs[zoneId];
            _dzMetaDstRule   = dsts[zoneId];
            _dzMetaShortName = names[zoneId];
        } else if (zoneId >= 101 && zoneId <= 127) {
            var offsetHr = zoneId - 113;
            _dzMetaOffsetMin = offsetHr * 60;
            _dzMetaShortName = "GMT" + ((offsetHr >= 0) ? "+" : "") + offsetHr.format("%d");
        } else if (zoneId >= 130 && zoneId < (130 + FRAC_ZONE_COUNT)) {
            var fOffs = Application.loadResource(Rez.JsonData.FracUtcMin) as Array<Number>;
            var fNames = Application.loadResource(Rez.JsonData.FracZoneCodes) as Array<String>;
            var fi = zoneId - 130;
            _dzMetaOffsetMin = fOffs[fi];
            _dzMetaShortName = fNames[fi];
        }
    }

    // 선택한 듀얼 타임 지역(1..45=세계 주요 도시, 101..127=UTC-12..+14, 130..137=분단위 UTC)의 현지 시각 반환
    function getZoneGregorianForMoment(zoneId as Number, moment as Time.Moment) as Gregorian.Info {
        if ((zoneId >= 1 && zoneId < ZONE_CITY_COUNT) ||
            (zoneId >= 101 && zoneId <= 127) ||
            (zoneId >= 130 && zoneId < (130 + FRAC_ZONE_COUNT))) {
            ensureDualZoneMeta(zoneId);
            var baseOffsetSec = _dzMetaOffsetMin * 60;
            var offsetSec = baseOffsetSec;
            if (_dzMetaDstRule != 0) {
                var stdLocal = Gregorian.utcInfo(new Time.Moment(moment.value() + baseOffsetSec), Time.FORMAT_SHORT);
                offsetSec += computeDstOffsetSec(_dzMetaDstRule, stdLocal, _dzMetaOffsetMin);
            }
            var shifted = new Time.Moment(moment.value() + offsetSec);
            return Gregorian.utcInfo(shifted, Time.FORMAT_SHORT);
        }
        return Gregorian.info(moment, Time.FORMAT_SHORT);
    }

    // 7:30 듀얼 타임 지역 표시명 (한글 도시명 / 영문 코드 / UTC±N)
    function getZoneShortName(zoneId as Number) as String {
        if ((zoneId >= 1 && zoneId < ZONE_CITY_COUNT) ||
            (zoneId >= 101 && zoneId <= 127) ||
            (zoneId >= 130 && zoneId < (130 + FRAC_ZONE_COUNT))) {
            ensureDualZoneMeta(zoneId);
            return _dzMetaShortName;
        }
        return "";
    }

    private function computeDstOffsetSec(rule as Number, localStd as Gregorian.Info, baseOffsetMin as Number) as Number {
        if (rule == 0) {
            return 0;
        }
        var mon = (localStd.month instanceof Number) ? (localStd.month as Number) : 1;
        var day = localStd.day;
        var dow = (localStd.day_of_week instanceof Number) ? (localStd.day_of_week as Number) : 1;
        var hr  = localStd.hour;
        var weekSunday = day - (dow - 1);

        if (rule == 1) {
            // EU / UK transitions happen at 01:00 UTC; convert that to standard local time.
            var transitionHour = (baseOffsetMin / 60) + 1;
            if (mon > 3 && mon < 10) { return 3600; }
            if (mon == 3 && weekSunday >= 25 && (dow > 1 || hr >= transitionHour)) { return 3600; }
            if (mon == 10 && (weekSunday < 25 || (weekSunday >= 25 && dow == 1 && hr < transitionHour))) { return 3600; }
        } else if (rule == 2) {
            // US / Canada: second Sunday in March at 02:00 standard, first Sunday in November at 01:00 standard.
            if (mon > 3 && mon < 11) { return 3600; }
            if (mon == 3 && (weekSunday > 14 || (weekSunday >= 8 && (dow > 1 || hr >= 2)))) { return 3600; }
            if (mon == 11 && (weekSunday < 1 || (weekSunday <= 7 && dow == 1 && hr < 1))) { return 3600; }
        } else if (rule == 3) {
            // Australia (Sydney/Melbourne): first Sunday in October at 02:00 standard; first Sunday in April ends at 02:00 standard.
            if (mon > 10 || mon < 4) { return 3600; }
            if (mon == 10 && (weekSunday > 7 || (weekSunday >= 1 && (dow > 1 || hr >= 2)))) { return 3600; }
            if (mon == 4 && (weekSunday < 1 || (weekSunday <= 7 && dow == 1 && hr < 2))) { return 3600; }
        } else if (rule == 4) {
            // New Zealand (Auckland): last Sunday in September and first Sunday in April, both at 02:00 standard.
            if (mon > 9 || mon < 4) { return 3600; }
            if (mon == 9 && weekSunday >= 25 && (dow > 1 || hr >= 2)) { return 3600; }
            if (mon == 4 && (weekSunday < 1 || (weekSunday <= 7 && dow == 1 && hr < 2))) { return 3600; }
        }
        return 0;
    }

    // 현재 활성 슬롯에 필요한 Complication만 선택 구독 (미사용 Stress/VO2/Weekly 백그라운드 콜백 웨이크업 제거)
    // 비트마스크: 1=Recovery, 2=WeeklyRun, 4=VO2Max, 8=BodyBattery, 16=Stress
    function syncComplicationSubscriptions(mask as Number) as Void {
        if (_compSubMask == mask) {
            return;
        }
        _compSubMask = mask;
        if (!(Toybox has :Complications)) {
            return;
        }
        try {
            if (Complications has :unsubscribeFromAllUpdates) {
                Complications.unsubscribeFromAllUpdates();
            }
            if (mask == 0) {
                return;
            }
            Complications.registerComplicationChangeCallback(method(:onComplicationUpdated));

            var ids = [] as Array<Complications.Type>;
            if ((mask & 1) != 0)  { ids.add(Complications.COMPLICATION_TYPE_RECOVERY_TIME); }
            if ((mask & 2) != 0)  { ids.add(Complications.COMPLICATION_TYPE_WEEKLY_RUN_DISTANCE); }
            if ((mask & 4) != 0)  {
                ids.add(Complications.COMPLICATION_TYPE_VO2MAX_RUN);
                if (Complications has :COMPLICATION_TYPE_VO2MAX_BIKE) {
                    ids.add(Complications.COMPLICATION_TYPE_VO2MAX_BIKE);
                }
            }
            if ((mask & 8) != 0)  { ids.add(Complications.COMPLICATION_TYPE_BODY_BATTERY); }
            if ((mask & 16) != 0 && (Complications has :COMPLICATION_TYPE_STRESS)) {
                ids.add(Complications.COMPLICATION_TYPE_STRESS);
            }

            for (var i = 0; i < ids.size(); i++) {
                var cid = new Complications.Id(ids[i]);
                try {
                    Complications.subscribeToUpdates(cid);
                    onComplicationUpdated(cid);
                } catch (subEx) {
                    // 미지원 Complication 무시
                }
            }
        } catch (ex) {
            // 시뮬레이터나 미지원 항목 예외 무시
        }
    }

    function onComplicationUpdated(id as Complications.Id) as Void {
        try {
            var comp = Complications.getComplication(id);
            var val = comp.value;
            if (val == null) {
                return;
            }
            var type = id.getType();
            if (type == Complications.COMPLICATION_TYPE_RECOVERY_TIME) {
                if (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double) {
                    var rh = (val.toNumber() / 60);
                    if (rh < 0) { rh = 0; }
                    if (rh > 999) { rh = 999; }
                    recoveryHours = rh;
                }
            } else if (type == Complications.COMPLICATION_TYPE_WEEKLY_RUN_DISTANCE) {
                if (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double) {
                    var km = val.toFloat() / 1000.0f;
                    if (km < 0.0f) { km = 0.0f; }
                    if (km > 5000.0f) { km = 5000.0f; }
                    weeklyRunKm = km;
                }
            } else if (type == Complications.COMPLICATION_TYPE_VO2MAX_RUN) {
                var v = parseVo2Value(val);
                if (v != null) {
                    vo2Max = v;
                }
            } else if ((Complications has :COMPLICATION_TYPE_VO2MAX_BIKE) && type == Complications.COMPLICATION_TYPE_VO2MAX_BIKE) {
                if (vo2Max == null) {
                    var vb = parseVo2Value(val);
                    if (vb != null) {
                        vo2Max = vb;
                    }
                }
            } else if (type == Complications.COMPLICATION_TYPE_BODY_BATTERY) {
                if (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double) {
                    var bb = val.toNumber();
                    if (bb < 0) { bb = 0; }
                    if (bb > 100) { bb = 100; }
                    _compBodyBattery = bb;
                    _cachedBodyBattery = bb;
                    _lastBbRefreshSec = Time.now().value();
                }
            } else if ((Complications has :COMPLICATION_TYPE_STRESS) && type == Complications.COMPLICATION_TYPE_STRESS) {
                if (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double) {
                    var sv = val.toNumber();
                    if (sv >= 0 && sv <= 100) {
                        _compStress = sv;
                        _cachedStress = sv;
                        _lastStressValSec = Time.now().value();
                    }
                }
            }
        } catch (ex) {
        }
    }

    private function parseVo2Value(val as Object?) as Number? {
        if (val == null) {
            return null;
        }
        var n = null;
        if (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double) {
            n = val.toNumber();
        } else if (val instanceof String) {
            n = val.toNumber();
        }
        if (n instanceof Number && n >= 10 && n <= 120) {
            return n;
        }
        return null;
    }

    // VO2 MAX 조회 (10분 캐싱 + 러닝 VO2 MAX 우선, 미기록 시 사이클링 VO2 MAX 폴백)
    function getVo2Max() as Number? {
        var nowSec = getFrameSec();
        if (_lastVo2RefreshSec >= 0 && nowSec >= _lastVo2RefreshSec && (nowSec - _lastVo2RefreshSec) < 600) {
            return vo2Max;
        }
        _lastVo2RefreshSec = nowSec;
        if (Toybox has :Complications) {
            var latest = null;
            try {
                var cRun = Complications.getComplication(new Complications.Id(Complications.COMPLICATION_TYPE_VO2MAX_RUN));
                if (cRun != null) {
                    latest = parseVo2Value(cRun.value);
                }
            } catch (ex) {
            }
            if (latest == null && (Complications has :COMPLICATION_TYPE_VO2MAX_BIKE)) {
                try {
                    var cBike = Complications.getComplication(new Complications.Id(Complications.COMPLICATION_TYPE_VO2MAX_BIKE));
                    if (cBike != null) {
                        latest = parseVo2Value(cBike.value);
                    }
                } catch (ex) {
                }
            }
            if (latest != null) {
                vo2Max = latest;
            }
        }
        return vo2Max;
    }

    // 바디 배터리 (0~100, 60초 캐싱으로 SensorHistory 과호출 방지)
    function getBodyBattery() as Number? {
        var nowSec = getFrameSec();
        if (_lastBbRefreshSec >= 0 && nowSec >= _lastBbRefreshSec && (nowSec - _lastBbRefreshSec) < 60) {
            return (_cachedBodyBattery != null) ? _cachedBodyBattery : _compBodyBattery;
        }
        var result = _compBodyBattery;
        if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
            try {
                var iter = SensorHistory.getBodyBatteryHistory({ :period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST });
                if (iter != null) {
                    var sample = iter.next();
                    if (sample != null) {
                        var d = sample.data;
                        if (d != null) {
                            var v = d.toNumber();
                            if (v < 0) { v = 0; }
                            if (v > 100) { v = 100; }
                            result = v;
                        }
                    }
                }
            } catch (ex) {
            }
        }
        _cachedBodyBattery = result;
        _lastBbRefreshSec = nowSec;
        return result;
    }

    // ActivityMonitor 1초 통합 스냅샷 (심박수 + 걸음 수 1회 조회 + 캐시 딕셔너리 재사용으로 힙 할당 제거)
    private function refreshActivitySnapshot() as Void {
        var nowSec = getFrameSec();
        if (_lastActRefreshSec == nowSec) {
            return;
        }
        _lastActRefreshSec = nowSec;

        var info = ActivityMonitor.getInfo();
        var hrVal = null;
        if (info != null) {
            var s = info.steps;
            var g = info.stepGoal;
            _cachedSteps = (s != null && s >= 0) ? s : 0;
            _cachedStepGoal = (g != null && g >= 100 && g <= 200000) ? g : 10000;
            _cachedStepsDict[:steps] = _cachedSteps;
            _cachedStepsDict[:goal]  = _cachedStepGoal;

            if (info has :currentHeartRate) {
                var curHr = info.currentHeartRate;
                if (curHr instanceof Number && curHr > 0 && curHr < 260) {
                    hrVal = curHr;
                }
            }
            if ((_compSubMask & 16) != 0 && (info has :stressScore)) {
                var sc = info.stressScore;
                _cachedActStress = (sc instanceof Number && sc >= 0 && sc <= 100) ? sc : null;
            }
        }
        if (hrVal == null) {
            // 실시간 심박이 없을 때(미착용/센서 준비 중) getHeartRateHistory 폴백은 5초 간격으로 제한
            if (_lastHrFallbackSec >= 0 && nowSec >= _lastHrFallbackSec && (nowSec - _lastHrFallbackSec) < 5) {
                return;
            }
            _lastHrFallbackSec = nowSec;
            try {
                var hrIter = ActivityMonitor.getHeartRateHistory(1, true);
                if (hrIter != null) {
                    var sample = hrIter.next();
                    if (sample != null) {
                        var shr = sample.heartRate;
                        if (shr instanceof Number && shr != ActivityMonitor.INVALID_HR_SAMPLE && shr > 0 && shr < 260) {
                            hrVal = shr;
                        }
                    }
                }
            } catch (ex) {
            }
        } else {
            _lastHrFallbackSec = -1;
        }
        _cachedHr = hrVal;
    }

    // 현재 심박수 (1초 캐싱)
    function getCurrentHeartRate() as Number? {
        refreshActivitySnapshot();
        return _cachedHr;
    }

    // 최근 심박수 이력 (3시 서브다이얼 그래프용, 180초 캐싱 / 미착용·빈 이력 시 30초 백오프)
    function getHeartRateHistoryPoints(maxPoints as Number) as Array<Number> {
        var nowSec = getFrameSec();
        var historyTtl = (_cachedHrHistory.size() > 0) ? 180 : 30;
        if (_lastHrRefreshSec >= 0 && nowSec >= _lastHrRefreshSec && (nowSec - _lastHrRefreshSec) < historyTtl) {
            return _cachedHrHistory;
        }

        var points = [] as Array<Number>;
        if ((Toybox has :SensorHistory) && (SensorHistory has :getHeartRateHistory)) {
            try {
                var iter = SensorHistory.getHeartRateHistory({
                    :period => maxPoints,
                    :order => SensorHistory.ORDER_OLDEST_FIRST
                });
                if (iter != null) {
                    var sample = iter.next();
                    while (sample != null) {
                        var d = sample.data;
                        if (d != null) {
                            var v = d.toNumber();
                            if (v > 20 && v < 260) {
                                points.add(v);
                            }
                        }
                        sample = iter.next();
                    }
                }
            } catch (ex) {
            }
        }
        _lastHrRefreshSec = nowSec;
        _cachedHrHistory = points;
        hrHistoryVersion++;
        return points;
    }

    // 현재 스트레스 지수 (0~100, Complication 푸시 우선 + 1초 스냅샷 재사용 + SensorHistory 30초 폴백)
    function getCurrentStress() as Number? {
        var nowSec = getFrameSec();
        if (_lastStressValSec >= 0 && nowSec >= _lastStressValSec && (nowSec - _lastStressValSec) < 30) {
            return (_cachedStress != null) ? _cachedStress : _compStress;
        }
        var result = _compStress;
        if (result == null) {
            refreshActivitySnapshot();
            result = _cachedActStress;
        }
        if (result == null && (Toybox has :SensorHistory) && (SensorHistory has :getStressHistory)) {
            try {
                var iter = SensorHistory.getStressHistory({ :period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST });
                if (iter != null) {
                    var sample = iter.next();
                    if (sample != null) {
                        var sd = sample.data;
                        if (sd != null) {
                            var sv = sd.toNumber();
                            if (sv >= 0 && sv <= 100) {
                                result = sv;
                            }
                        }
                    }
                }
            } catch (ex) {
            }
        }
        _cachedStress = result;
        _lastStressValSec = nowSec;
        return result;
    }

    // 최근 스트레스 이력 (24포인트 추이 그래프용, 180초 캐싱 / 빈 이력 30초 백오프)
    function getStressHistoryPoints(maxPoints as Number) as Array<Number> {
        var nowSec = getFrameSec();
        var historyTtl = (_cachedStressHistory.size() > 0) ? 180 : 30;
        if (_lastStressHistSec >= 0 && nowSec >= _lastStressHistSec && (nowSec - _lastStressHistSec) < historyTtl) {
            return _cachedStressHistory;
        }

        var points = [] as Array<Number>;
        if ((Toybox has :SensorHistory) && (SensorHistory has :getStressHistory)) {
            try {
                var iter = SensorHistory.getStressHistory({
                    :period => maxPoints,
                    :order => SensorHistory.ORDER_OLDEST_FIRST
                });
                if (iter != null) {
                    var sample = iter.next();
                    while (sample != null) {
                        var d = sample.data;
                        if (d != null) {
                            var v = d.toNumber();
                            if (v >= 0 && v <= 100) {
                                points.add(v);
                            }
                        }
                        sample = iter.next();
                    }
                }
            } catch (ex) {
            }
        }
        _lastStressHistSec = nowSec;
        _cachedStressHistory = points;
        stressHistoryVersion++;
        return points;
    }

    // 걸음 수 및 목표 (1초 통합 스냅샷 + 캐시 딕셔너리 재사용)
    function getStepsInfo() as Dictionary {
        refreshActivitySnapshot();
        return _cachedStepsDict;
    }

    // 기본 날씨 요약 (기온, 아이콘 키, 다가오는 일출/일몰 자동 전환 + 10분 캐싱 / 6시 숨김 시 일출일몰 조회 스킵)
    function getWeatherSummary() as Dictionary {
        var nowSec = getFrameSec();
        var hasSun = (!_needSun || _cachedSunEventSec >= 0);
        var sunStillFuture = (!_needSun || _cachedSunEventSec < 0 || nowSec < _cachedSunEventSec);
        var ttl = hasSun ? 600 : 60;
        if (_cachedWeatherReady && _lastWeatherRefreshSec >= 0 && nowSec >= _lastWeatherRefreshSec && (nowSec - _lastWeatherRefreshSec) < ttl && sunStillFuture) {
            return _cachedWeatherDict;
        }

        var useFahrenheit = (_tempUnit == 1);
        var unitStr = useFahrenheit ? "°F" : "°C";

        var tempStr = "--" + unitStr;
        var iconKey = :partly;
        var sunTimeStr = "--:--";
        var sunAmPmStr = "";
        var isSunrise = false;
        var riseTimeStr = "--:--";
        var setTimeStr = "--:--";

        if (Toybox has :Weather) {
            var cond = null;
            try {
                cond = Weather.getCurrentConditions();
            } catch (ex) {
            }
            if (cond != null) {
                var rawTemp = cond.temperature;
                if (rawTemp instanceof Number || rawTemp instanceof Float || rawTemp instanceof Double) {
                    var tempC = rawTemp.toFloat();
                    if (tempC >= -90.0f && tempC <= 70.0f) {
                        var t = formatTempValue(tempC, useFahrenheit);
                        tempStr = t.format("%d") + unitStr;
                    }
                }

                var wxCode = cond.condition;
                if (wxCode instanceof Number) {
                    iconKey = mapWeatherIcon(wxCode);
                }
            }

            // 6시 서브다이얼이 활성화된 경우에만 위치 조회 + 72시간 창 일출/일몰 계산 수행
            var pos = _needSun ? resolveSunLocation(cond) : null;
            if (pos != null) {
                var bestSec = -1;
                var bestMoment = null;
                var bestIsSunrise = false;
                var bestRiseSec = -1;
                var bestRiseMoment = null;
                var bestSetSec = -1;
                var bestSetMoment = null;
                for (var i = 0; i < SUN_DAY_OFFSETS.size(); i++) {
                    var probe = new Time.Moment(nowSec + SUN_DAY_OFFSETS[i]);
                    try {
                        var sr = Weather.getSunrise(pos, probe);
                        if (sr != null) {
                            var srSec = sr.value();
                            if (srSec > nowSec) {
                                if (bestSec < 0 || srSec < bestSec) {
                                    bestSec = srSec;
                                    bestMoment = sr;
                                    bestIsSunrise = true;
                                }
                                if (bestRiseSec < 0 || srSec < bestRiseSec) {
                                    bestRiseSec = srSec;
                                    bestRiseMoment = sr;
                                }
                            }
                        }
                    } catch (srEx) {
                    }
                    try {
                        var ss = Weather.getSunset(pos, probe);
                        if (ss != null) {
                            var ssSec = ss.value();
                            if (ssSec > nowSec) {
                                if (bestSec < 0 || ssSec < bestSec) {
                                    bestSec = ssSec;
                                    bestMoment = ss;
                                    bestIsSunrise = false;
                                }
                                if (bestSetSec < 0 || ssSec < bestSetSec) {
                                    bestSetSec = ssSec;
                                    bestSetMoment = ss;
                                }
                            }
                        }
                    } catch (ssEx) {
                    }
                }

                if (bestMoment != null) {
                    isSunrise = bestIsSunrise;
                    _cachedSunEventSec = bestSec;
                    var st = Gregorian.info(bestMoment, Time.FORMAT_SHORT);
                    var formatted = formatDigitalTime(st.hour, st.min);
                    sunTimeStr = formatted[:time] as String;
                    sunAmPmStr = formatted[:ampm] as String;
                } else {
                    _cachedSunEventSec = -1;
                }
                if (bestRiseMoment != null) {
                    var rt = Gregorian.info(bestRiseMoment, Time.FORMAT_SHORT);
                    var rf = formatDigitalTime(rt.hour, rt.min);
                    var rAp = rf[:ampm] as String;
                    riseTimeStr = (rAp.length() > 0) ? ((rf[:time] as String) + " " + rAp) : (rf[:time] as String);
                }
                if (bestSetMoment != null) {
                    var st2 = Gregorian.info(bestSetMoment, Time.FORMAT_SHORT);
                    var sf2 = formatDigitalTime(st2.hour, st2.min);
                    var sAp = sf2[:ampm] as String;
                    setTimeStr = (sAp.length() > 0) ? ((sf2[:time] as String) + " " + sAp) : (sf2[:time] as String);
                }
            }
        }

        _lastWeatherRefreshSec = nowSec;
        _cachedWeatherReady = true;
        _cachedWeatherDict[:temp]      = tempStr;
        _cachedWeatherDict[:icon]      = iconKey;
        _cachedWeatherDict[:sunTime]   = sunTimeStr;
        _cachedWeatherDict[:sunAmPm]   = sunAmPmStr;
        _cachedWeatherDict[:isSunrise] = isSunrise;
        _cachedWeatherDict[:riseLabel] = "↑ " + riseTimeStr;
        _cachedWeatherDict[:setLabel]  = "↓ " + setTimeStr;
        return _cachedWeatherDict;
    }

    // 현재 실제 위치 조회: Position GPS -> Activity 최근 위치 -> Storage 캐시 -> Weather 관측 위치
    private function resolveSunLocation(cond as Weather.CurrentConditions?) as Position.Location? {
        if (Toybox has :Position) {
            try {
                var pInfo = Position.getInfo();
                if (pInfo != null) {
                    var pPos = pInfo.position;
                    if (pPos != null) {
                        var deg = pPos.toDegrees();
                        if (deg != null && deg.size() >= 2 && isValidLatLon(deg[0], deg[1])) {
                            saveLastLocation(deg[0], deg[1]);
                            return pPos;
                        }
                    }
                }
            } catch (ex) {
            }
        }

        if (Toybox has :Activity) {
            try {
                var aInfo = Activity.getActivityInfo();
                if (aInfo != null) {
                    var aPos = aInfo.currentLocation;
                    if (aPos != null) {
                        var deg = aPos.toDegrees();
                        if (deg != null && deg.size() >= 2 && isValidLatLon(deg[0], deg[1])) {
                            saveLastLocation(deg[0], deg[1]);
                            return aPos;
                        }
                    }
                }
            } catch (ex) {
            }
        }

        var cachedLoc = loadLastLocation();
        if (cachedLoc != null) {
            return cachedLoc;
        }

        if (cond != null) {
            try {
                var wPos = cond.observationLocationPosition;
                if (wPos instanceof Position.Location) {
                    var deg = wPos.toDegrees();
                    if (deg != null && deg.size() >= 2 && isValidLatLon(deg[0], deg[1])) {
                        return wPos;
                    }
                }
            } catch (ex) {
            }
        }
        return null;
    }

    // NaN / (0, 0) / 시뮬레이터 미설정 (180, 180) 안전 필터링
    private function isValidLatLon(lat as Double, lon as Double) as Boolean {
        if (!(lat >= -89.9d && lat <= 89.9d && lon >= -180.0d && lon <= 180.0d)) {
            return false;
        }
        if (lat == 0.0d && lon == 0.0d) {
            return false;
        }
        return true;
    }

    // 개인정보 보호 + 플래시 쓰기 절전: 정밀 GPS 대신 0.1°(~11km) 저정밀 격자만 변경 시에만 저장
    private function saveLastLocation(lat as Double, lon as Double) as Void {
        var coarseLat = Math.round(lat * 10.0d).toDouble() / 10.0d;
        var coarseLon = Math.round(lon * 10.0d).toDouble() / 10.0d;
        if (!isValidLatLon(coarseLat, coarseLon)) {
            return;
        }
        if (_savedCoarseLat != null && _savedCoarseLon != null &&
            _savedCoarseLat == coarseLat && _savedCoarseLon == coarseLon) {
            return;
        }
        _savedCoarseLat = coarseLat;
        _savedCoarseLon = coarseLon;
        _storageLocLoaded = true;
        _cachedStorageLoc = new Position.Location({
            :latitude  => coarseLat,
            :longitude => coarseLon,
            :format    => :degrees
        });
        try {
            Storage.setValue("LastLat", coarseLat);
            Storage.setValue("LastLon", coarseLon);
        } catch (ex) {
        }
    }

    private function loadLastLocation() as Position.Location? {
        if (_storageLocLoaded) {
            return _cachedStorageLoc;
        }
        _storageLocLoaded = true;
        try {
            var lat = Storage.getValue("LastLat");
            var lon = Storage.getValue("LastLon");
            if ((lat instanceof Double || lat instanceof Float) && (lon instanceof Double || lon instanceof Float)) {
                var latD = Math.round(lat.toDouble() * 10.0d).toDouble() / 10.0d;
                var lonD = Math.round(lon.toDouble() * 10.0d).toDouble() / 10.0d;
                if (isValidLatLon(latD, lonD)) {
                    _savedCoarseLat = latD;
                    _savedCoarseLon = lonD;
                    _cachedStorageLoc = new Position.Location({
                        :latitude  => latD,
                        :longitude => lonD,
                        :format    => :degrees
                    });
                    return _cachedStorageLoc;
                }
            }
            if (lat != null || lon != null) {
                // 손상되었거나 유효 범위를 벗어난 스토리지 위치값 즉시 정리
                Storage.deleteValue("LastLat");
                Storage.deleteValue("LastLon");
            }
        } catch (ex) {
        }
        return null;
    }

    private function formatTempValue(tempC as Numeric, useFahrenheit as Boolean) as Number {
        if (useFahrenheit) {
            return ((tempC.toFloat() * 9.0f / 5.0f) + 32.0f).toNumber();
        }
        return tempC.toNumber();
    }

    private function mapWeatherIcon(c as Number) as Symbol {
        if (c == Weather.CONDITION_CLEAR || c == Weather.CONDITION_FAIR) {
            return :sun;
        }
        if (c == Weather.CONDITION_PARTLY_CLOUDY || c == Weather.CONDITION_PARTLY_CLEAR ||
            c == Weather.CONDITION_MOSTLY_CLOUDY || c == Weather.CONDITION_MOSTLY_CLEAR) {
            return :partly;
        }
        if (c == Weather.CONDITION_CLOUDY || c == Weather.CONDITION_FOG ||
            c == Weather.CONDITION_HAZY || c == Weather.CONDITION_MIST || c == Weather.CONDITION_WINDY) {
            return :cloud;
        }
        if (c == Weather.CONDITION_SNOW || c == Weather.CONDITION_LIGHT_SNOW ||
            c == Weather.CONDITION_HEAVY_SNOW || c == Weather.CONDITION_FLURRIES ||
            c == Weather.CONDITION_SLEET || c == Weather.CONDITION_WINTRY_MIX) {
            return :snow;
        }
        if (c == Weather.CONDITION_RAIN || c == Weather.CONDITION_LIGHT_RAIN ||
            c == Weather.CONDITION_HEAVY_RAIN || c == Weather.CONDITION_SHOWERS ||
            c == Weather.CONDITION_LIGHT_SHOWERS || c == Weather.CONDITION_HEAVY_SHOWERS ||
            c == Weather.CONDITION_SCATTERED_SHOWERS || c == Weather.CONDITION_DRIZZLE ||
            c == Weather.CONDITION_THUNDERSTORMS || c == Weather.CONDITION_SCATTERED_THUNDERSTORMS ||
            c == Weather.CONDITION_CHANCE_OF_SHOWERS || c == Weather.CONDITION_CHANCE_OF_RAIN_SNOW) {
            return :rain;
        }
        return :partly;
    }

    // 배터리 잔량 및 스마트폰 연결 상태 (15초 캐싱 + 딕셔너리 재사용)
    function getBatteryInfo() as Dictionary {
        var nowSec = getFrameSec();
        if (_lastBatRefreshSec >= 0 && nowSec >= _lastBatRefreshSec && (nowSec - _lastBatRefreshSec) < 15) {
            return _cachedBatteryDict;
        }
        var pct = _cachedBatteryPct;
        var days = null;
        var stats = System.getSystemStats();
        if (stats != null) {
            if (stats.battery != null) {
                pct = stats.battery.toNumber();
                if (pct < 0) { pct = 0; }
                if (pct > 100) { pct = 100; }
            }
            if ((stats has :batteryInDays) && stats.batteryInDays != null) {
                var bd = stats.batteryInDays.toNumber();
                if (bd >= 0 && bd <= 999) {
                    days = bd;
                }
            }
        }
        var ds = System.getDeviceSettings();
        var connected = (ds != null && (ds has :phoneConnected)) ? ds.phoneConnected : true;
        _cachedBatteryPct = pct;
        _lastBatRefreshSec = nowSec;
        _cachedBatteryDict[:pct]       = pct;
        _cachedBatteryDict[:connected] = connected;
        _cachedBatteryDict[:days]      = days;
        return _cachedBatteryDict;
    }

    // 저배터리 절전 판별 (15% 이하 시 초침 숨김 및 AMOLED 밝은 다이얼 절전 전환)
    function isLowBattery() as Boolean {
        getBatteryInfo();
        return (_cachedBatteryPct <= 15);
    }

    // 8Hz 핫루프용 무할당·즉시 반환 저배터리 판별
    function isLowBatteryFast() as Boolean {
        return (_cachedBatteryPct <= 15);
    }
}
