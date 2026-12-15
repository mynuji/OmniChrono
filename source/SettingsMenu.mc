import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends WatchUi.Menu2 {

    public static const LANG_NAMES = [
        "System", "English", "한국어", "日本語", "中文", "Español", "Deutsch", "Français"
    ];
    public static const ZONE_LABELS = [
        "",
        "GMT+9 (Seoul)",
        "GMT+9 (Tokyo)",
        "GMT+9 (Osaka)",
        "GMT+8 (Taipei)",
        "GMT+8 (Hong Kong)",
        "GMT+8 (Beijing)",
        "GMT+8 (Shanghai)",
        "GMT+8 (Singapore)",
        "GMT+8 (Kuala Lumpur)",
        "GMT+8 (Manila)",
        "GMT+8 (Bali)",
        "GMT+7 (Jakarta)",
        "GMT+7 (Bangkok)",
        "GMT+7 (Hanoi)",
        "GMT+7 (Ho Chi Minh)",
        "GMT+5:30 (Delhi)",
        "GMT+4 (Dubai)",
        "GMT+3 (Doha)",
        "GMT+3 (Istanbul)",
        "GMT+2 (Cairo)",
        "GMT+2 (Johannesburg)",
        "GMT+2 (Athens)",
        "GMT+1 (Berlin)",
        "GMT+1 (Paris)",
        "GMT+1 (Rome)",
        "GMT+1 (Madrid)",
        "GMT+1 (Zurich)",
        "GMT+1 (Prague)",
        "GMT+1 (Vienna)",
        "GMT+1 (Amsterdam)",
        "GMT+0 (London)",
        "GMT+0 (Lisbon)",
        "GMT-3 (Sao Paulo)",
        "GMT-5 (New York)",
        "GMT-5 (Toronto)",
        "GMT-6 (Chicago)",
        "GMT-6 (Mexico City)",
        "GMT-8 (Los Angeles)",
        "GMT-8 (San Francisco)",
        "GMT-8 (Vancouver)",
        "GMT-10 (Honolulu)",
        "GMT+10 (Guam)",
        "GMT+10 (Sydney)",
        "GMT+10 (Melbourne)",
        "GMT+12 (Auckland)"
    ];
    public static const UTC_REGION_LABELS = [
        "Baker Island", "Pago Pago", "Honolulu", "Anchorage", "Los Angeles",
        "Phoenix", "Guatemala City", "Bogota", "Caracas", "Buenos Aires",
        "Fernando de Noronha", "Praia", "Accra", "Algiers", "Cairo",
        "Riyadh", "Dubai", "Karachi", "Dhaka", "Bangkok",
        "Singapore", "Tokyo", "Port Moresby", "Noumea", "Suva",
        "Apia", "Kiritimati"
    ];
    public static const FRAC_ZONE_LABELS = [
        "GMT-3:30 (St. John's)", "GMT+3:30 (Tehran)", "GMT+4:30 (Kabul)", "GMT+5:30 (Delhi)",
        "GMT+5:45 (Kathmandu)", "GMT+6:30 (Yangon)", "GMT+9:30 (Darwin)", "GMT+10:30 (Lord Howe)"
    ];

    function initialize() {
        Menu2.initialize({ :title => "OmniChrono Settings" });

        var showSec = Properties.getValue("ShowSecondHand");
        var showSecBool = true;
        if (showSec instanceof Number) {
            showSecBool = (showSec != 0);
        } else if (showSec instanceof Boolean) {
            showSecBool = showSec;
        }

        // 1~5. 기본 설정
        addItem(new WatchUi.MenuItem("Language", getLanguageName(), :language, null));
        addItem(new WatchUi.MenuItem("Time Format", getTimeFormatName(), :timeFormat, null));
        addItem(new WatchUi.MenuItem("Temperature Unit", getTempUnitName(), :tempUnit, null));
        addItem(new WatchUi.MenuItem("Second Hand Movement", getSecondModeName(), :secondMode, null));
        addItem(new WatchUi.ToggleMenuItem("Show Second Hand", null, :showSeconds, showSecBool, null));

        // 구분줄 — 여행 / 세계 시간
        addItem(new WatchUi.MenuItem("--- World Time ---", null, :divTravel, null));
        addItem(new WatchUi.MenuItem("Dual Time Region", getDualZoneLabel(), :dualZone, null));

        // 구분줄 — 스타일 및 목표
        addItem(new WatchUi.MenuItem("--- Style & Goals ---", null, :divGoals, null));
        addItem(new WatchUi.MenuItem("Accent Color", getColorName(), :accentColor, null));
        addItem(new WatchUi.MenuItem("Weekly Goal (km)", getWeeklyGoalName(), :weeklyGoal, null));
        addItem(new WatchUi.MenuItem("Daily Step Goal", getStepGoalName(), :stepGoal, null));
    }

    private function getDualZoneLabel() as String {
        var v = Properties.getValue("DualZone");
        if (v instanceof Number) {
            return formatZoneMenuLabel(v);
        }
        return "Off";
    }

    public static function formatZoneMenuLabel(zoneId as Number) as String {
        if (zoneId == 0) { return "Off"; }
        if (zoneId >= 1 && zoneId < ZONE_LABELS.size()) {
            return ZONE_LABELS[zoneId];
        }
        if (zoneId >= 101 && zoneId <= 127) {
            var hr = zoneId - 113;
            var regionName = UTC_REGION_LABELS[hr + 12];
            return "GMT" + ((hr >= 0) ? "+" : "") + hr.format("%d") + " (" + regionName + ")";
        }
        if (zoneId >= 130 && zoneId <= 137) { return FRAC_ZONE_LABELS[zoneId - 130]; }
        return "Off";
    }

    private function getLanguageName() as String {
        var v = Properties.getValue("Language");
        if (v instanceof Number && v >= 0 && v < LANG_NAMES.size()) {
            return LANG_NAMES[v];
        }
        return LANG_NAMES[0];
    }

    private function getTimeFormatName() as String {
        var v = Properties.getValue("TimeFormat");
        if (v instanceof Number && v == 1) {
            return "12-Hour (12h)";
        }
        return "24-Hour (24h)";
    }

    private function getTempUnitName() as String {
        var v = Properties.getValue("TempUnit");
        if (v instanceof Number && v == 1) {
            return "Fahrenheit (°F)";
        }
        return "Celsius (°C)";
    }

    private function getWeeklyGoalName() as String {
        var v = Properties.getValue("WeeklyGoalKm");
        if (v instanceof Number && v > 0) {
            return v.format("%d") + " km";
        }
        return "40 km";
    }

    private function getStepGoalName() as String {
        var v = Properties.getValue("StepGoal");
        if (v instanceof Number && v > 0) {
            return v.format("%d");
        }
        return "10000";
    }

    private function getSecondModeName() as String {
        var v = Properties.getValue("SecondMode");
        if (v instanceof Number && v == 0) {
            return "1 sec (Tick)";
        }
        return "Smooth Sweep (8Hz)";
    }

    private function getColorName() as String {
        var c = Properties.getValue("AccentColor");
        if (c instanceof Number) {
            if (c == 0x00BFFF) { return "Cyan"; }
            if (c == 0x00FF66) { return "Neon Green"; }
            if (c == 0xFF3333) { return "Racing Red"; }
        }
        return "Tactical Orange";
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    private const GOALS      = [ 10, 20, 30, 40, 50, 60, 80, 100 ];
    private const STEP_GOALS = [ 5000, 8000, 10000, 12000, 15000, 20000 ];
    private const COLORS     = [ 0xFF6600, 0x00BFFF, 0x00FF66, 0xFF3333 ];
    private const NAMES      = [ "Tactical Orange", "Cyan", "Neon Green", "Racing Red" ];

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    private function safeSetProp(key as String, value as Application.PropertyValueType) as Void {
        try {
            Properties.setValue(key, value);
        } catch (ex) {
        }

        var app = Application.getApp();
        if (app != null && (app has :onSettingsChanged)) {
            app.onSettingsChanged();
        }
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :dualZone) {
            var cur = Properties.getValue("DualZone");
            var next = 1;
            if (cur instanceof Number) {
                if (cur >= 0 && cur < SettingsMenu.ZONE_LABELS.size() - 1) {
                    next = cur + 1;
                } else if (cur == SettingsMenu.ZONE_LABELS.size() - 1) {
                    next = 101; // UTC-12 시작
                } else if (cur >= 101 && cur < 127) {
                    next = cur + 1;
                } else if (cur == 127) {
                    next = 130; // 특수 분 단위 UTC 시작
                } else if (cur >= 130 && cur < 137) {
                    next = cur + 1;
                } else {
                    next = 0; // Off로 순환
                }
            }
            safeSetProp("DualZone", next);
            item.setSubLabel(SettingsMenu.formatZoneMenuLabel(next));
        } else if (id == :language) {
            var cur = Properties.getValue("Language");
            var idx = (cur instanceof Number) ? ((cur + 1) % SettingsMenu.LANG_NAMES.size()) : 1;
            safeSetProp("Language", idx);
            item.setSubLabel(SettingsMenu.LANG_NAMES[idx]);
        } else if (id == :timeFormat) {
            var cur = Properties.getValue("TimeFormat");
            var next = (cur instanceof Number && cur == 0) ? 1 : 0;
            safeSetProp("TimeFormat", next);
            item.setSubLabel((next == 1) ? "12-Hour (12h)" : "24-Hour (24h)");
        } else if (id == :tempUnit) {
            var cur = Properties.getValue("TempUnit");
            var next = (cur instanceof Number && cur == 0) ? 1 : 0;
            safeSetProp("TempUnit", next);
            item.setSubLabel((next == 1) ? "Fahrenheit (°F)" : "Celsius (°C)");
        } else if (id == :weeklyGoal) {
            var cur = Properties.getValue("WeeklyGoalKm");
            var nextIdx = 0;
            if (cur instanceof Number) {
                for (var i = 0; i < GOALS.size(); i++) {
                    if (GOALS[i] > cur) { nextIdx = i; break; }
                }
            }
            safeSetProp("WeeklyGoalKm", GOALS[nextIdx]);
            item.setSubLabel(GOALS[nextIdx].format("%d") + " km");
        } else if (id == :stepGoal) {
            var cur = Properties.getValue("StepGoal");
            var nextIdx = 0;
            if (cur instanceof Number) {
                for (var i = 0; i < STEP_GOALS.size(); i++) {
                    if (STEP_GOALS[i] > cur) { nextIdx = i; break; }
                }
            }
            safeSetProp("StepGoal", STEP_GOALS[nextIdx]);
            item.setSubLabel(STEP_GOALS[nextIdx].format("%d"));
        } else if (id == :secondMode) {
            var cur = Properties.getValue("SecondMode");
            var next = (cur instanceof Number && cur == 0) ? 1 : 0;
            safeSetProp("SecondMode", next);
            item.setSubLabel((next == 1) ? "Smooth Sweep (8Hz)" : "1 sec (Tick)");
        } else if (id == :accentColor) {
            var cur = Properties.getValue("AccentColor");
            var idx = 0;
            if (cur instanceof Number) {
                for (var i = 0; i < COLORS.size(); i++) {
                    if (COLORS[i] == cur) { idx = (i + 1) % COLORS.size(); break; }
                }
            }
            safeSetProp("AccentColor", COLORS[idx]);
            item.setSubLabel(NAMES[idx]);
        } else if (id == :showSeconds && item instanceof WatchUi.ToggleMenuItem) {
            var enabled = item.isEnabled();
            safeSetProp("ShowSecondHand", enabled ? 1 : 0);
            item.setEnabled(enabled);
        }
    }

    function onBack() as Void {
        var app = Application.getApp();
        if (app != null && (app has :onSettingsChanged)) {
            app.onSettingsChanged();
        }
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
