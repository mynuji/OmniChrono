import Toybox.Application.Properties;
import Toybox.Application.Storage;
import Toybox.Lang;

// ============================================================================
// OmniChrono Theme & Customization Registry
// - 8 Dial Background Colors (Light Polar White -> Obsidian Black)
// - 8 Index / Numeral Styles (I1..I8)
// - 8 Index / Tick Colors (IC1..IC8) with Dial-vs-Index Same/Low-Contrast Guard
// - 8 Subdial Border Colors (SR1..SR8)
// - 8 Per-Zone Text Colors (Auto Contrast + 7 Explicit Colors)
// - 8 Hour/Minute Hand Designs (H1..H8)
// - 6 Second Hand Designs (S1..S6)
// ============================================================================
class ThemeConfig {

    // 0. 테마 프리셋 (P0=사용자 지정, P1~P8=추천 조합)
    // 각 프리셋 배열: [DialColor, IndexStyle, IndexColor, SubdialRingColor, TopTextColor, SubTextColor, CornerTextColor, HandStyle, HandColor, SecondStyle, AccentColor]
    public static const LAST_PRESET_STORAGE_KEY = "LastAppliedPreset";

    public static const PRESET_NAMES = [
        "P0. Custom",
        "P1. Classic Dark",
        "P2. White Panda",
        "P3. Navy Gold",
        "P4. Champagne Blue",
        "P5. Submariner Diver",
        "P6. Pilot Flieger",
        "P7. British Racing",
        "P8. Glacier Sport"
    ] as Array<String>;

    public static const PRESET_DATA = [
        // 0: placeholder (Custom)
        [ 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0xFF6600 ],
        // 1: P1. Classic Dark (D8 Obsidian + I1 Baton + IC2 Silver + SR1 Steel + H1 Skeleton + S1 Orange)
        [ 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0xFF6600 ],
        // 2: P2. White Panda (D1 Polar White + I3 Cardinal + IC3 Black + SR3 Matte Black + H2 Dauphine Black + S3 Red Arrow)
        [ 1, 2, 2, 2, 0, 0, 0, 1, 3, 2, 0xFF3333 ],
        // 3: P3. Navy Gold (D5 Deep Navy + I4 Roman + IC4 Gold + SR4 Gold + T4 Gold Top + H2 Dauphine Gold + S4 Ring Gold)
        [ 5, 3, 3, 3, 4, 0, 0, 1, 5, 3, 0xD8B264 ],
        // 4: P4. Champagne Blue (D2 Champagne + I2 Arabic + IC3 Black + SR4 Gold + T2 Charcoal + H7 Syringe Blued Steel + S4 Ring Cyan)
        [ 2, 1, 2, 3, 2, 2, 2, 6, 4, 3, 0x00BFFF ],
        // 5: P5. Submariner Diver (D8 Obsidian + I5 Diver + IC7 Lume Mint + SR2 Silver + H3 Mercedes Silver + S2 Lollipop Green)
        [ 0, 4, 6, 1, 0, 0, 0, 2, 1, 1, 0x00FF66 ],
        // 6: P6. Pilot Flieger (D4 Titanium + I6 Flieger + IC1 White + SR2 Silver + T1 White Top + H5 Cathedral White + S6 Dual-Tone Orange)
        [ 4, 5, 0, 1, 1, 0, 0, 4, 2, 5, 0xFF6600 ],
        // 7: P7. British Racing (D6 Racing Green + I7 Wedge + IC4 Gold + SR4 Gold + T4 Gold Top + H8 Broad Arrow Gold + S3 Arrow Amber)
        [ 6, 6, 3, 3, 4, 0, 0, 7, 5, 2, 0xFFB800 ],
        // 8: P8. Glacier Sport (D3 Glacier Ice + I1 Baton + IC3 Black + SR6 Cyan + T2 Charcoal + H4 Snowflake Black + S5 Lightning Orange)
        [ 3, 0, 2, 5, 2, 2, 2, 3, 3, 4, 0xFF6600 ]
    ] as Array<Array<Number>>;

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

    public static const DIAL_NAMES = [
        "D8. Obsidian Black",
        "D1. Polar White",
        "D2. Champagne Silver",
        "D3. Glacier Ice",
        "D4. Warm Titanium",
        "D5. Deep Navy",
        "D6. Racing Green",
        "D7. Burgundy Wine"
    ] as Array<String>;

    // 메뉴 표시 순서 (D1 -> D8)
    public static const DIAL_MENU_ORDER = [
        1, 2, 3, 4, 5, 6, 7, 0
    ] as Array<Number>;

    // 2. 시간·분 눈금/숫자 디자인 (I1..I8)
    public static const INDEX_STYLE_NAMES = [
        "I1. Baton Classic",
        "I2. Arabic Full (1-12)",
        "I3. Cardinal (12/3/6/9)",
        "I4. Roman Classic",
        "I5. Diver Luminescent",
        "I6. Pilot Flieger (05-60)",
        "I7. Sport Wedge",
        "I8. Minimalist Dots"
    ] as Array<String>;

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

    public static const INDEX_COLOR_NAMES = [
        "IC1. Pure White",
        "IC2. Metallic Silver",
        "IC3. Carbon Black",
        "IC4. Vintage Gold",
        "IC5. Tactical Orange",
        "IC6. Runner Cyan",
        "IC7. Lume Mint",
        "IC8. Racing Red"
    ] as Array<String>;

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

    public static const SUBDIAL_RING_NAMES = [
        "SR1. Gunmetal Steel",
        "SR2. Polished Silver",
        "SR3. Matte Black",
        "SR4. Vintage Gold",
        "SR5. Tactical Orange",
        "SR6. Runner Cyan",
        "SR7. Emerald Green",
        "SR8. Racing Red"
    ] as Array<String>;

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

    public static const TEXT_COLOR_NAMES = [
        "T0. Auto Contrast",
        "T1. Pure White",
        "T2. Charcoal Black",
        "T3. Silver Gray",
        "T4. Champagne Gold",
        "T5. Tactical Orange",
        "T6. Runner Cyan",
        "T7. Emerald Green"
    ] as Array<String>;

    // 6. 시침 & 분침 디자인 (H1..H8)
    public static const HAND_STYLE_NAMES = [
        "H1. Skeleton Sword",
        "H2. Dauphine Faceted",
        "H3. Mercedes Diver",
        "H4. Snowflake Sport",
        "H5. Cathedral Vintage",
        "H6. Modern Baton",
        "H7. Syringe Chrono",
        "H8. Broad Arrow"
    ] as Array<String>;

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

    public static const HAND_COLOR_NAMES = [
        "HC0. Auto Contrast",
        "HC1. Brushed Silver",
        "HC2. Pure White",
        "HC3. Carbon Black",
        "HC4. Blued Steel",
        "HC5. Vintage Gold",
        "HC6. Rose Gold",
        "HC7. Tactical Orange",
        "HC8. Runner Cyan",
        "HC9. Racing Red"
    ] as Array<String>;

    // 7. 초침 디자인 (S1..S6)
    public static const SECOND_STYLE_NAMES = [
        "S1. Classic Needle",
        "S2. Lollipop Dot",
        "S3. Arrow Tip",
        "S4. Ring Counterweight",
        "S5. Lightning Bolt",
        "S6. Dual-Tone Racing"
    ] as Array<String>;

    // 8. AOD 전용 디자인 스타일 (A1..A5, 활성 테마와 독립)
    public static const AOD_STYLE_NAMES = [
        "A1. Dress Minimal",
        "A2. Night Lume Pilot",
        "A3. Bauhaus Ring",
        "A4. Vintage Amber",
        "A5. Tactical Radar"
    ] as Array<String>;

    public static function clampId(raw as Object?, maxExclusive as Number, fallback as Number) as Number {
        if (raw instanceof Number && raw >= 0 && raw < maxExclusive) {
            return raw;
        }
        return fallback;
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

    public static function loadLastAppliedPreset() as Number {
        try {
            var raw = Storage.getValue(LAST_PRESET_STORAGE_KEY);
            if (raw instanceof Number && raw >= 0 && raw < PRESET_DATA.size()) {
                return raw;
            }
        } catch (ex) {
        }
        return 0;
    }

    public static function saveLastAppliedPreset(presetId as Number) as Void {
        try {
            Storage.setValue(LAST_PRESET_STORAGE_KEY, presetId);
        } catch (ex) {
        }
    }

    // 프리셋 선택 시 11개 디자인·색상 항목을 모두 일괄 적용
    public static function applyPresetToProperties(presetId as Number) as Boolean {
        if (presetId < 1 || presetId >= PRESET_DATA.size()) {
            return false;
        }
        var p = PRESET_DATA[presetId];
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
            saveLastAppliedPreset(presetId);
            return true;
        } catch (ex) {
            return false;
        }
    }

    public static function matchesPreset(
        presetId as Number,
        dialId as Number,
        indexStyle as Number,
        indexColor as Number,
        subRing as Number,
        topTxt as Number,
        subTxt as Number,
        cornerTxt as Number,
        handStyle as Number,
        handCol as Number,
        secStyle as Number,
        accentCol as Number
    ) as Boolean {
        if (presetId < 1 || presetId >= PRESET_DATA.size()) {
            return false;
        }
        var p = PRESET_DATA[presetId];
        return (
            p[0] == dialId &&
            p[1] == indexStyle &&
            p[2] == indexColor &&
            p[3] == subRing &&
            p[4] == topTxt &&
            p[5] == subTxt &&
            p[6] == cornerTxt &&
            p[7] == handStyle &&
            p[8] == handCol &&
            p[9] == secStyle &&
            p[10] == accentCol
        );
    }
}
