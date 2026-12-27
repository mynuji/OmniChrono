import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;

// ============================================================================
// OmniChrono Theme & Customization Registry (Flash-Backed On-Demand Labels)
// - Static RAM holds only tiny numeric hex arrays (~400 bytes total)
// - All string label lists & PresetData matrix live in Rez.JsonData (flash)
//   and are loaded strictly on demand (SettingsMenu / preset switch only).
// ============================================================================
class ThemeConfig {

    public static const PRESET_COUNT        = 9;
    public static const UNIFIED_COLOR_COUNT = 9;
    public static const INDEX_STYLE_COUNT   = 8;
    public static const HAND_STYLE_COUNT   = 8;
    public static const SECOND_STYLE_COUNT = 6;
    public static const AOD_STYLE_COUNT    = 5;
    public static const TOP_ARC_COUNT      = 5;
    public static const SUB9_DATA_COUNT    = 6;
    public static const SUB3_DATA_COUNT    = 5;
    public static const SUB6_DATA_COUNT    = 5;
    public static const CORNER_RIGHT_COUNT = 3;

    // 1. 시계 바탕화면 색상 (0=기본 옵시디언 블랙, 1~7=밝은색~다크 컬러)
    public static const DIAL_HEX = [
        0x0B0D11, // 0: D8 Obsidian Black (Default)
        0xF3F5F8, // 1: D1 Polar White
        0xE7E0D0, // 2: D2 Champagne Silver
        0xD4E4F2, // 3: D3 Glacier Ice
        0x434A54, // 4: D4 Warm Titanium
        0x0F1F3D, // 5: D5 Deep Navy
        0x0D291E, // 6: D6 Racing Green
        0x2F111A  // 7: D7 Burgundy Wine
    ] as Array<Number>;

    public static const DIAL_SUBDIAL_BG = [
        0x050608, // Obsidian Black
        0xDFE5EE, // Polar White
        0xD4CBB6, // Champagne Silver
        0xBFD3E6, // Glacier Ice
        0x323841, // Warm Titanium
        0x081326, // Deep Navy
        0x071B13, // Racing Green
        0x1E0910  // Burgundy Wine
    ] as Array<Number>;

    // 메뉴 표시 순서 (D1 -> D8)
    public static const DIAL_MENU_ORDER = [
        1, 2, 3, 4, 5, 6, 7, 0
    ] as Array<Number>;

    // 3. 시간·분 눈금 색상 (IC1..IC8)
    public static const INDEX_COLOR_HEX = [
        0xFFFFFF, // 0: IC1 Pure White
        0xC6CFDC, // 1: IC2 Metallic Silver (Default)
        0x14181F, // 2: IC3 Carbon Black
        0xD8B264, // 3: IC4 Vintage Gold
        0xFF6600, // 4: IC5 Tactical Orange
        0x00BFFF, // 5: IC6 Runner Cyan
        0xB4EE96, // 6: IC7 Lume Mint
        0xFF3B30  // 7: IC8 Racing Red
    ] as Array<Number>;

    // 4. 서브다이얼 테두리 색상 (SR1..SR8)
    public static const SUBDIAL_RING_HEX = [
        0x5D6674, // 0: SR1 Gunmetal Steel (Default)
        0xCFD8E3, // 1: SR2 Polished Silver
        0x181C24, // 2: SR3 Matte Black (Panda)
        0xCFA358, // 3: SR4 Vintage Gold
        0xFF6600, // 4: SR5 Tactical Orange
        0x00BFFF, // 5: SR6 Runner Cyan
        0x2ED573, // 6: SR7 Emerald Green
        0xE53935  // 7: SR8 Racing Red
    ] as Array<Number>;

    // 5. 바탕화면 영역별 글자 색상 (0=자동 대비, 1~7=개별 색상)
    public static const TEXT_COLOR_HEX = [
        -1,       // 0: Auto Contrast
        0xF4F7FA, // 1: Pure White
        0x141923, // 2: Charcoal Black
        0xAEB6C2, // 3: Silver Gray
        0xE0BE74, // 4: Champagne Gold
        0xFF7A1A, // 5: Tactical Orange
        0x38BDF8, // 6: Runner Cyan
        0x34D399  // 7: Emerald Green
    ] as Array<Number>;

    // 6B. 시침 & 분침 색상 (0=자동 배경 맞춤, 1~9=개별 투톤 메탈/컬러)
    public static const HAND_COLOR_LIGHT = [
        -1,       // 0: Auto
        0xE2E8F0, // 1: Brushed Silver
        0xFFFFFF, // 2: Pure White
        0x2D3748, // 3: Carbon Black
        0x3B82F6, // 4: Blued Steel
        0xE6C275, // 5: Vintage Gold
        0xE5A992, // 6: Rose Gold
        0xFF7A1A, // 7: Tactical Orange
        0x38BDF8, // 8: Runner Cyan
        0xFF453A  // 9: Racing Red
    ] as Array<Number>;

    public static const HAND_COLOR_DARK = [
        -1,       // 0: Auto
        0x8F9AA8, // 1: Brushed Silver
        0xCBD5E1, // 2: Pure White
        0x111827, // 3: Carbon Black
        0x1D4ED8, // 4: Blued Steel
        0xAD8330, // 5: Vintage Gold
        0xB06D54, // 6: Rose Gold
        0xC84D00, // 7: Tactical Orange
        0x0284C7, // 8: Runner Cyan
        0xB91C1C  // 9: Racing Red
    ] as Array<Number>;

    // 7. 통합 단일 색상 팔레트 (0=Off/다색, 1..8=상단·시계 전체 원톤 통일)
    public static const UNIFIED_PRIMARY = [
        -1,       // 0: Off (Multi-Color)
        0xF4F7FA, // 1: U1 Pure White
        0xCBD5E1, // 2: U2 Metallic Silver
        0x141923, // 3: U3 Charcoal Black
        0xE2C174, // 4: U4 Champagne Gold
        0xFF7A1A, // 5: U5 Tactical Orange
        0x38BDF8, // 6: U6 Runner Cyan
        0x6EE7B7, // 7: U7 Lume Mint
        0xF85149  // 8: U8 Racing Red
    ] as Array<Number>;

    public static const UNIFIED_MUTED = [
        -1,       // 0: Off
        0x9CA7B5, // 1: U1 White muted
        0x8692A2, // 2: U2 Silver muted
        0x4B5563, // 3: U3 Charcoal muted
        0x9E844C, // 4: U4 Gold muted
        0xB8561A, // 5: U5 Orange muted
        0x2884B0, // 6: U6 Cyan muted
        0x3A9C78, // 7: U7 Mint muted
        0xAE3834  // 8: U8 Red muted
    ] as Array<Number>;

    public static const UNIFIED_DARK = [
        -1,       // 0: Off
        0xB8C2CE, // 1: U1 White hand dark facet
        0x8E9AA8, // 2: U2 Silver hand dark facet
        0x334155, // 3: U3 Charcoal hand dark facet
        0xA6863E, // 4: U4 Gold hand dark facet
        0xC44E00, // 5: U5 Orange hand dark facet
        0x0284C7, // 6: U6 Cyan hand dark facet
        0x059669, // 7: U7 Mint hand dark facet
        0xB91C1C  // 8: U8 Red hand dark facet
    ] as Array<Number>;

    public static function clampId(raw as Object?, maxExclusive as Number, fallback as Number) as Number {
        if (raw instanceof Number && raw >= 0 && raw < maxExclusive) {
            return raw;
        }
        return fallback;
    }

    public static function loadPresetRow(presetId as Number) as Array<Number>? {
        if (presetId < 1 || presetId >= PRESET_COUNT) {
            return null;
        }
        var mat = Application.loadResource(Rez.JsonData.PresetData) as Array<Array<Number>>;
        if (presetId < mat.size()) {
            return mat[presetId];
        }
        return null;
    }

    public static function loadNameList(resId as Lang.ResourceId) as Array<String> {
        return Application.loadResource(resId) as Array<String>;
    }

    public static function isLightDial(dialId as Number) as Boolean {
        return (dialId == 1 || dialId == 2 || dialId == 3);
    }

    public static function getDialHex(dialId as Number) as Number {
        var idx = (dialId >= 0 && dialId < DIAL_HEX.size()) ? dialId : 0;
        return DIAL_HEX[idx];
    }

    public static function getSubdialBgHex(dialId as Number) as Number {
        var idx = (dialId >= 0 && dialId < DIAL_SUBDIAL_BG.size()) ? dialId : 0;
        return DIAL_SUBDIAL_BG[idx];
    }

    public static function getIndexColorHex(colorId as Number) as Number {
        var idx = (colorId >= 0 && colorId < INDEX_COLOR_HEX.size()) ? colorId : 1;
        return INDEX_COLOR_HEX[idx];
    }

    public static function getSubdialRingHex(ringId as Number) as Number {
        var idx = (ringId >= 0 && ringId < SUBDIAL_RING_HEX.size()) ? ringId : 0;
        return SUBDIAL_RING_HEX[idx];
    }

    public static function calcLuma(hex as Number) as Number {
        var r = (hex >> 16) & 0xFF;
        var g = (hex >> 8) & 0xFF;
        var b = hex & 0xFF;
        return (r * 299 + g * 587 + b * 114) / 1000;
    }

    // 시계 바탕화면과 시간·분 눈금 색상이 동일하거나 명도 차이가 지나치게 낮으면 선택 차단
    public static function isIndexColorConflict(dialId as Number, indexColorId as Number) as Boolean {
        var dHex = getDialHex(dialId);
        var iHex = getIndexColorHex(indexColorId);
        if (dHex == iHex) {
            return true;
        }
        var dLuma = calcLuma(dHex);
        var iLuma = calcLuma(iHex);
        var diff = dLuma - iLuma;
        if (diff < 0) {
            diff = -diff;
        }
        return (diff < 55);
    }

    // 충돌 시 배경 밝기에 맞는 고대비 눈금 색상으로 자동 보정 (밝은 배경->카본 블랙, 어두운 배경->메탈릭 실버)
    public static function resolveSafeIndexColor(dialId as Number, indexColorId as Number) as Number {
        var safeId = (indexColorId >= 0 && indexColorId < INDEX_COLOR_HEX.size()) ? indexColorId : 1;
        if (!isIndexColorConflict(dialId, safeId)) {
            return safeId;
        }
        return isLightDial(dialId) ? 2 : 1;
    }

    // 통합 단일 색상과 시계 바탕화면의 저대비 충돌 판별 (0=Off는 항상 허용)
    public static function isUnifiedColorConflict(dialId as Number, uniId as Number) as Boolean {
        if (uniId <= 0 || uniId >= UNIFIED_PRIMARY.size()) {
            return false;
        }
        var dHex = getDialHex(dialId);
        var uHex = UNIFIED_PRIMARY[uniId];
        if (dHex == uHex) {
            return true;
        }
        var diff = calcLuma(dHex) - calcLuma(uHex);
        if (diff < 0) { diff = -diff; }
        return (diff < 55);
    }

    public static function resolveSafeUnifiedColor(dialId as Number, uniId as Number) as Number {
        if (uniId <= 0 || uniId >= UNIFIED_PRIMARY.size()) {
            return 0;
        }
        if (!isUnifiedColorConflict(dialId, uniId)) {
            return uniId;
        }
        return isLightDial(dialId) ? 3 : 1;
    }

    public static function getUnifiedPrimary(uniId as Number) as Number {
        return (uniId >= 1 && uniId < UNIFIED_PRIMARY.size()) ? UNIFIED_PRIMARY[uniId] : -1;
    }

    public static function getUnifiedMuted(uniId as Number) as Number {
        return (uniId >= 1 && uniId < UNIFIED_MUTED.size()) ? UNIFIED_MUTED[uniId] : -1;
    }

    public static function getUnifiedDark(uniId as Number) as Number {
        return (uniId >= 1 && uniId < UNIFIED_DARK.size()) ? UNIFIED_DARK[uniId] : -1;
    }

    // 영역별 글자 색상 해석 (0=자동 대비, 1..7=사용자 지정 색상)
    public static function resolveTextColor(textColorId as Number, dialId as Number, darkDefault as Number, lightDefault as Number) as Number {
        if (textColorId >= 1 && textColorId < TEXT_COLOR_HEX.size()) {
            return TEXT_COLOR_HEX[textColorId];
        }
        return isLightDial(dialId) ? lightDefault : darkDefault;
    }

    public static function getHandMetalLight(handColorId as Number, isLightDial as Boolean) as Number {
        if (handColorId >= 1 && handColorId < HAND_COLOR_LIGHT.size()) {
            return HAND_COLOR_LIGHT[handColorId];
        }
        return isLightDial ? 0x263040 : 0xE2E8F0;
    }

    public static function getHandMetalDark(handColorId as Number, isLightDial as Boolean) as Number {
        if (handColorId >= 1 && handColorId < HAND_COLOR_DARK.size()) {
            return HAND_COLOR_DARK[handColorId];
        }
        return isLightDial ? 0x111827 : 0x8F9AA8;
    }

    // 기본(출시 당시 정적 비트맵) 조합인지 판별
    public static function isDefaultStaticDial(dialId as Number, indexStyle as Number, indexColor as Number, subRingColor as Number) as Boolean {
        return (dialId == 0 && indexStyle == 0 && indexColor == 1 && subRingColor == 0);
    }

    // 프리셋 선택 시 11개 디자인·색상 항목을 모두 일괄 적용
    public static function applyPresetToProperties(presetId as Number) as Boolean {
        var p = loadPresetRow(presetId);
        if (p == null) {
            return false;
        }
        try {
            Properties.setValue("DialColor",        p[0]);
            Properties.setValue("IndexStyle",       p[1]);
            Properties.setValue("IndexColor",       p[2]);
            Properties.setValue("SubdialRingColor", p[3]);
            Properties.setValue("TopTextColor",     p[4]);
            Properties.setValue("SubTextColor",     p[5]);
            Properties.setValue("CornerTextColor",  p[6]);
            Properties.setValue("HandStyle",        p[7]);
            Properties.setValue("HandColor",        p[8]);
            Properties.setValue("SecondStyle",      p[9]);
            Properties.setValue("AccentColor",      p[10]);
            Properties.setValue("DesignPreset",     presetId);
            return true;
        } catch (ex) {
            return false;
        }
    }
}
