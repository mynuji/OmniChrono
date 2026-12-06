import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Application.Storage;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.Position;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

class DataManager {

    // 언어 코드: 0=System, 1=EN, 2=KO, 3=JA, 4=ZH, 5=ES, 6=DE, 7=FR
    private const BODY_BATT_LABELS = [ "", "BODY BATT", "바디배터리", "ボディ電池", "身体电量", "ENERGIA", "ENERGIE", "ENERGIE" ];

    private const DOW_EN  = [ "", "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" ];
    private const MON_EN  = [ "", "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC" ];
    private const DOW_KO  = [ "", "일",  "월",  "화",  "수",  "목",  "금",  "토" ];
    private const DOW_CJK = [ "", "日",  "月",  "火",  "水",  "木",  "金",  "土" ];
    private const DOW_ES  = [ "", "DOM", "LUN", "MAR", "MIE", "JUE", "VIE", "SAB" ];
    private const MON_ES  = [ "", "ENE", "FEB", "MAR", "ABR", "MAY", "JUN", "JUL", "AGO", "SEP", "OCT", "NOV", "DIC" ];
    private const DOW_DE  = [ "", "SO",  "MO",  "DI",  "MI",  "DO",  "FR",  "SA" ];
    private const MON_DE  = [ "", "JAN", "FEB", "MAR", "APR", "MAI", "JUN", "JUL", "AUG", "SEP", "OKT", "NOV", "DEZ" ];
    private const DOW_FR  = [ "", "DIM", "LUN", "MAR", "MER", "JEU", "VEN", "SAM" ];
    private const MON_FR  = [ "", "JAN", "FEV", "MAR", "AVR", "MAI", "JUN", "JUL", "AOU", "SEP", "OCT", "NOV", "DEC" ];

    // 세계 주요 여행 국가/도시 시간대 테이블 (0=System/Off, 1..45)
    private const ZONE_OFFSET_MIN = [
        0,
        540, 540, 540, 480, 480, 480, 480,
        480, 480, 480, 480, 420, 420, 420, 420, 330,
        240, 180, 180, 120, 120,
        120, 60, 60, 60, 60, 60, 60, 60, 60, 0, 0,
        -180, -300, -300, -360, -360, -480, -480, -480, -600,
        600, 600, 600, 720
    ];
    // DST 규칙: 0=없음, 1=유럽/영국, 2=미국/캐나다, 3=호주(시드니/멜버른), 4=뉴질랜드(오클랜드)
    private const ZONE_DST_RULE = [
        0,
        0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0,
        1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
        0, 2, 2, 2, 0, 2, 2, 2, 0,
        0, 3, 3, 4
    ];
    private const ZONE_CODES_EN = [
        "",
        "SEL", "TYO", "OSA", "TPE", "HKG", "BJS", "SHA",
        "SIN", "KUL", "MNL", "DPS", "JKT", "BKK", "HAN", "SGN", "DEL",
        "DXB", "DOH", "IST", "CAI", "JNB",
        "ATH", "BER", "PAR", "ROM", "MAD", "ZRH", "PRG", "VIE", "AMS", "LON", "LIS",
        "SAO", "NYC", "YYZ", "CHI", "MEX", "LAX", "SFO", "YVR", "HNL",
        "GUM", "SYD", "MEL", "AKL"
    ];
    private const ZONE_CODES_KO = [
        "",
        "서울", "도쿄", "오사카", "타이베이", "홍콩", "베이징", "상하이",
        "싱가포르", "쿠알라", "마닐라", "발리", "자카르타", "방콕", "하노이", "호치민", "델리",
        "두바이", "도하", "이스탄불", "카이로", "요하네스",
        "아테네", "베를린", "파리", "로마", "마드리드", "취리히", "프라하", "빈", "암스텔", "런던", "리스본",
        "상파울루", "뉴욕", "토론토", "시카고", "멕시코", "LA", "샌프란", "밴쿠버", "하와이",
        "괌", "시드니", "멜버른", "오클랜드"
    ];
    // 30분/45분 단위 특수 UTC 오프셋 (zoneId 130..137)
    private const FRAC_UTC_MIN    = [ -210, 210, 270, 330, 345, 390, 570, 630 ];
    private const FRAC_UTC_LABELS = [ "UTC-3:30", "UTC+3:30", "UTC+4:30", "UTC+5:30", "UTC+5:45", "UTC+6:30", "UTC+9:30", "UTC+10:30" ];

    // 사용자 설정 캐시
    private var _languagePref as Number = 0; // 0=System
    private var _timeFormat as Number = 0;   // 0=24h, 1=12h
    private var _tempUnit as Number = 0;     // 0=Celsius, 1=Fahrenheit

    // Complications 캐시 값
    public var recoveryHours as Number? = null;
    public var weeklyRunKm as Float = 0.0f;
    public var vo2Max as Number? = null;
    private var _compBodyBattery as Number? = null;

    // 고주파 갱신 시 센서/날씨 반복 조회 방지용 캐시 (60초 주기)
    private var _lastHrRefreshSec as Number = -1;
    private var _lastWeatherRefreshSec as Number = -1;
    private var _cachedSunEventSec as Number = -1;
    private var _cachedHrHistory as Array<Number> = [] as Array<Number>;
    private var _cachedWeather as Dictionary? = null;

    function initialize() {
        subscribeComplications();
    }

    function configure(languagePref as Number, timeFormat as Number, tempUnit as Number) as Void {
        if (_languagePref != languagePref || _timeFormat != timeFormat || _tempUnit != tempUnit) {
            _languagePref = languagePref;
            _timeFormat = timeFormat;
            _tempUnit = tempUnit;
            _cachedWeather = null;
            _lastWeatherRefreshSec = -1;
            _cachedSunEventSec = -1;
        }
    }

    // 실제 표시 언어 코드 반환 (1..7)
    function resolveLanguage() as Number {
        if (_languagePref >= 1 && _languagePref <= 7) {
            return _languagePref;
        }
        var ds = System.getDeviceSettings();
        if (ds has :systemLanguage) {
            var sl = ds.systemLanguage;
            if (sl == System.LANGUAGE_KOR) { return 2; }
            if (sl == System.LANGUAGE_JPN) { return 3; }
            if (sl == System.LANGUAGE_CHS || sl == System.LANGUAGE_CHT) { return 4; }
            if (sl == System.LANGUAGE_SPA) { return 5; }
            if (sl == System.LANGUAGE_DEU) { return 6; }
            if (sl == System.LANGUAGE_FRE) { return 7; }
        }
        return 1;
    }

    // 12시 날짜 문자열 (한글: "12.6  일", 영문: "SUN 06 DEC" 등)
    function formatDateString(now as Gregorian.Info) as String {
        var dow = (now.day_of_week instanceof Number) ? (now.day_of_week as Number) : 1;
        var mon = (now.month instanceof Number) ? (now.month as Number) : 1;
        if (dow < 1 || dow > 7) { dow = 1; }
        if (mon < 1 || mon > 12) { mon = 1; }

        var lang = resolveLanguage();
        if (lang == 2) {
            return mon.format("%d") + "." + now.day.format("%d") + "  " + DOW_KO[dow];
        }
        if (lang == 3 || lang == 4) {
            return mon.format("%d") + "." + now.day.format("%d") + "  " + DOW_CJK[dow];
        }
        if (lang == 5) {
            return DOW_ES[dow] + " " + now.day.format("%02d") + " " + MON_ES[mon];
        }
        if (lang == 6) {
            return DOW_DE[dow] + " " + now.day.format("%02d") + " " + MON_DE[mon];
        }
        if (lang == 7) {
            return DOW_FR[dow] + " " + now.day.format("%02d") + " " + MON_FR[mon];
        }
        return DOW_EN[dow] + " " + now.day.format("%02d") + " " + MON_EN[mon];
    }

    // 9시 서브다이얼 바디 배터리 라벨
    function getBodyBattLabel() as String {
        return BODY_BATT_LABELS[resolveLanguage()];
    }

    // 9시 서브다이얼 회복 시간 문자열 ("회복 5h" 등)
    function getRecoveryLabel() as String {
        var lang = resolveLanguage();
        var rec = recoveryHours;
        if (lang == 2) {
            return (rec != null) ? ("회복 " + rec.format("%d") + "h") : "회복 --";
        }
        if (lang == 3) {
            return (rec != null) ? ("回復 " + rec.format("%d") + "h") : "回復 --";
        }
        if (lang == 4) {
            return (rec != null) ? ("恢复 " + rec.format("%d") + "h") : "恢复 --";
        }
        if (lang == 5 || lang == 7) {
            return (rec != null) ? (rec.format("%d") + "h RECUP") : "--h RECUP";
        }
        if (lang == 6) {
            return (rec != null) ? (rec.format("%d") + "h ERHOL") : "--h ERHOL";
        }
        return (rec != null) ? (rec.format("%d") + "h REC") : "--h REC";
    }

    // 12시간 / 24시간제 디지털 시간 포맷터
    function formatDigitalTime(hour24 as Number, min as Number) as Dictionary {
        if (_timeFormat == 1) {
            var isPm = (hour24 >= 12);
            var h12 = hour24 % 12;
            if (h12 == 0) { h12 = 12; }
            return {
                :time => h12.format("%d") + ":" + min.format("%02d"),
                :ampm => isPm ? "PM" : "AM"
            };
        }
        return {
            :time => hour24.format("%02d") + ":" + min.format("%02d"),
            :ampm => ""
        };
    }

    // 선택한 듀얼 타임 지역(1..45=세계 주요 도시, 101..127=UTC-12..+14, 130..137=분단위 UTC)의 현지 시각 반환
    function getZoneGregorian(zoneId as Number) as Gregorian.Info {
        return getZoneGregorianForMoment(zoneId, Time.now());
    }

    function getZoneGregorianForMoment(zoneId as Number, moment as Time.Moment) as Gregorian.Info {
        // 1..45: 주요 세계 도시 (현지 표준시 기준 서머타임 자동 반영)
        if (zoneId >= 1 && zoneId < ZONE_OFFSET_MIN.size()) {
            var baseOffsetSec = ZONE_OFFSET_MIN[zoneId] * 60;
            var stdLocal = Gregorian.utcInfo(new Time.Moment(moment.value() + baseOffsetSec), Time.FORMAT_SHORT);
            var offsetSec = baseOffsetSec + computeDstOffsetSec(ZONE_DST_RULE[zoneId], stdLocal);
            var shifted = new Time.Moment(moment.value() + offsetSec);
            return Gregorian.utcInfo(shifted, Time.FORMAT_SHORT);
        }
        // 101..127: 전 세계 정수 UTC 오프셋 (101=UTC-12, 113=UTC+0, 127=UTC+14)
        if (zoneId >= 101 && zoneId <= 127) {
            var offsetHr = zoneId - 113;
            var shifted = new Time.Moment(moment.value() + (offsetHr * 3600));
            return Gregorian.utcInfo(shifted, Time.FORMAT_SHORT);
        }
        // 130..137: 특수 분 단위 UTC 오프셋 (UTC-3:30, +3:30, +4:30, +5:30, +5:45, +6:30, +9:30, +10:30)
        if (zoneId >= 130 && zoneId < (130 + FRAC_UTC_MIN.size())) {
            var offsetSec = FRAC_UTC_MIN[zoneId - 130] * 60;
            var shifted = new Time.Moment(moment.value() + offsetSec);
            return Gregorian.utcInfo(shifted, Time.FORMAT_SHORT);
        }
        return Gregorian.info(moment, Time.FORMAT_SHORT);
    }

    // 7:30 듀얼 타임 지역 표시명 (한글 도시명 / 영문 코드 / UTC±N)
    function getZoneShortName(zoneId as Number) as String {
        if (zoneId >= 1 && zoneId < ZONE_CODES_EN.size()) {
            if (resolveLanguage() == 2) {
                return ZONE_CODES_KO[zoneId];
            }
            return ZONE_CODES_EN[zoneId];
        }
        if (zoneId >= 101 && zoneId <= 127) {
            var offsetHr = zoneId - 113;
            return "UTC" + ((offsetHr >= 0) ? "+" : "") + offsetHr.format("%d");
        }
        if (zoneId >= 130 && zoneId < (130 + FRAC_UTC_LABELS.size())) {
            return FRAC_UTC_LABELS[zoneId - 130];
        }
        return "";
    }

    private function computeDstOffsetSec(rule as Number, localStd as Gregorian.Info) as Number {
        if (rule == 0) {
            return 0;
        }
        var mon = (localStd.month instanceof Number) ? (localStd.month as Number) : 1;
        var day = localStd.day;
        var dow = (localStd.day_of_week instanceof Number) ? (localStd.day_of_week as Number) : 1;
        var hr  = localStd.hour;
        var prevSun = day - (dow - 1);

        if (rule == 1) {
            // EU / UK: 3월 마지막 일요일 01:00 ~ 10월 마지막 일요일 01:00
            if (mon > 3 && mon < 10) { return 3600; }
            if (mon == 3 && (prevSun > 25 || (prevSun == 25 && (dow > 1 || hr >= 1)))) { return 3600; }
            if (mon == 10 && (prevSun < 25 || (prevSun == 25 && dow == 1 && hr < 1))) { return 3600; }
        } else if (rule == 2) {
            // US / Canada: 3월 둘째 일요일 02:00 ~ 11월 첫째 일요일 02:00
            if (mon > 3 && mon < 11) { return 3600; }
            if (mon == 3 && (prevSun > 8 || (prevSun == 8 && (dow > 1 || hr >= 2)))) { return 3600; }
            if (mon == 11 && (prevSun < 1 || (prevSun == 1 && dow == 1 && hr < 2))) { return 3600; }
        } else if (rule == 3) {
            // Australia (Sydney/Melbourne): 10월 첫째 일요일 02:00 ~ 4월 첫째 일요일 02:00
            if (mon > 10 || mon < 4) { return 3600; }
            if (mon == 10 && (prevSun > 1 || (prevSun == 1 && (dow > 1 || hr >= 2)))) { return 3600; }
            if (mon == 4 && (prevSun < 1 || (prevSun == 1 && dow == 1 && hr < 2))) { return 3600; }
        } else if (rule == 4) {
            // New Zealand (Auckland): 9월 마지막 일요일 02:00 ~ 4월 첫째 일요일 02:00
            if (mon > 9 || mon < 4) { return 3600; }
            if (mon == 9 && (prevSun > 24 || (prevSun == 24 && (dow > 1 || hr >= 2)))) { return 3600; }
            if (mon == 4 && (prevSun < 1 || (prevSun == 1 && dow == 1 && hr < 2))) { return 3600; }
        }
        return 0;
    }

    private function subscribeComplications() as Void {
        if (!(Toybox has :Complications)) {
            return;
        }
        try {
            Complications.registerComplicationChangeCallback(method(:onComplicationUpdated));

            var ids = [
                Complications.COMPLICATION_TYPE_RECOVERY_TIME,
                Complications.COMPLICATION_TYPE_WEEKLY_RUN_DISTANCE,
                Complications.COMPLICATION_TYPE_VO2MAX_RUN,
                Complications.COMPLICATION_TYPE_BODY_BATTERY
            ] as Array<Complications.Type>;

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
                    recoveryHours = (val.toNumber() / 60);
                }
            } else if (type == Complications.COMPLICATION_TYPE_WEEKLY_RUN_DISTANCE) {
                if (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double) {
                    weeklyRunKm = val.toFloat() / 1000.0f;
                }
            } else if (type == Complications.COMPLICATION_TYPE_VO2MAX_RUN) {
                if (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double) {
                    vo2Max = val.toNumber();
                }
            } else if (type == Complications.COMPLICATION_TYPE_BODY_BATTERY) {
                if (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double) {
                    _compBodyBattery = val.toNumber();
                }
            }
        } catch (ex) {
        }
    }

    // 바디 배터리 (0~100)
    function getBodyBattery() as Number? {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
            try {
                var iter = SensorHistory.getBodyBatteryHistory({ :period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST });
                if (iter != null) {
                    var sample = iter.next();
                    if (sample != null) {
                        var d = sample.data;
                        if (d != null) {
                            return d.toNumber();
                        }
                    }
                }
            } catch (ex) {
            }
        }
        return _compBodyBattery;
    }

    // 현재 심박수
    function getCurrentHeartRate() as Number? {
        var info = ActivityMonitor.getInfo();
        if (info has :currentHeartRate) {
            var curHr = info.currentHeartRate;
            if (curHr instanceof Number) {
                return curHr;
            }
        }
        try {
            var hrIter = ActivityMonitor.getHeartRateHistory(1, true);
            if (hrIter != null) {
                var sample = hrIter.next();
                if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                    return sample.heartRate;
                }
            }
        } catch (ex) {
        }
        return null;
    }

    // 최근 심박수 이력 (3시 서브다이얼 그래프용, 60초 캐싱 — 시계 역행 시 즉시 갱신)
    function getHeartRateHistoryPoints(maxPoints as Number) as Array<Number> {
        var nowSec = Time.now().value();
        if (_lastHrRefreshSec >= 0 && nowSec >= _lastHrRefreshSec && (nowSec - _lastHrRefreshSec) < 60 && _cachedHrHistory.size() > 0) {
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
                            points.add(d.toNumber());
                        }
                        sample = iter.next();
                    }
                }
            } catch (ex) {
            }
        }
        _lastHrRefreshSec = nowSec;
        _cachedHrHistory = points;
        return points;
    }

    // 걸음 수 및 목표
    function getStepsInfo() as Dictionary {
        var info = ActivityMonitor.getInfo();
        var s = info.steps;
        var g = info.stepGoal;
        return {
            :steps => (s != null) ? s : 0,
            :goal  => (g != null && g > 0) ? g : 10000
        };
    }

    // 기본 날씨 요약 (기온, 아이콘 키, 다가오는 일출/일몰 자동 전환 + 12/24시간제 적용)
    function getWeatherSummary() as Dictionary {
        var nowMoment = Time.now();
        var nowSec = nowMoment.value();
        var cached = _cachedWeather;
        var sunStillFuture = (_cachedSunEventSec < 0 || nowSec < _cachedSunEventSec);
        if (cached != null && _lastWeatherRefreshSec >= 0 && nowSec >= _lastWeatherRefreshSec && (nowSec - _lastWeatherRefreshSec) < 60 && sunStillFuture) {
            return cached;
        }

        var useFahrenheit = (_tempUnit == 1);
        var unitStr = useFahrenheit ? "°F" : "°C";

        var tempStr = "--" + unitStr;
        var iconKey = :partly;
        var sunTimeStr = "--:--";
        var sunAmPmStr = "";
        var isSunrise = false;

        if (Toybox has :Weather) {
            var cond = Weather.getCurrentConditions();
            if (cond != null) {
                var rawTemp = cond.temperature;
                if (rawTemp != null) {
                    var t = formatTempValue(rawTemp, useFahrenheit);
                    tempStr = t.format("%d") + unitStr;
                }

                var wxCode = cond.condition;
                if (wxCode != null) {
                    iconKey = mapWeatherIcon(wxCode as Number);
                }
            }

            // 72시간 창(-1일, 0일, +1일)에서 현재 시각 이후 가장 가까운 일출/일몰 선택 (UTC 날짜 경계 버그 원천 차단)
            var pos = resolveSunLocation(cond);
            if (pos != null) {
                var bestSec = -1;
                var bestMoment = null;
                var bestIsSunrise = false;
                var dayOffsets = [ -Gregorian.SECONDS_PER_DAY, 0, Gregorian.SECONDS_PER_DAY ];

                for (var i = 0; i < dayOffsets.size(); i++) {
                    var probe = new Time.Moment(nowSec + dayOffsets[i]);
                    var sr = Weather.getSunrise(pos, probe);
                    if (sr != null) {
                        var srSec = sr.value();
                        if (srSec > nowSec && (bestSec < 0 || srSec < bestSec)) {
                            bestSec = srSec;
                            bestMoment = sr;
                            bestIsSunrise = true;
                        }
                    }
                    var ss = Weather.getSunset(pos, probe);
                    if (ss != null) {
                        var ssSec = ss.value();
                        if (ssSec > nowSec && (bestSec < 0 || ssSec < bestSec)) {
                            bestSec = ssSec;
                            bestMoment = ss;
                            bestIsSunrise = false;
                        }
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
            }
        }

        _lastWeatherRefreshSec = nowSec;
        var summary = {
            :temp      => tempStr,
            :icon      => iconKey,
            :sunTime   => sunTimeStr,
            :sunAmPm   => sunAmPmStr,
            :isSunrise => isSunrise
        };
        _cachedWeather = summary;
        return summary;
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
                        if (isValidLatLon(deg[0], deg[1])) {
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
                        if (isValidLatLon(deg[0], deg[1])) {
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
            var wPos = cond.observationLocationPosition;
            if (wPos != null) {
                var deg = (wPos as Position.Location).toDegrees();
                if (isValidLatLon(deg[0], deg[1])) {
                    return wPos as Position.Location;
                }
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

    private function saveLastLocation(lat as Double, lon as Double) as Void {
        try {
            Storage.setValue("LastLat", lat);
            Storage.setValue("LastLon", lon);
        } catch (ex) {
        }
    }

    private function loadLastLocation() as Position.Location? {
        try {
            var lat = Storage.getValue("LastLat");
            var lon = Storage.getValue("LastLon");
            if ((lat instanceof Double || lat instanceof Float) && (lon instanceof Double || lon instanceof Float)) {
                var latD = lat.toDouble();
                var lonD = lon.toDouble();
                if (isValidLatLon(latD, lonD)) {
                    return new Position.Location({
                        :latitude  => latD,
                        :longitude => lonD,
                        :format    => :degrees
                    });
                }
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

    // 배터리 잔량 및 스마트폰 연결 상태
    function getBatteryInfo() as Dictionary {
        var stats = System.getSystemStats();
        var pct = stats.battery.toNumber();
        var connected = System.getDeviceSettings().phoneConnected;
        return {
            :pct       => pct,
            :connected => connected
        };
    }
}
