import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends WatchUi.Menu2 {

    private static const LAST_MENU_STORAGE_KEY = "SettingsLastMenu";
    private static const LEGACY_CYAN_COLOR = 48895; // 0x00BEFF (이전 settings.xml 오타 호환)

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
    // settings.xml과 동일한 UTC 오프셋 순열
    public static const DUAL_ZONE_UTC_IDS = [
        101, 102, 103, 104, 105, 106, 107, 108, 109, 130,
        110, 111, 112, 113, 114, 115, 116, 131, 117, 132,
        118, 133, 134, 119, 135, 120, 121, 122, 136, 123,
        137, 124, 125, 126, 127
    ];
    public static const ACCENT_COLORS = [
        0xFF6600, 0x00BFFF, 0x00FF66, 0xFF3333
    ];
    public static const ACCENT_COLOR_NAMES = [
        "Tactical Orange", "Cyan", "Neon Green", "Racing Red"
    ];
    public static const WEEKLY_GOALS = [
        10, 20, 30, 40, 50, 60, 80, 100
    ];
    public static const STEP_GOALS = [
        5000, 8000, 10000, 12000, 15000, 20000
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

        // 마지막으로 선택했던 설정 항목으로 포커스 복원
        var lastId = loadLastMenuId();
        if (lastId != null) {
            var focusIdx = findItemById(lastId);
            if (focusIdx >= 0) {
                setFocus(focusIdx);
            }
        }
    }

    public static function saveProperty(key as String, value as Properties.ValueType) as Boolean {
        var saved = false;
        try {
            Properties.setValue(key, value);
            saved = true;
        } catch (ex) {
        }

        if (saved) {
            var app = Application.getApp();
            if (app != null && (app has :onSettingsChanged)) {
                app.onSettingsChanged();
            }
        }
        return saved;
    }

    public static function saveLastMenuId(id as Object?) as Void {
        var keyStr = menuIdToKey(id);
        if (keyStr == null) {
            return;
        }
        try {
            Storage.setValue(LAST_MENU_STORAGE_KEY, keyStr);
        } catch (ex) {
        }
    }

    private static function loadLastMenuId() as Symbol? {
        try {
            var raw = Storage.getValue(LAST_MENU_STORAGE_KEY);
            if (raw instanceof String) {
                return keyToMenuId(raw);
            }
        } catch (ex) {
        }
        return null;
    }

    private static function menuIdToKey(id as Object?) as String? {
        if (id == :language) { return "language"; }
        if (id == :timeFormat) { return "timeFormat"; }
        if (id == :tempUnit) { return "tempUnit"; }
        if (id == :secondMode) { return "secondMode"; }
        if (id == :showSeconds) { return "showSeconds"; }
        if (id == :dualZone) { return "dualZone"; }
        if (id == :accentColor) { return "accentColor"; }
        if (id == :weeklyGoal) { return "weeklyGoal"; }
        if (id == :stepGoal) { return "stepGoal"; }
        return null;
    }

    private static function keyToMenuId(key as String) as Symbol? {
        if (key.equals("language")) { return :language; }
        if (key.equals("timeFormat")) { return :timeFormat; }
        if (key.equals("tempUnit")) { return :tempUnit; }
        if (key.equals("secondMode")) { return :secondMode; }
        if (key.equals("showSeconds")) { return :showSeconds; }
        if (key.equals("dualZone")) { return :dualZone; }
        if (key.equals("accentColor")) { return :accentColor; }
        if (key.equals("weeklyGoal")) { return :weeklyGoal; }
        if (key.equals("stepGoal")) { return :stepGoal; }
        return null;
    }

    public static function normalizeDualZone(v as Object?) as Number {
        if (v instanceof Number) {
            if (v == 0 || (v >= 1 && v < ZONE_LABELS.size()) || (v >= 101 && v <= 127) || (v >= 130 && v <= 137)) {
                return v;
            }
        }
        return 0;
    }

    public static function normalizeAccentColor(c as Object?) as Number {
        if (c instanceof Number) {
            if (c == 0x00BFFF || c == LEGACY_CYAN_COLOR) { return 0x00BFFF; }
            if (c == 0x00FF66) { return 0x00FF66; }
            if (c == 0xFF3333) { return 0xFF3333; }
        }
        return 0xFF6600;
    }

    private function getDualZoneLabel() as String {
        return formatZoneMenuLabel(normalizeDualZone(Properties.getValue("DualZone")));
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
        var c = normalizeAccentColor(Properties.getValue("AccentColor"));
        for (var i = 0; i < ACCENT_COLORS.size(); i++) {
            if (ACCENT_COLORS[i] == c) {
                return ACCENT_COLOR_NAMES[i];
            }
        }
        return ACCENT_COLOR_NAMES[0];
    }
}

class SettingOptionMenu extends WatchUi.Menu2 {

    private var _count as Number = 0;
    private var _focusIdx as Number = 0;

    function initialize(title as String) {
        Menu2.initialize({ :title => title });
    }

    function addOption(label as String, value as Number, selectedValue as Number) as Void {
        var isSelected = (value == selectedValue);
        if (isSelected) {
            _focusIdx = _count;
        }
        addItem(new WatchUi.MenuItem(label, isSelected ? "Selected" : null, value, null));
        _count += 1;
    }

    function applyFocus() as Void {
        if (_count > 0) {
            setFocus(_focusIdx);
        }
    }
}

class SettingOptionDelegate extends WatchUi.Menu2InputDelegate {

    private var _propKey as String;
    private var _parentItem as WatchUi.MenuItem;

    function initialize(propKey as String, parentItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _propKey = propKey;
        _parentItem = parentItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id instanceof Number) {
            if (SettingsMenu.saveProperty(_propKey, id)) {
                _parentItem.setSubLabel(item.getLabel());
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :divTravel || id == :divGoals) {
            return;
        }

        SettingsMenu.saveLastMenuId(id);

        if (id == :language) {
            var raw = Properties.getValue("Language");
            var cur = (raw instanceof Number && raw >= 0 && raw < SettingsMenu.LANG_NAMES.size()) ? raw : 0;
            var sub = new SettingOptionMenu("Language");
            for (var i = 0; i < SettingsMenu.LANG_NAMES.size(); i++) {
                sub.addOption(SettingsMenu.LANG_NAMES[i], i, cur);
            }
            pushSubMenu(sub, "Language", item);
        } else if (id == :timeFormat) {
            var raw = Properties.getValue("TimeFormat");
            var cur = (raw instanceof Number && raw == 1) ? 1 : 0;
            var sub = new SettingOptionMenu("Time Format");
            sub.addOption("24-Hour (24h)", 0, cur);
            sub.addOption("12-Hour (12h)", 1, cur);
            pushSubMenu(sub, "TimeFormat", item);
        } else if (id == :tempUnit) {
            var raw = Properties.getValue("TempUnit");
            var cur = (raw instanceof Number && raw == 1) ? 1 : 0;
            var sub = new SettingOptionMenu("Temperature Unit");
            sub.addOption("Celsius (°C)", 0, cur);
            sub.addOption("Fahrenheit (°F)", 1, cur);
            pushSubMenu(sub, "TempUnit", item);
        } else if (id == :secondMode) {
            var raw = Properties.getValue("SecondMode");
            var cur = (raw instanceof Number && raw == 0) ? 0 : 1;
            var sub = new SettingOptionMenu("Second Hand Movement");
            sub.addOption("1 sec (Tick)", 0, cur);
            sub.addOption("Smooth Sweep (8Hz)", 1, cur);
            pushSubMenu(sub, "SecondMode", item);
        } else if (id == :showSeconds && item instanceof WatchUi.ToggleMenuItem) {
            var enabled = item.isEnabled();
            SettingsMenu.saveProperty("ShowSecondHand", enabled ? 1 : 0);
        } else if (id == :dualZone) {
            var cur = SettingsMenu.normalizeDualZone(Properties.getValue("DualZone"));
            var sub = new SettingOptionMenu("Dual Time Region");
            sub.addOption("Off", 0, cur);
            for (var i = 1; i < SettingsMenu.ZONE_LABELS.size(); i++) {
                sub.addOption(SettingsMenu.ZONE_LABELS[i], i, cur);
            }
            for (var j = 0; j < SettingsMenu.DUAL_ZONE_UTC_IDS.size(); j++) {
                var zoneId = SettingsMenu.DUAL_ZONE_UTC_IDS[j];
                sub.addOption(SettingsMenu.formatZoneMenuLabel(zoneId), zoneId, cur);
            }
            pushSubMenu(sub, "DualZone", item);
        } else if (id == :accentColor) {
            var cur = SettingsMenu.normalizeAccentColor(Properties.getValue("AccentColor"));
            var sub = new SettingOptionMenu("Accent Color");
            for (var i = 0; i < SettingsMenu.ACCENT_COLORS.size(); i++) {
                sub.addOption(SettingsMenu.ACCENT_COLOR_NAMES[i], SettingsMenu.ACCENT_COLORS[i], cur);
            }
            pushSubMenu(sub, "AccentColor", item);
        } else if (id == :weeklyGoal) {
            var raw = Properties.getValue("WeeklyGoalKm");
            var cur = (raw instanceof Number && raw > 0) ? raw : 40;
            pushNumericOptions("Weekly Goal (km)", "WeeklyGoalKm", SettingsMenu.WEEKLY_GOALS, cur, " km", item);
        } else if (id == :stepGoal) {
            var raw = Properties.getValue("StepGoal");
            var cur = (raw instanceof Number && raw > 0) ? raw : 10000;
            pushNumericOptions("Daily Step Goal", "StepGoal", SettingsMenu.STEP_GOALS, cur, "", item);
        }
    }

    private function pushNumericOptions(
        title as String,
        propKey as String,
        presets as Array<Number>,
        cur as Number,
        suffix as String,
        parentItem as WatchUi.MenuItem
    ) as Void {
        var sub = new SettingOptionMenu(title);
        var insertedCur = false;
        for (var i = 0; i < presets.size(); i++) {
            var v = presets[i];
            if (!insertedCur && cur < v) {
                sub.addOption(cur.format("%d") + suffix, cur, cur);
                insertedCur = true;
            }
            if (v == cur) {
                insertedCur = true;
            }
            sub.addOption(v.format("%d") + suffix, v, cur);
        }
        if (!insertedCur) {
            sub.addOption(cur.format("%d") + suffix, cur, cur);
        }
        pushSubMenu(sub, propKey, parentItem);
    }

    private function pushSubMenu(
        sub as SettingOptionMenu,
        propKey as String,
        parentItem as WatchUi.MenuItem
    ) as Void {
        sub.applyFocus();
        WatchUi.pushView(sub, new SettingOptionDelegate(propKey, parentItem), WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        var app = Application.getApp();
        if (app != null && (app has :onSettingsChanged)) {
            app.onSettingsChanged();
        }
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
