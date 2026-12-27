import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.WatchUi;

(:iconMenu)
class SettingsMenu extends WatchUi.Menu2 {

    private static const LAST_MENU_STORAGE_KEY = "SettingsLastMenu";
    private static const LEGACY_CYAN_COLOR = 48895; // 0x00BEFF (이전 settings.xml 오타 호환)
    private static const ZONE_CITY_COUNT = 46;

    public static const ACCENT_COLORS = [
        0xFF6600, 0x00BFFF, 0x00FF66, 0xFF3333, 0xFFFFFF, 0xD8B264, 0xFFB800, 0x14181F
    ] as Array<Number>;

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
        addItem(new WatchUi.MenuItem("Language", getListName("Language", Rez.JsonData.LangNames, 0), :language, null));
        addItem(new WatchUi.MenuItem("Time Format", getTimeFormatName(), :timeFormat, null));
        addItem(new WatchUi.MenuItem("Temperature Unit", getTempUnitName(), :tempUnit, null));
        addItem(new WatchUi.MenuItem("Second Hand Movement", getSecondModeName(), :secondMode, null));
        addItem(new WatchUi.ToggleMenuItem("Show Second Hand", null, :showSeconds, showSecBool, null));

        // 구분줄 — 여행 / 세계 시간
        addItem(new WatchUi.MenuItem("--- World Time ---", null, :divTravel, null));
        addItem(new WatchUi.MenuItem("Dual Time Region", getDualZoneLabel(), :dualZone, null));

        // 구분줄 — 데이터 슬롯 (v1.2.0)
        addItem(new WatchUi.MenuItem("--- Data Slots ---", null, :divData, null));
        addItem(new WatchUi.MenuItem("12h Top Arc", getListName("TopArcMode", Rez.JsonData.TopArcNames, 1), :topArcMode, null));
        addItem(new WatchUi.MenuItem("9h Subdial", getListName("Sub9Data", Rez.JsonData.Sub9DataNames, 1), :sub9Data, null));
        addItem(new WatchUi.MenuItem("3h Subdial", getListName("Sub3Data", Rez.JsonData.Sub3DataNames, 1), :sub3Data, null));
        addItem(new WatchUi.MenuItem("6h Subdial", getListName("Sub6Data", Rez.JsonData.Sub6DataNames, 1), :sub6Data, null));
        addItem(new WatchUi.MenuItem("4:30 Corner", getListName("CornerRightMode", Rez.JsonData.CornerRightNames, 1), :cornerRightMode, null));

        // 구분줄 — 디자인 & 색상 (v1.1.0, 경량 벡터 스와치·아이콘 적용)
        addItem(new WatchUi.MenuItem("--- Dial & Hands ---", null, :divDesign, null));
        addDesignItem("Theme Preset", getListName("DesignPreset", Rez.JsonData.PresetNames, 0), :designPreset, "DesignPreset");
        addDesignItem("Unified Color", getUnifiedColorName(), :unifiedColor, "UnifiedColor");
        addDesignItem("Dial Background", getListName("DialColor", Rez.JsonData.DialNames, 0), :dialColor, "DialColor");
        addDesignItem("Index Style", getListName("IndexStyle", Rez.JsonData.IndexStyleNames, 0), :indexStyle, "IndexStyle");
        addDesignItem("Index Color", getIndexColorName(), :indexColor, "IndexColor");
        addDesignItem("Subdial Border", getListName("SubdialRingColor", Rez.JsonData.SubRingNames, 0), :subRingColor, "SubdialRingColor");
        addDesignItem("Top Text Color", getListName("TopTextColor", Rez.JsonData.TextColorNames, 0), :topTextColor, "TopTextColor");
        addDesignItem("Subdial Text Color", getListName("SubTextColor", Rez.JsonData.TextColorNames, 0), :subTextColor, "SubTextColor");
        addDesignItem("Bottom Text Color", getListName("CornerTextColor", Rez.JsonData.TextColorNames, 0), :cornerTextColor, "CornerTextColor");
        addDesignItem("Hour & Min Hands", getListName("HandStyle", Rez.JsonData.HandStyleNames, 0), :handStyle, "HandStyle");
        addDesignItem("Hand Color", getListName("HandColor", Rez.JsonData.HandColorNames, 0), :handColor, "HandColor");
        addDesignItem("Second Hand Style", getListName("SecondStyle", Rez.JsonData.SecondStyleNames, 0), :secondStyle, "SecondStyle");
        addDesignItem("Second Hand Color", getColorName(), :accentColor, "AccentColor");
        addDesignItem("AOD Style", getListName("AodStyle", Rez.JsonData.AodStyleNames, 4), :aodStyle, "AodStyle");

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
        if (id == :topArcMode) { return "topArcMode"; }
        if (id == :sub9Data) { return "sub9Data"; }
        if (id == :sub3Data) { return "sub3Data"; }
        if (id == :sub6Data) { return "sub6Data"; }
        if (id == :cornerRightMode) { return "cornerRightMode"; }
        if (id == :designPreset) { return "designPreset"; }
        if (id == :unifiedColor) { return "unifiedColor"; }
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
        if (key.equals("topArcMode")) { return :topArcMode; }
        if (key.equals("sub9Data")) { return :sub9Data; }
        if (key.equals("sub3Data")) { return :sub3Data; }
        if (key.equals("sub6Data")) { return :sub6Data; }
        if (key.equals("cornerRightMode")) { return :cornerRightMode; }
        if (key.equals("designPreset")) { return :designPreset; }
        if (key.equals("unifiedColor")) { return :unifiedColor; }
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
            if (v == 0 || (v >= 1 && v < ZONE_CITY_COUNT) || (v >= 101 && v <= 127) || (v >= 130 && v <= 137)) {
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
        if (zoneId >= 1 && zoneId < ZONE_CITY_COUNT) {
            var zLabels = ThemeConfig.loadNameList(Rez.JsonData.ZoneLabels);
            return zLabels[zoneId];
        }
        if (zoneId >= 101 && zoneId <= 127) {
            var hr = zoneId - 113;
            var regions = ThemeConfig.loadNameList(Rez.JsonData.UtcRegionLabels);
            return "GMT" + ((hr >= 0) ? "+" : "") + hr.format("%d") + " (" + regions[hr + 12] + ")";
        }
        if (zoneId >= 130 && zoneId <= 137) {
            var fLabels = ThemeConfig.loadNameList(Rez.JsonData.FracZoneLabels);
            return fLabels[zoneId - 130];
        }
        return "Off";
    }

    private function getTimeFormatName() as String {
        var v = Properties.getValue("TimeFormat");
        return (v instanceof Number && v == 1) ? "12-Hour (12h)" : "24-Hour (24h)";
    }

    private function getTempUnitName() as String {
        var v = Properties.getValue("TempUnit");
        return (v instanceof Number && v == 1) ? "Fahrenheit (°F)" : "Celsius (°C)";
    }

    private function getWeeklyGoalName() as String {
        var v = Properties.getValue("WeeklyGoalKm");
        return (v instanceof Number && v > 0) ? (v.format("%d") + " km") : "40 km";
    }

    private function getStepGoalName() as String {
        var v = Properties.getValue("StepGoal");
        return (v instanceof Number && v > 0) ? v.format("%d") : "10000";
    }

    private function getSecondModeName() as String {
        var v = Properties.getValue("SecondMode");
        return (v instanceof Number && v == 0) ? "1 sec (Tick)" : "Smooth Sweep (8Hz)";
    }

    private function getColorName() as String {
        var c = normalizeAccentColor(Properties.getValue("AccentColor"));
        var names = ThemeConfig.loadNameList(Rez.JsonData.AccentColorNames);
        for (var i = 0; i < ACCENT_COLORS.size(); i++) {
            if (ACCENT_COLORS[i] == c) {
                return names[i];
            }
        }
        return names[0];
    }

    private static function safeProp(key as String) as Object? {
        try {
            return Properties.getValue(key);
        } catch (ex) {
            return null;
        }
    }

    public static function getListName(propKey as String, resId as Lang.ResourceId, fallback as Number) as String {
        var names = ThemeConfig.loadNameList(resId);
        var id = ThemeConfig.clampId(safeProp(propKey), names.size(), fallback);
        return names[id];
    }

    public static function getIndexColorName() as String {
        var dialId = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
        var names = ThemeConfig.loadNameList(Rez.JsonData.IndexColorNames);
        var raw = ThemeConfig.clampId(safeProp("IndexColor"), names.size(), 1);
        var safe = ThemeConfig.resolveSafeIndexColor(dialId, raw);
        return names[safe];
    }

    public static function getUnifiedColorName() as String {
        var dialId = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
        var names = ThemeConfig.loadNameList(Rez.JsonData.UnifiedColorNames);
        var raw = ThemeConfig.clampId(safeProp("UnifiedColor"), names.size(), 0);
        var safe = ThemeConfig.resolveSafeUnifiedColor(dialId, raw);
        return names[safe];
    }

    private function addDesignItem(label as String, subLabel as String, id as Symbol, propKey as String) as Void {
        addItem(new WatchUi.IconMenuItem(label, subLabel, id, makeIconForKey(propKey), null));
    }

    public static function makeIconForKey(propKey as String) as WatchUi.Drawable {
        if (propKey.equals("DesignPreset")) {
            return new PresetSwatchDrawable(ThemeConfig.clampId(safeProp("DesignPreset"), ThemeConfig.PRESET_COUNT, 0));
        }
        if (propKey.equals("UnifiedColor")) {
            var dIdU = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            var safeU = ThemeConfig.resolveSafeUnifiedColor(dIdU, ThemeConfig.clampId(safeProp("UnifiedColor"), ThemeConfig.UNIFIED_COLOR_COUNT, 0));
            return new ColorSwatchDrawable(:solid, ThemeConfig.UNIFIED_PRIMARY[safeU], 0);
        }
        if (propKey.equals("DialColor")) {
            var dId = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            return new ColorSwatchDrawable(:solid, ThemeConfig.getDialHex(dId), 0);
        }
        if (propKey.equals("IndexStyle")) {
            return new DesignGlyphDrawable(:index, ThemeConfig.clampId(safeProp("IndexStyle"), ThemeConfig.INDEX_STYLE_COUNT, 0));
        }
        if (propKey.equals("IndexColor")) {
            var dId2 = ThemeConfig.clampId(safeProp("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            var safeI = ThemeConfig.resolveSafeIndexColor(dId2, ThemeConfig.clampId(safeProp("IndexColor"), ThemeConfig.INDEX_COLOR_HEX.size(), 1));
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
            return new DesignGlyphDrawable(:hand, ThemeConfig.clampId(safeProp("HandStyle"), ThemeConfig.HAND_STYLE_COUNT, 0));
        }
        if (propKey.equals("HandColor")) {
            var hcId = ThemeConfig.clampId(safeProp("HandColor"), ThemeConfig.HAND_COLOR_LIGHT.size(), 0);
            return new ColorSwatchDrawable(:duotone, ThemeConfig.HAND_COLOR_LIGHT[hcId], ThemeConfig.HAND_COLOR_DARK[hcId]);
        }
        if (propKey.equals("SecondStyle")) {
            return new DesignGlyphDrawable(:second, ThemeConfig.clampId(safeProp("SecondStyle"), ThemeConfig.SECOND_STYLE_COUNT, 0));
        }
        if (propKey.equals("AodStyle")) {
            return new DesignGlyphDrawable(:aod, ThemeConfig.clampId(safeProp("AodStyle"), ThemeConfig.AOD_STYLE_COUNT, 4));
        }
        return new ColorSwatchDrawable(:solid, normalizeAccentColor(safeProp("AccentColor")), 0);
    }

    public function syncIndexColorSubLabel() as Void {
        setItemSubLabelAndIcon(:indexColor, getIndexColorName(), "IndexColor");
        setItemSubLabelAndIcon(:unifiedColor, getUnifiedColorName(), "UnifiedColor");
    }

    public function syncDesignPresetSubLabel() as Void {
        setItemSubLabelAndIcon(:designPreset, getListName("DesignPreset", Rez.JsonData.PresetNames, 0), "DesignPreset");
    }

    public function syncAllDesignSubLabels() as Void {
        setItemSubLabelAndIcon(:designPreset,    getListName("DesignPreset", Rez.JsonData.PresetNames, 0),          "DesignPreset");
        setItemSubLabelAndIcon(:unifiedColor,    getUnifiedColorName(),                                             "UnifiedColor");
        setItemSubLabelAndIcon(:dialColor,       getListName("DialColor", Rez.JsonData.DialNames, 0),               "DialColor");
        setItemSubLabelAndIcon(:indexStyle,      getListName("IndexStyle", Rez.JsonData.IndexStyleNames, 0),        "IndexStyle");
        setItemSubLabelAndIcon(:indexColor,      getIndexColorName(),                                               "IndexColor");
        setItemSubLabelAndIcon(:subRingColor,    getListName("SubdialRingColor", Rez.JsonData.SubRingNames, 0),     "SubdialRingColor");
        setItemSubLabelAndIcon(:topTextColor,    getListName("TopTextColor", Rez.JsonData.TextColorNames, 0),       "TopTextColor");
        setItemSubLabelAndIcon(:subTextColor,    getListName("SubTextColor", Rez.JsonData.TextColorNames, 0),       "SubTextColor");
        setItemSubLabelAndIcon(:cornerTextColor, getListName("CornerTextColor", Rez.JsonData.TextColorNames, 0),    "CornerTextColor");
        setItemSubLabelAndIcon(:handStyle,       getListName("HandStyle", Rez.JsonData.HandStyleNames, 0),          "HandStyle");
        setItemSubLabelAndIcon(:handColor,       getListName("HandColor", Rez.JsonData.HandColorNames, 0),          "HandColor");
        setItemSubLabelAndIcon(:secondStyle,     getListName("SecondStyle", Rez.JsonData.SecondStyleNames, 0),      "SecondStyle");
        setItemSubLabelAndIcon(:accentColor,     getColorName(),                                                    "AccentColor");
    }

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

(:iconMenu)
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

    function applyFocus() as Void {
        if (_count > 0) {
            setFocus(_focusIdx);
        }
    }
}

(:iconMenu)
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
                    if (SettingsMenu.saveProperty("DesignPreset", 0)) {
                        _parentItem.setSubLabel(item.getLabel());
                        updateParentIcon();
                    }
                }
            } else {
                // 워치에서 개별 디자인 항목 수정 시 먼저 DesignPreset을 P0. Custom으로 전환해야
                // saveProperty -> onSettingsChanged -> reloadSettings가 프리셋을 재적용하지 않음
                var isIndivDesign = SettingsMenu.isIndividualDesignKey(_propKey);
                if (isIndivDesign) {
                    try {
                        Properties.setValue("DesignPreset", 0);
                    } catch (ex) {
                    }
                }
                if (SettingsMenu.saveProperty(_propKey, id)) {
                    _parentItem.setSubLabel(item.getLabel());
                    updateParentIcon();
                    if (_propKey.equals("DialColor")) {
                        var rawIdx = 1;
                        var rawUni = 0;
                        try {
                            var v = Properties.getValue("IndexColor");
                            if (v instanceof Number) { rawIdx = v; }
                            var vu = Properties.getValue("UnifiedColor");
                            if (vu instanceof Number) { rawUni = vu; }
                        } catch (ex) {
                        }
                        var safeIdx = ThemeConfig.resolveSafeIndexColor(id, rawIdx);
                        if (safeIdx != rawIdx) {
                            SettingsMenu.saveProperty("IndexColor", safeIdx);
                        }
                        var safeUni = ThemeConfig.resolveSafeUnifiedColor(id, rawUni);
                        if (safeUni != rawUni) {
                            SettingsMenu.saveProperty("UnifiedColor", safeUni);
                        }
                        if (root != null) {
                            root.syncIndexColorSubLabel();
                        }
                    }
                    if (isIndivDesign && root != null) {
                        root.syncDesignPresetSubLabel();
                    }
                }
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    private function updateParentIcon() as Void {
        if (_parentItem instanceof WatchUi.IconMenuItem &&
            (_propKey.equals("DesignPreset") || _propKey.equals("UnifiedColor") || _propKey.equals("AodStyle") || SettingsMenu.isIndividualDesignKey(_propKey))) {
            _parentItem.setIcon(SettingsMenu.makeIconForKey(_propKey));
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

(:iconMenu)
class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _rootMenu as SettingsMenu?;

    function initialize(rootMenu as SettingsMenu?) {
        Menu2InputDelegate.initialize();
        _rootMenu = rootMenu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :divTravel || id == :divData || id == :divDesign || id == :divGoals) {
            return;
        }

        SettingsMenu.saveLastMenuId(id);

        if (id == :language) {
            var names = ThemeConfig.loadNameList(Rez.JsonData.LangNames);
            var cur = ThemeConfig.clampId(getPropSafe("Language"), names.size(), 0);
            var sub = new SettingOptionMenu("Language");
            for (var i = 0; i < names.size(); i++) {
                sub.addOption(names[i], i, cur);
            }
            pushSubMenu(sub, "Language", item);
        } else if (id == :timeFormat) {
            pushBinaryOptions("Time Format", "TimeFormat", "24-Hour (24h)", "12-Hour (12h)", 0, item);
        } else if (id == :tempUnit) {
            pushBinaryOptions("Temperature Unit", "TempUnit", "Celsius (°C)", "Fahrenheit (°F)", 0, item);
        } else if (id == :secondMode) {
            pushBinaryOptions("Second Hand Movement", "SecondMode", "1 sec (Tick)", "Smooth Sweep (8Hz)", 1, item);
        } else if (id == :showSeconds && item instanceof WatchUi.ToggleMenuItem) {
            SettingsMenu.saveProperty("ShowSecondHand", item.isEnabled() ? 1 : 0);
        } else if (id == :dualZone) {
            var cur = SettingsMenu.normalizeDualZone(getPropSafe("DualZone"));
            var sub = new SettingOptionMenu("Dual Time Region");
            sub.addOption("Off", 0, cur);
            var zLabels = ThemeConfig.loadNameList(Rez.JsonData.ZoneLabels);
            for (var i = 1; i < zLabels.size(); i++) {
                sub.addOption(zLabels[i], i, cur);
            }
            var utcIds = Application.loadResource(Rez.JsonData.DualZoneUtcIds) as Array<Number>;
            var regions = ThemeConfig.loadNameList(Rez.JsonData.UtcRegionLabels);
            var fLabels = ThemeConfig.loadNameList(Rez.JsonData.FracZoneLabels);
            for (var j = 0; j < utcIds.size(); j++) {
                var zoneId = utcIds[j];
                var lbl = "Off";
                if (zoneId >= 101 && zoneId <= 127) {
                    var hr = zoneId - 113;
                    lbl = "GMT" + ((hr >= 0) ? "+" : "") + hr.format("%d") + " (" + regions[hr + 12] + ")";
                } else if (zoneId >= 130 && zoneId <= 137) {
                    lbl = fLabels[zoneId - 130];
                }
                sub.addOption(lbl, zoneId, cur);
            }
            pushSubMenu(sub, "DualZone", item);
        } else if (id == :topArcMode) {
            pushSlotOptions("12h Top Arc", "TopArcMode", Rez.JsonData.TopArcNames, 1, item);
        } else if (id == :sub9Data) {
            pushSlotOptions("9h Subdial", "Sub9Data", Rez.JsonData.Sub9DataNames, 1, item);
        } else if (id == :sub3Data) {
            pushSlotOptions("3h Subdial", "Sub3Data", Rez.JsonData.Sub3DataNames, 1, item);
        } else if (id == :sub6Data) {
            pushSlotOptions("6h Subdial", "Sub6Data", Rez.JsonData.Sub6DataNames, 1, item);
        } else if (id == :cornerRightMode) {
            pushSlotOptions("4:30 Corner", "CornerRightMode", Rez.JsonData.CornerRightNames, 1, item);
        } else if (id == :designPreset) {
            pushGlyphOptions("Theme Preset", "DesignPreset", Rez.JsonData.PresetNames, 0, :preset, item);
        } else if (id == :unifiedColor) {
            var dialIdU = ThemeConfig.clampId(getPropSafe("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            var namesU = ThemeConfig.loadNameList(Rez.JsonData.UnifiedColorNames);
            var curU = ThemeConfig.resolveSafeUnifiedColor(dialIdU, ThemeConfig.clampId(getPropSafe("UnifiedColor"), namesU.size(), 0));
            var subU = new SettingOptionMenu("Unified Color");
            for (var i = 0; i < namesU.size(); i++) {
                if (!ThemeConfig.isUnifiedColorConflict(dialIdU, i)) {
                    subU.addDesignOption(namesU[i], i, curU, :solid, ThemeConfig.UNIFIED_PRIMARY[i], 0);
                }
            }
            pushSubMenu(subU, "UnifiedColor", item);
        } else if (id == :dialColor) {
            var names = ThemeConfig.loadNameList(Rez.JsonData.DialNames);
            var curDial = ThemeConfig.clampId(getPropSafe("DialColor"), names.size(), 0);
            var sub = new SettingOptionMenu("Dial Background");
            for (var i = 0; i < ThemeConfig.DIAL_MENU_ORDER.size(); i++) {
                var dVal = ThemeConfig.DIAL_MENU_ORDER[i];
                sub.addDesignOption(names[dVal], dVal, curDial, :solid, ThemeConfig.getDialHex(dVal), 0);
            }
            pushSubMenu(sub, "DialColor", item);
        } else if (id == :indexStyle) {
            pushGlyphOptions("Index Style", "IndexStyle", Rez.JsonData.IndexStyleNames, 0, :index, item);
        } else if (id == :indexColor) {
            var dialId = ThemeConfig.clampId(getPropSafe("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            var names = ThemeConfig.loadNameList(Rez.JsonData.IndexColorNames);
            var curIdx = ThemeConfig.resolveSafeIndexColor(dialId, ThemeConfig.clampId(getPropSafe("IndexColor"), names.size(), 1));
            var sub = new SettingOptionMenu("Index Color");
            for (var i = 0; i < names.size(); i++) {
                if (!ThemeConfig.isIndexColorConflict(dialId, i)) {
                    sub.addDesignOption(names[i], i, curIdx, :solid, ThemeConfig.getIndexColorHex(i), 0);
                }
            }
            pushSubMenu(sub, "IndexColor", item);
        } else if (id == :subRingColor) {
            var dialId2 = ThemeConfig.clampId(getPropSafe("DialColor"), ThemeConfig.DIAL_HEX.size(), 0);
            var subBgHex = ThemeConfig.getSubdialBgHex(dialId2);
            var names = ThemeConfig.loadNameList(Rez.JsonData.SubRingNames);
            var curSr = ThemeConfig.clampId(getPropSafe("SubdialRingColor"), names.size(), 0);
            var sub = new SettingOptionMenu("Subdial Border");
            for (var i = 0; i < names.size(); i++) {
                sub.addDesignOption(names[i], i, curSr, :ring, ThemeConfig.getSubdialRingHex(i), subBgHex);
            }
            pushSubMenu(sub, "SubdialRingColor", item);
        } else if (id == :topTextColor) {
            pushTextColorOptions("Top Text Color", "TopTextColor", item);
        } else if (id == :subTextColor) {
            pushTextColorOptions("Subdial Text Color", "SubTextColor", item);
        } else if (id == :cornerTextColor) {
            pushTextColorOptions("Bottom Text Color", "CornerTextColor", item);
        } else if (id == :handStyle) {
            pushGlyphOptions("Hour & Min Hands", "HandStyle", Rez.JsonData.HandStyleNames, 0, :hand, item);
        } else if (id == :handColor) {
            var names = ThemeConfig.loadNameList(Rez.JsonData.HandColorNames);
            var curHc = ThemeConfig.clampId(getPropSafe("HandColor"), names.size(), 0);
            var sub = new SettingOptionMenu("Hand Color");
            for (var i = 0; i < names.size(); i++) {
                sub.addDesignOption(names[i], i, curHc, :duotone, ThemeConfig.HAND_COLOR_LIGHT[i], ThemeConfig.HAND_COLOR_DARK[i]);
            }
            pushSubMenu(sub, "HandColor", item);
        } else if (id == :secondStyle) {
            pushGlyphOptions("Second Hand Style", "SecondStyle", Rez.JsonData.SecondStyleNames, 0, :second, item);
        } else if (id == :accentColor) {
            var cur = SettingsMenu.normalizeAccentColor(getPropSafe("AccentColor"));
            var names = ThemeConfig.loadNameList(Rez.JsonData.AccentColorNames);
            var sub = new SettingOptionMenu("Second Hand Color");
            for (var i = 0; i < SettingsMenu.ACCENT_COLORS.size(); i++) {
                sub.addDesignOption(names[i], SettingsMenu.ACCENT_COLORS[i], cur, :solid, SettingsMenu.ACCENT_COLORS[i], 0);
            }
            pushSubMenu(sub, "AccentColor", item);
        } else if (id == :aodStyle) {
            pushGlyphOptions("AOD Style", "AodStyle", Rez.JsonData.AodStyleNames, 4, :aod, item);
        } else if (id == :weeklyGoal) {
            var raw = getPropSafe("WeeklyGoalKm");
            var cur = (raw instanceof Number && raw > 0) ? raw : 40;
            pushNumericOptions("Weekly Goal (km)", "WeeklyGoalKm", [10, 20, 30, 40, 50, 60, 80, 100] as Array<Number>, cur, " km", item);
        } else if (id == :stepGoal) {
            var raw = getPropSafe("StepGoal");
            var cur = (raw instanceof Number && raw > 0) ? raw : 10000;
            pushNumericOptions("Daily Step Goal", "StepGoal", [5000, 8000, 10000, 12000, 15000, 20000] as Array<Number>, cur, "", item);
        }
    }

    private function getPropSafe(key as String) as Object? {
        try {
            return Properties.getValue(key);
        } catch (ex) {
            return null;
        }
    }

    private function pushBinaryOptions(
        title as String,
        propKey as String,
        lbl0 as String,
        lbl1 as String,
        fallback as Number,
        parentItem as WatchUi.MenuItem
    ) as Void {
        var raw = getPropSafe(propKey);
        var cur = (raw instanceof Number && (raw == 0 || raw == 1)) ? raw : fallback;
        var sub = new SettingOptionMenu(title);
        sub.addOption(lbl0, 0, cur);
        sub.addOption(lbl1, 1, cur);
        pushSubMenu(sub, propKey, parentItem);
    }

    private function pushGlyphOptions(
        title as String,
        propKey as String,
        resId as Lang.ResourceId,
        fallback as Number,
        kind as Symbol,
        parentItem as WatchUi.MenuItem
    ) as Void {
        var names = ThemeConfig.loadNameList(resId);
        var cur = ThemeConfig.clampId(getPropSafe(propKey), names.size(), fallback);
        var sub = new SettingOptionMenu(title);
        for (var i = 0; i < names.size(); i++) {
            sub.addDesignOption(names[i], i, cur, kind, i, 0);
        }
        pushSubMenu(sub, propKey, parentItem);
    }

    private function pushSlotOptions(
        title as String,
        propKey as String,
        resId as Lang.ResourceId,
        fallback as Number,
        parentItem as WatchUi.MenuItem
    ) as Void {
        var names = ThemeConfig.loadNameList(resId);
        var cur = ThemeConfig.clampId(getPropSafe(propKey), names.size(), fallback);
        var sub = new SettingOptionMenu(title);
        // 기본값(1..N-1) 먼저 표시하고 0(Off)을 맨 아래에 배치
        for (var i = 1; i < names.size(); i++) {
            sub.addOption(names[i], i, cur);
        }
        sub.addOption(names[0], 0, cur);
        pushSubMenu(sub, propKey, parentItem);
    }

    private function pushTextColorOptions(
        title as String,
        propKey as String,
        parentItem as WatchUi.MenuItem
    ) as Void {
        var names = ThemeConfig.loadNameList(Rez.JsonData.TextColorNames);
        var cur = ThemeConfig.clampId(getPropSafe(propKey), names.size(), 0);
        var sub = new SettingOptionMenu(title);
        for (var i = 0; i < names.size(); i++) {
            sub.addDesignOption(names[i], i, cur, :solid, ThemeConfig.TEXT_COLOR_HEX[i], 0);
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
