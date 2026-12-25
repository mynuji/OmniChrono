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
        0xFF6600, 0x00BFFF, 0x00FF66, 0xFF3333, 0xFFFFFF, 0xD8B264, 0xFFB800, 0x14181F
    ];
    public static const ACCENT_COLOR_NAMES = [
        "SC1. Tactical Orange", "SC2. Runner Cyan", "SC3. Neon Green", "SC4. Racing Red",
        "SC5. Pure White", "SC6. Vintage Gold", "SC7. Solar Amber", "SC8. Carbon Black"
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

        // 구분줄 — 디자인 & 색상 (v1.1.0, 경량 벡터 스와치·아이콘 적용 / 모노크롬 64KB 모델은 텍스트 폴백)
        addItem(new WatchUi.MenuItem("--- Dial & Hands ---", null, :divDesign, null));
        addDesignItem("Theme Preset", getDesignPresetName(), :designPreset, "DesignPreset");
        addDesignItem("Dial Background", getDialColorName(), :dialColor, "DialColor");
        addDesignItem("Index Style", getIndexStyleName(), :indexStyle, "IndexStyle");
        addDesignItem("Index Color", getIndexColorName(), :indexColor, "IndexColor");
        addDesignItem("Subdial Border", getSubRingColorName(), :subRingColor, "SubdialRingColor");
        addDesignItem("Top Text Color", getTextColorName("TopTextColor"), :topTextColor, "TopTextColor");
        addDesignItem("Subdial Text Color", getTextColorName("SubTextColor"), :subTextColor, "SubTextColor");
        addDesignItem("Bottom Text Color", getTextColorName("CornerTextColor"), :cornerTextColor, "CornerTextColor");
        addDesignItem("Hour & Min Hands", getHandStyleName(), :handStyle, "HandStyle");
        addDesignItem("Hand Color", getHandColorName(), :handColor, "HandColor");
        addDesignItem("Second Hand Style", getSecondStyleName(), :secondStyle, "SecondStyle");
        addDesignItem("Second Hand Color", getColorName(), :accentColor, "AccentColor");
        addDesignItem("AOD Style", getAodStyleName(), :aodStyle, "AodStyle");

        // 구분줄 — 목표
        addItem(new WatchUi.MenuItem("--- Goals ---", null, :divGoals, null));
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
        if (id == :designPreset) { return "designPreset"; }
        if (id == :dialColor) { return "dialColor"; }
        if (id == :indexStyle) { return "indexStyle"; }
        if (id == :indexColor) { return "indexColor"; }
        if (id == :subRingColor) { return "subRingColor"; }
        if (id == :topTextColor) { return "topTextColor"; }
        if (id == :subTextColor) { return "subTextColor"; }
        if (id == :cornerTextColor) { return "cornerTextColor"; }
        if (id == :handStyle) { return "handStyle"; }
        if (id == :handColor) { return "handColor"; }
        if (id == :secondStyle) { return "secondStyle"; }
        if (id == :accentColor) { return "accentColor"; }
        if (id == :aodStyle) { return "aodStyle"; }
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
        if (key.equals("designPreset")) { return :designPreset; }
        if (key.equals("dialColor")) { return :dialColor; }
        if (key.equals("indexStyle")) { return :indexStyle; }
        if (key.equals("indexColor")) { return :indexColor; }
        if (key.equals("subRingColor")) { return :subRingColor; }
        if (key.equals("topTextColor")) { return :topTextColor; }
        if (key.equals("subTextColor")) { return :subTextColor; }
        if (key.equals("cornerTextColor")) { return :cornerTextColor; }
        if (key.equals("handStyle")) { return :handStyle; }
        if (key.equals("handColor")) { return :handColor; }
        if (key.equals("secondStyle")) { return :secondStyle; }
        if (key.equals("accentColor")) { return :accentColor; }
        if (key.equals("aodStyle")) { return :aodStyle; }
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
            if (c == LEGACY_CYAN_COLOR) { return 0x00BFFF; }
            for (var i = 0; i < ACCENT_COLORS.size(); i++) {
                if (ACCENT_COLORS[i] == c) {
                    return c;
                }
            }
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

    private static function safeProp(key as String) as Object? {
        try {
            return Properties.getValue(key);
        } catch (ex) {
            return null;
        }
    }

    public static function getDesignPresetName() as String {
        var id = ThemeConfig.clampId(safeProp("DesignPreset"), ThemeConfig.PRESET_NAMES.size(), 0);
        return ThemeConfig.PRESET_NAMES[id];
    }

    public static function getDialColorName() as String {
        var id = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_NAMES.size(), 0);
        return ThemeConfig.DIAL_NAMES[id];
    }

    public static function getIndexStyleName() as String {
        var id = ThemeConfig.clampId(safeProp("IndexStyle"), ThemeConfig.INDEX_STYLE_NAMES.size(), 0);
        return ThemeConfig.INDEX_STYLE_NAMES[id];
    }

    public static function getIndexColorName() as String {
        var dialId = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
        var raw = ThemeConfig.clampId(safeProp("IndexColor"), ThemeConfig.INDEX_COLOR_NAMES.size(), 1);
        var safe = ThemeConfig.resolveSafeIndexColor(dialId, raw);
        return ThemeConfig.INDEX_COLOR_NAMES[safe];
    }

    public static function getSubRingColorName() as String {
        var id = ThemeConfig.clampId(safeProp("SubdialRingColor"), ThemeConfig.SUBDIAL_RING_NAMES.size(), 0);
        return ThemeConfig.SUBDIAL_RING_NAMES[id];
    }

    public static function getTextColorName(propKey as String) as String {
        var id = ThemeConfig.clampId(safeProp(propKey), ThemeConfig.TEXT_COLOR_NAMES.size(), 0);
        return ThemeConfig.TEXT_COLOR_NAMES[id];
    }

    public static function getHandStyleName() as String {
        var id = ThemeConfig.clampId(safeProp("HandStyle"), ThemeConfig.HAND_STYLE_NAMES.size(), 0);
        return ThemeConfig.HAND_STYLE_NAMES[id];
    }

    public static function getHandColorName() as String {
        var id = ThemeConfig.clampId(safeProp("HandColor"), ThemeConfig.HAND_COLOR_NAMES.size(), 0);
        return ThemeConfig.HAND_COLOR_NAMES[id];
    }

    public static function getSecondStyleName() as String {
        var id = ThemeConfig.clampId(safeProp("SecondStyle"), ThemeConfig.SECOND_STYLE_NAMES.size(), 0);
        return ThemeConfig.SECOND_STYLE_NAMES[id];
    }

    public static function getAodStyleName() as String {
        var id = ThemeConfig.clampId(safeProp("AodStyle"), ThemeConfig.AOD_STYLE_NAMES.size(), 4);
        return ThemeConfig.AOD_STYLE_NAMES[id];
    }

    (:iconMenu)
    private function addDesignItem(label as String, subLabel as String, id as Symbol, propKey as String) as Void {
        addItem(new WatchUi.IconMenuItem(label, subLabel, id, makeIconForKey(propKey), null));
    }

    (:noIconMenu)
    private function addDesignItem(label as String, subLabel as String, id as Symbol, propKey as String) as Void {
        addItem(new WatchUi.MenuItem(label, subLabel, id, null));
    }

    (:iconMenu)
    public static function makeIconForKey(propKey as String) as WatchUi.Drawable {
        if (propKey.equals("DesignPreset")) {
            var pId = ThemeConfig.clampId(safeProp("DesignPreset"), ThemeConfig.PRESET_NAMES.size(), 0);
            return new PresetSwatchDrawable(pId);
        }
        if (propKey.equals("DialColor")) {
            var dId = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            return new ColorSwatchDrawable(:solid, ThemeConfig.getDialHex(dId), 0);
        }
        if (propKey.equals("IndexStyle")) {
            var isId = ThemeConfig.clampId(safeProp("IndexStyle"), ThemeConfig.INDEX_STYLE_NAMES.size(), 0);
            return new DesignGlyphDrawable(:index, isId);
        }
        if (propKey.equals("IndexColor")) {
            var dId2 = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            var rawI = ThemeConfig.clampId(safeProp("IndexColor"), ThemeConfig.INDEX_COLOR_HEX.size(), 1);
            var safeI = ThemeConfig.resolveSafeIndexColor(dId2, rawI);
            return new ColorSwatchDrawable(:solid, ThemeConfig.getIndexColorHex(safeI), 0);
        }
        if (propKey.equals("SubdialRingColor")) {
            var rId = ThemeConfig.clampId(safeProp("SubdialRingColor"), ThemeConfig.SUBDIAL_RING_HEX.size(), 0);
            var dId3 = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            return new ColorSwatchDrawable(:ring, ThemeConfig.getSubdialRingHex(rId), ThemeConfig.getSubdialBgHex(dId3));
        }
        if (propKey.equals("TopTextColor") || propKey.equals("SubTextColor") || propKey.equals("CornerTextColor")) {
            var tId = ThemeConfig.clampId(safeProp(propKey), ThemeConfig.TEXT_COLOR_HEX.size(), 0);
            return new ColorSwatchDrawable(:solid, ThemeConfig.TEXT_COLOR_HEX[tId], 0);
        }
        if (propKey.equals("HandStyle")) {
            var hsId = ThemeConfig.clampId(safeProp("HandStyle"), ThemeConfig.HAND_STYLE_NAMES.size(), 0);
            return new DesignGlyphDrawable(:hand, hsId);
        }
        if (propKey.equals("HandColor")) {
            var hcId = ThemeConfig.clampId(safeProp("HandColor"), ThemeConfig.HAND_COLOR_LIGHT.size(), 0);
            return new ColorSwatchDrawable(:duotone, ThemeConfig.HAND_COLOR_LIGHT[hcId], ThemeConfig.HAND_COLOR_DARK[hcId]);
        }
        if (propKey.equals("SecondStyle")) {
            var ssId = ThemeConfig.clampId(safeProp("SecondStyle"), ThemeConfig.SECOND_STYLE_NAMES.size(), 0);
            return new DesignGlyphDrawable(:second, ssId);
        }
        if (propKey.equals("AodStyle")) {
            var aodId = ThemeConfig.clampId(safeProp("AodStyle"), ThemeConfig.AOD_STYLE_NAMES.size(), 4);
            return new DesignGlyphDrawable(:aod, aodId);
        }
        var ac = normalizeAccentColor(safeProp("AccentColor"));
        return new ColorSwatchDrawable(:solid, ac, 0);
    }

    public function syncIndexColorSubLabel() as Void {
        setItemSubLabelAndIcon(:indexColor, getIndexColorName(), "IndexColor");
    }

    public function syncDesignPresetSubLabel() as Void {
        setItemSubLabelAndIcon(:designPreset, getDesignPresetName(), "DesignPreset");
    }

    public function syncAllDesignSubLabels() as Void {
        setItemSubLabelAndIcon(:designPreset,    getDesignPresetName(),               "DesignPreset");
        setItemSubLabelAndIcon(:dialColor,       getDialColorName(),                  "DialColor");
        setItemSubLabelAndIcon(:indexStyle,      getIndexStyleName(),                 "IndexStyle");
        setItemSubLabelAndIcon(:indexColor,      getIndexColorName(),                 "IndexColor");
        setItemSubLabelAndIcon(:subRingColor,    getSubRingColorName(),               "SubdialRingColor");
        setItemSubLabelAndIcon(:topTextColor,    getTextColorName("TopTextColor"),    "TopTextColor");
        setItemSubLabelAndIcon(:subTextColor,    getTextColorName("SubTextColor"),    "SubTextColor");
        setItemSubLabelAndIcon(:cornerTextColor, getTextColorName("CornerTextColor"), "CornerTextColor");
        setItemSubLabelAndIcon(:handStyle,       getHandStyleName(),                  "HandStyle");
        setItemSubLabelAndIcon(:handColor,       getHandColorName(),                  "HandColor");
        setItemSubLabelAndIcon(:secondStyle,     getSecondStyleName(),                "SecondStyle");
        setItemSubLabelAndIcon(:accentColor,     getColorName(),                      "AccentColor");
    }

    (:iconMenu)
    private function setItemSubLabelAndIcon(itemId as Symbol, text as String, propKey as String) as Void {
        var idx = findItemById(itemId);
        if (idx >= 0) {
            var it = getItem(idx);
            if (it != null) {
                it.setSubLabel(text);
                if (it instanceof WatchUi.IconMenuItem) {
                    it.setIcon(makeIconForKey(propKey));
                }
            }
        }
    }

    (:noIconMenu)
    private function setItemSubLabelAndIcon(itemId as Symbol, text as String, propKey as String) as Void {
        var idx = findItemById(itemId);
        if (idx >= 0) {
            var it = getItem(idx);
            if (it != null) {
                it.setSubLabel(text);
            }
        }
    }

    public static function isIndividualDesignKey(key as String) as Boolean {
        return (
            key.equals("DialColor") ||
            key.equals("IndexStyle") ||
            key.equals("IndexColor") ||
            key.equals("SubdialRingColor") ||
            key.equals("TopTextColor") ||
            key.equals("SubTextColor") ||
            key.equals("CornerTextColor") ||
            key.equals("HandStyle") ||
            key.equals("HandColor") ||
            key.equals("SecondStyle") ||
            key.equals("AccentColor")
        );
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

    (:iconMenu)
    function addDesignOption(
        label as String,
        value as Number,
        selectedValue as Number,
        kind as Symbol,
        argA as Number,
        argB as Number
    ) as Void {
        var icon;
        if (kind == :preset) {
            icon = new PresetSwatchDrawable(argA);
        } else if (kind == :solid || kind == :ring || kind == :duotone) {
            icon = new ColorSwatchDrawable(kind, argA, argB);
        } else {
            icon = new DesignGlyphDrawable(kind, argA);
        }
        var isSelected = (value == selectedValue);
        if (isSelected) {
            _focusIdx = _count;
        }
        addItem(new WatchUi.IconMenuItem(label, isSelected ? "Selected" : null, value, icon, null));
        _count += 1;
    }

    (:noIconMenu)
    function addDesignOption(
        label as String,
        value as Number,
        selectedValue as Number,
        kind as Symbol,
        argA as Number,
        argB as Number
    ) as Void {
        addOption(label, value, selectedValue);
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
    private var _rootMenu as SettingsMenu?;

    function initialize(propKey as String, parentItem as WatchUi.MenuItem, rootMenu as SettingsMenu?) {
        Menu2InputDelegate.initialize();
        _propKey = propKey;
        _parentItem = parentItem;
        _rootMenu = rootMenu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id instanceof Number) {
            var root = _rootMenu;
            if (_propKey.equals("DesignPreset")) {
                if (id >= 1) {
                    if (ThemeConfig.applyPresetToProperties(id)) {
                        var app = Application.getApp();
                        if (app != null && (app has :onSettingsChanged)) {
                            app.onSettingsChanged();
                        }
                        if (root != null) {
                            root.syncAllDesignSubLabels();
                        } else {
                            _parentItem.setSubLabel(item.getLabel());
                        }
                    }
                } else {
                    ThemeConfig.saveLastAppliedPreset(0);
                    if (SettingsMenu.saveProperty("DesignPreset", 0)) {
                        _parentItem.setSubLabel(item.getLabel());
                        updateParentIcon();
                    }
                }
            } else if (SettingsMenu.saveProperty(_propKey, id)) {
                _parentItem.setSubLabel(item.getLabel());
                updateParentIcon();
                // 바탕화면 변경 시 눈금 색상과 충돌하면 자동으로 고대비 색상 전환 및 메뉴 갱신
                if (_propKey.equals("DialColor")) {
                    var rawIdx = 1;
                    try {
                        var v = Properties.getValue("IndexColor");
                        if (v instanceof Number) { rawIdx = v; }
                    } catch (ex) {
                    }
                    var safeIdx = ThemeConfig.resolveSafeIndexColor(id, rawIdx);
                    if (safeIdx != rawIdx) {
                        SettingsMenu.saveProperty("IndexColor", safeIdx);
                    }
                    if (root != null) {
                        root.syncIndexColorSubLabel();
                    }
                }
                // 개별 디자인 항목 변경 시 테마 프리셋을 P0. Custom으로 동기화
                if (SettingsMenu.isIndividualDesignKey(_propKey)) {
                    ThemeConfig.saveLastAppliedPreset(0);
                    try {
                        Properties.setValue("DesignPreset", 0);
                    } catch (ex) {
                    }
                    if (root != null) {
                        root.syncDesignPresetSubLabel();
                    }
                }
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    (:iconMenu)
    private function updateParentIcon() as Void {
        if (_parentItem instanceof WatchUi.IconMenuItem &&
            (_propKey.equals("DesignPreset") || _propKey.equals("AodStyle") || SettingsMenu.isIndividualDesignKey(_propKey))) {
            _parentItem.setIcon(SettingsMenu.makeIconForKey(_propKey));
        }
    }

    (:noIconMenu)
    private function updateParentIcon() as Void {
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _rootMenu as SettingsMenu?;

    function initialize(rootMenu as SettingsMenu?) {
        Menu2InputDelegate.initialize();
        _rootMenu = rootMenu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :divTravel || id == :divDesign || id == :divGoals) {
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
        } else if (id == :designPreset) {
            var curP = ThemeConfig.clampId(getPropSafe("DesignPreset"), ThemeConfig.PRESET_NAMES.size(), 0);
            var sub = new SettingOptionMenu("Theme Preset");
            for (var i = 0; i < ThemeConfig.PRESET_NAMES.size(); i++) {
                sub.addDesignOption(ThemeConfig.PRESET_NAMES[i], i, curP, :preset, i, 0);
            }
            pushSubMenu(sub, "DesignPreset", item);
        } else if (id == :dialColor) {
            var curDial = ThemeConfig.clampId(getPropSafe("DialColor"), ThemeConfig.DIAL_NAMES.size(), 0);
            var sub = new SettingOptionMenu("Dial Background");
            for (var i = 0; i < ThemeConfig.DIAL_MENU_ORDER.size(); i++) {
                var dVal = ThemeConfig.DIAL_MENU_ORDER[i];
                sub.addDesignOption(ThemeConfig.DIAL_NAMES[dVal], dVal, curDial, :solid, ThemeConfig.getDialHex(dVal), 0);
            }
            pushSubMenu(sub, "DialColor", item);
        } else if (id == :indexStyle) {
            var curIs = ThemeConfig.clampId(getPropSafe("IndexStyle"), ThemeConfig.INDEX_STYLE_NAMES.size(), 0);
            var sub = new SettingOptionMenu("Index Style");
            for (var i = 0; i < ThemeConfig.INDEX_STYLE_NAMES.size(); i++) {
                sub.addDesignOption(ThemeConfig.INDEX_STYLE_NAMES[i], i, curIs, :index, i, 0);
            }
            pushSubMenu(sub, "IndexStyle", item);
        } else if (id == :indexColor) {
            // 시계 바탕화면 색상과 동일·저대비 색상은 선택지 자체에서 제외 + 원형 색상 스와치 표시
            var dialId = ThemeConfig.clampId(getPropSafe("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            var rawIdx = ThemeConfig.clampId(getPropSafe("IndexColor"), ThemeConfig.INDEX_COLOR_NAMES.size(), 1);
            var curIdx = ThemeConfig.resolveSafeIndexColor(dialId, rawIdx);
            var sub = new SettingOptionMenu("Index Color");
            for (var i = 0; i < ThemeConfig.INDEX_COLOR_NAMES.size(); i++) {
                if (!ThemeConfig.isIndexColorConflict(dialId, i)) {
                    sub.addDesignOption(ThemeConfig.INDEX_COLOR_NAMES[i], i, curIdx, :solid, ThemeConfig.getIndexColorHex(i), 0);
                }
            }
            pushSubMenu(sub, "IndexColor", item);
        } else if (id == :subRingColor) {
            var dialId2 = ThemeConfig.clampId(getPropSafe("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            var subBgHex = ThemeConfig.getSubdialBgHex(dialId2);
            var curSr = ThemeConfig.clampId(getPropSafe("SubdialRingColor"), ThemeConfig.SUBDIAL_RING_NAMES.size(), 0);
            var sub = new SettingOptionMenu("Subdial Border");
            for (var i = 0; i < ThemeConfig.SUBDIAL_RING_NAMES.size(); i++) {
                sub.addDesignOption(ThemeConfig.SUBDIAL_RING_NAMES[i], i, curSr, :ring, ThemeConfig.getSubdialRingHex(i), subBgHex);
            }
            pushSubMenu(sub, "SubdialRingColor", item);
        } else if (id == :topTextColor) {
            pushTextColorOptions("Top Text Color", "TopTextColor", item);
        } else if (id == :subTextColor) {
            pushTextColorOptions("Subdial Text Color", "SubTextColor", item);
        } else if (id == :cornerTextColor) {
            pushTextColorOptions("Bottom Text Color", "CornerTextColor", item);
        } else if (id == :handStyle) {
            var curHs = ThemeConfig.clampId(getPropSafe("HandStyle"), ThemeConfig.HAND_STYLE_NAMES.size(), 0);
            var sub = new SettingOptionMenu("Hour & Min Hands");
            for (var i = 0; i < ThemeConfig.HAND_STYLE_NAMES.size(); i++) {
                sub.addDesignOption(ThemeConfig.HAND_STYLE_NAMES[i], i, curHs, :hand, i, 0);
            }
            pushSubMenu(sub, "HandStyle", item);
        } else if (id == :handColor) {
            var curHc = ThemeConfig.clampId(getPropSafe("HandColor"), ThemeConfig.HAND_COLOR_NAMES.size(), 0);
            var sub = new SettingOptionMenu("Hand Color");
            for (var i = 0; i < ThemeConfig.HAND_COLOR_NAMES.size(); i++) {
                sub.addDesignOption(ThemeConfig.HAND_COLOR_NAMES[i], i, curHc, :duotone, ThemeConfig.HAND_COLOR_LIGHT[i], ThemeConfig.HAND_COLOR_DARK[i]);
            }
            pushSubMenu(sub, "HandColor", item);
        } else if (id == :secondStyle) {
            var curSs = ThemeConfig.clampId(getPropSafe("SecondStyle"), ThemeConfig.SECOND_STYLE_NAMES.size(), 0);
            var sub = new SettingOptionMenu("Second Hand Style");
            for (var i = 0; i < ThemeConfig.SECOND_STYLE_NAMES.size(); i++) {
                sub.addDesignOption(ThemeConfig.SECOND_STYLE_NAMES[i], i, curSs, :second, i, 0);
            }
            pushSubMenu(sub, "SecondStyle", item);
        } else if (id == :accentColor) {
            var cur = SettingsMenu.normalizeAccentColor(Properties.getValue("AccentColor"));
            var sub = new SettingOptionMenu("Second Hand Color");
            for (var i = 0; i < SettingsMenu.ACCENT_COLORS.size(); i++) {
                sub.addDesignOption(SettingsMenu.ACCENT_COLOR_NAMES[i], SettingsMenu.ACCENT_COLORS[i], cur, :solid, SettingsMenu.ACCENT_COLORS[i], 0);
            }
            pushSubMenu(sub, "AccentColor", item);
        } else if (id == :aodStyle) {
            var curAod = ThemeConfig.clampId(getPropSafe("AodStyle"), ThemeConfig.AOD_STYLE_NAMES.size(), 4);
            var sub = new SettingOptionMenu("AOD Style");
            for (var i = 0; i < ThemeConfig.AOD_STYLE_NAMES.size(); i++) {
                sub.addDesignOption(ThemeConfig.AOD_STYLE_NAMES[i], i, curAod, :aod, i, 0);
            }
            pushSubMenu(sub, "AodStyle", item);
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

    private function getPropSafe(key as String) as Object? {
        try {
            return Properties.getValue(key);
        } catch (ex) {
            return null;
        }
    }

    private function pushTextColorOptions(
        title as String,
        propKey as String,
        parentItem as WatchUi.MenuItem
    ) as Void {
        var cur = ThemeConfig.clampId(getPropSafe(propKey), ThemeConfig.TEXT_COLOR_NAMES.size(), 0);
        var sub = new SettingOptionMenu(title);
        for (var i = 0; i < ThemeConfig.TEXT_COLOR_NAMES.size(); i++) {
            sub.addDesignOption(ThemeConfig.TEXT_COLOR_NAMES[i], i, cur, :solid, ThemeConfig.TEXT_COLOR_HEX[i], 0);
        }
        pushSubMenu(sub, propKey, parentItem);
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
        WatchUi.pushView(sub, new SettingOptionDelegate(propKey, parentItem, _rootMenu), WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        var app = Application.getApp();
        if (app != null && (app has :onSettingsChanged)) {
            app.onSettingsChanged();
        }
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
