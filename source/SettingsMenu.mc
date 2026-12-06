import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends WatchUi.Menu2 {

    public static const LANG_NAMES = [
        "System", "English", "한국어", "日本語", "中文", "Español", "Deutsch", "Français"
    ];
    public static const BRAND_PRESETS = [
        "", "GARMIN", "ROLEX", "SEIKO", "OMEGA", "TUDOR"
    ];
    public static const ZONE_LABELS = [
        "System / Off",
        "Seoul (UTC+9)",
        "Tokyo (UTC+9)",
        "Osaka (UTC+9)",
        "Taipei (UTC+8)",
        "Hong Kong (UTC+8)",
        "Beijing (UTC+8)",
        "Shanghai (UTC+8)",
        "Singapore (UTC+8)",
        "Kuala Lumpur (UTC+8)",
        "Manila (UTC+8)",
        "Bali (UTC+8)",
        "Jakarta (UTC+7)",
        "Bangkok (UTC+7)",
        "Hanoi (UTC+7)",
        "Ho Chi Minh (UTC+7)",
        "Delhi (UTC+5:30)",
        "Dubai (UTC+4)",
        "Doha (UTC+3)",
        "Istanbul (UTC+3)",
        "Cairo (UTC+2)",
        "Johannesburg (UTC+2)",
        "Athens (UTC+2)",
        "Berlin (UTC+1)",
        "Paris (UTC+1)",
        "Rome (UTC+1)",
        "Madrid (UTC+1)",
        "Zurich (UTC+1)",
        "Prague (UTC+1)",
        "Vienna (UTC+1)",
        "Amsterdam (UTC+1)",
        "London (UTC+0)",
        "Lisbon (UTC+0)",
        "Sao Paulo (UTC-3)",
        "New York (UTC-5)",
        "Toronto (UTC-5)",
        "Chicago (UTC-6)",
        "Mexico City (UTC-6)",
        "LA (UTC-8)",
        "San Francisco (UTC-8)",
        "Vancouver (UTC-8)",
        "Hawaii (UTC-10)",
        "Guam/Saipan (UTC+10)",
        "Sydney (UTC+10)",
        "Melbourne (UTC+10)",
        "Auckland (UTC+12)"
    ];

    function initialize() {
        Menu2.initialize({ :title => "Chrono Settings" });

        var showSec = Properties.getValue("ShowSecondHand");
        var showSecBool = true;
        if (showSec instanceof Number) {
            showSecBool = (showSec != 0);
        } else if (showSec instanceof Boolean) {
            showSecBool = showSec;
        }

        // 1~6. 기본 설정
        addItem(new WatchUi.MenuItem("Language", getLanguageName(), :language, null));
        addItem(new WatchUi.MenuItem("Time Format", getTimeFormatName(), :timeFormat, null));
        addItem(new WatchUi.MenuItem("Temperature Unit", getTempUnitName(), :tempUnit, null));
        addItem(new WatchUi.MenuItem("Second Hand Movement", getSecondModeName(), :secondMode, null));
        addItem(new WatchUi.ToggleMenuItem("Show Second Hand", null, :showSeconds, showSecBool, null));
        addItem(new WatchUi.MenuItem("Watch Brand / Text", getBrandLabel(), :brandText, null));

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
            return "UTC" + ((hr >= 0) ? "+" : "") + hr.format("%d");
        }
        if (zoneId == 130) { return "UTC-3:30"; }
        if (zoneId == 131) { return "UTC+3:30"; }
        if (zoneId == 132) { return "UTC+4:30"; }
        if (zoneId == 133) { return "UTC+5:30"; }
        if (zoneId == 134) { return "UTC+5:45"; }
        if (zoneId == 135) { return "UTC+6:30"; }
        if (zoneId == 136) { return "UTC+9:30"; }
        if (zoneId == 137) { return "UTC+10:30"; }
        return "Off";
    }

    private function getBrandLabel() as String {
        var v = Properties.getValue("BrandText");
        if (v instanceof String) {
            var hasNonSpace = false;
            for (var i = 0; i < v.length(); i++) {
                var ch = v.substring(i, i + 1);
                if (ch != null && !ch.equals(" ") && !ch.equals("\t") && !ch.equals("\n") && !ch.equals("\r")) {
                    hasNonSpace = true;
                    break;
                }
            }
            if (hasNonSpace) { return v; }
        }
        return "(None)";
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
            Properties.setValue("DualZone", next);
            item.setSubLabel(SettingsMenu.formatZoneMenuLabel(next));
        } else if (id == :brandText) {
            var cur = Properties.getValue("BrandText");
            var curStr = (cur instanceof String) ? cur.toUpper() : "";
            var nextIdx = 1;
            for (var i = 0; i < SettingsMenu.BRAND_PRESETS.size(); i++) {
                if (SettingsMenu.BRAND_PRESETS[i].equals(curStr)) {
                    nextIdx = (i + 1) % SettingsMenu.BRAND_PRESETS.size();
                    break;
                }
            }
            var nextBrand = SettingsMenu.BRAND_PRESETS[nextIdx];
            Properties.setValue("BrandText", nextBrand);
            item.setSubLabel((nextBrand.length() == 0) ? "(None)" : nextBrand);
        } else if (id == :language) {
            var cur = Properties.getValue("Language");
            var idx = (cur instanceof Number) ? ((cur + 1) % SettingsMenu.LANG_NAMES.size()) : 1;
            Properties.setValue("Language", idx);
            item.setSubLabel(SettingsMenu.LANG_NAMES[idx]);
        } else if (id == :timeFormat) {
            var cur = Properties.getValue("TimeFormat");
            var next = (cur instanceof Number && cur == 0) ? 1 : 0;
            Properties.setValue("TimeFormat", next);
            item.setSubLabel((next == 1) ? "12-Hour (12h)" : "24-Hour (24h)");
        } else if (id == :tempUnit) {
            var cur = Properties.getValue("TempUnit");
            var next = (cur instanceof Number && cur == 0) ? 1 : 0;
            Properties.setValue("TempUnit", next);
            item.setSubLabel((next == 1) ? "Fahrenheit (°F)" : "Celsius (°C)");
        } else if (id == :weeklyGoal) {
            var cur = Properties.getValue("WeeklyGoalKm");
            var nextIdx = 0;
            if (cur instanceof Number) {
                for (var i = 0; i < GOALS.size(); i++) {
                    if (GOALS[i] > cur) { nextIdx = i; break; }
                }
            }
            Properties.setValue("WeeklyGoalKm", GOALS[nextIdx]);
            item.setSubLabel(GOALS[nextIdx].format("%d") + " km");
        } else if (id == :stepGoal) {
            var cur = Properties.getValue("StepGoal");
            var nextIdx = 0;
            if (cur instanceof Number) {
                for (var i = 0; i < STEP_GOALS.size(); i++) {
                    if (STEP_GOALS[i] > cur) { nextIdx = i; break; }
                }
            }
            Properties.setValue("StepGoal", STEP_GOALS[nextIdx]);
            item.setSubLabel(STEP_GOALS[nextIdx].format("%d"));
        } else if (id == :secondMode) {
            var cur = Properties.getValue("SecondMode");
            var next = (cur instanceof Number && cur == 0) ? 1 : 0;
            Properties.setValue("SecondMode", next);
            item.setSubLabel((next == 1) ? "Smooth Sweep (8Hz)" : "1 sec (Tick)");
        } else if (id == :accentColor) {
            var cur = Properties.getValue("AccentColor");
            var idx = 0;
            if (cur instanceof Number) {
                for (var i = 0; i < COLORS.size(); i++) {
                    if (COLORS[i] == cur) { idx = (i + 1) % COLORS.size(); break; }
                }
            }
            Properties.setValue("AccentColor", COLORS[idx]);
            item.setSubLabel(NAMES[idx]);
        } else if (id == :showSeconds && item instanceof WatchUi.ToggleMenuItem) {
            Properties.setValue("ShowSecondHand", item.isEnabled() ? 1 : 0);
        }
    }

    function onBack() as Void {
        Application.getApp().onSettingsChanged();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
