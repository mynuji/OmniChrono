import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// ============================================================================
// OmniChrono Lightweight Vector Menu Icons (Zero-PNG, All 72 Devices Safe)
// - ColorSwatchDrawable  : Solid circle / Subdial ring / Two-tone hand metal / Auto-contrast split
// - PresetSwatchDrawable : Mini watch-face preview emblem for P0..P8
// - DesignGlyphDrawable  : Crisp vector glyphs for Index (I1..I8), Hands (H1..H8), Second (S1..S6)
// ============================================================================

(:iconMenu)
class ColorSwatchDrawable extends WatchUi.Drawable {

    private var _mode as Symbol;    // :solid, :ring, :duotone
    private var _colorA as Number;  // -1 = Auto Contrast
    private var _colorB as Number;  // Secondary color for :duotone or inner bg for :ring

    function initialize(mode as Symbol, colorA as Number, colorB as Number) {
        Drawable.initialize({});
        _mode = mode;
        _colorA = colorA;
        _colorB = colorB;
    }

    function draw(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = ((w < h) ? w : h) / 2 - 3;
        if (r < 6) { r = 6; }

        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        if (_colorA < 0) {
            // Auto Contrast: 반반 분할(다크/라이트) 심볼
            dc.setColor(0x1E293B, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, r);
            dc.setColor(0xF8FAFC, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([
                [ cx, cy - r ],
                [ cx + r, cy - r ],
                [ cx + r, cy + r ],
                [ cx, cy + r ]
            ] as Array<Graphics.Point2D>);
            // 원형 클립 대신 외곽 링으로 깔끔하게 마감
            dc.setColor(0x000000, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(3);
            dc.drawCircle(cx, cy, r + 2);
            dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawCircle(cx, cy, r);
            dc.setPenWidth(1);
            return;
        }

        if (_mode == :ring) {
            // 서브다이얼 테두리: 내부 디스크 + 굵은 외곽 링
            dc.setColor(_colorB, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, r - 2);
            var ringW = (r >= 14) ? 4 : 3;
            dc.setColor(_colorA, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(ringW);
            dc.drawCircle(cx, cy, r - 1);
            dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawCircle(cx, cy, r + 1);
        } else if (_mode == :duotone) {
            // 시침·분침 투톤 메탈 스와치 (밝은 면 + 어두운 면)
            dc.setColor(_colorA, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, r);
            dc.setColor(_colorB, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx + (r / 4), cy + (r / 4), (r * 62) / 100);
            dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawCircle(cx, cy, r);
            dc.setPenWidth(1);
        } else {
            // 단색 원형 스와치 + 중립 대비 외곽 테두리 (화이트/블랙 모두 시인성 보장)
            dc.setColor(_colorA, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, r);
            dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawCircle(cx, cy, r);
            dc.setPenWidth(1);
        }
    }
}

(:iconMenu)
class PresetSwatchDrawable extends WatchUi.Drawable {

    private var _presetId as Number;
    private var _dialId as Number = 0;
    private var _idxColId as Number = 1;
    private var _ringId as Number = 0;
    private var _handCol as Number = 0;
    private var _secCol as Number = 0xFF6600;

    function initialize(presetId as Number) {
        Drawable.initialize({});
        _presetId = presetId;
        var p = ThemeConfig.loadPresetRow(presetId);
        if (p != null) {
            _dialId   = p[0];
            _idxColId = p[2];
            _ringId   = p[3];
            _handCol  = p[8];
            _secCol   = p[10];
        }
    }

    function draw(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = ((w < h) ? w : h) / 2 - 2;
        if (r < 7) { r = 7; }

        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        if (_presetId < 1 || _presetId >= ThemeConfig.PRESET_COUNT) {
            // P0. Custom: 4색 팔레트 도트 심볼
            dc.setColor(0x1E293B, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, r);
            dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawCircle(cx, cy, r);
            var d = (r * 42) / 100;
            var dr = (r * 24) / 100;
            if (dr < 2) { dr = 2; }
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx - d, cy - d, dr);
            dc.setColor(0x00BFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx + d, cy - d, dr);
            dc.setColor(0xF8FAFC, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx - d, cy + d, dr);
            dc.setColor(0x2ED573, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx + d, cy + d, dr);
            return;
        }

        var isLight = ThemeConfig.isLightDial(_dialId);

        // 1. 미니 다이얼 바탕
        dc.setColor(ThemeConfig.getDialHex(_dialId), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);

        // 2. 눈금 색상 외곽 링
        dc.setColor(ThemeConfig.getIndexColorHex(_idxColId), Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawCircle(cx, cy, r);

        // 3. 6시 미니 서브다이얼 링
        var subR = (r * 28) / 100;
        if (subR < 3) { subR = 3; }
        dc.setColor(ThemeConfig.getSubdialRingHex(_ringId), Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawCircle(cx, cy + (r * 46) / 100, subR);

        // 4. 10:10 미니 시침·분침
        dc.setColor(ThemeConfig.getHandMetalLight(_handCol, isLight), Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(cx, cy, cx - (r * 45) / 100, cy - (r * 28) / 100);
        dc.drawLine(cx, cy, cx + (r * 58) / 100, cy - (r * 36) / 100);

        // 5. 미니 초침 & 중앙 도트
        dc.setColor(_secCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawLine(cx, cy, cx + (r * 42) / 100, cy + (r * 52) / 100);
        dc.fillCircle(cx, cy, 2);
    }
}

(:iconMenu)
class DesignGlyphDrawable extends WatchUi.Drawable {

    private var _kind as Symbol; // :index, :hand, :second
    private var _styleId as Number;

    function initialize(kind as Symbol, styleId as Number) {
        Drawable.initialize({});
        _kind = kind;
        _styleId = styleId;
    }

    function draw(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = ((w < h) ? w : h) / 2 - 2;
        if (r < 7) { r = 7; }

        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        // 어두운 원형 배지 베이스
        dc.setColor(0x141820, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);
        dc.setColor(0x475569, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawCircle(cx, cy, r);

        if (_kind == :index) {
            drawIndexGlyph(dc, cx, cy, r);
        } else if (_kind == :hand) {
            drawHandGlyph(dc, cx, cy, r);
        } else if (_kind == :aod) {
            drawAodGlyph(dc, cx, cy, r);
        } else {
            drawSecondGlyph(dc, cx, cy, r);
        }
    }

    private function drawIndexGlyph(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        var rim = r - 3;
        if (_styleId == 0) {
            // I1: Baton Classic (12시 삼각 + 3/6/9 바톤)
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx, cy - rim + 5], [cx - 3, cy - rim], [cx + 3, cy - rim]] as Array<Graphics.Point2D>);
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawLine(cx + rim - 5, cy, cx + rim, cy);
            dc.drawLine(cx, cy + rim - 5, cx, cy + rim);
            dc.drawLine(cx - rim, cy, cx - rim + 5, cy);
        } else if (_styleId == 1) {
            // I2: Arabic Full ("12")
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, cy, Graphics.FONT_XTINY, "12", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else if (_styleId == 2) {
            // I3: Cardinal (12 + 3/9 바)
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, cy - 1, Graphics.FONT_XTINY, "12", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(0xCBD5E1, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawLine(cx - rim, cy, cx - rim + 4, cy);
            dc.drawLine(cx + rim - 4, cy, cx + rim, cy);
        } else if (_styleId == 3) {
            // I4: Roman ("XII" + 내부 링)
            dc.setColor(0x64748B, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(cx, cy, rim);
            dc.setColor(0xE6C275, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, cy, Graphics.FONT_XTINY, "XII", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else if (_styleId == 4) {
            // I5: Diver (12시 대형 삼각 + 야광 원형 도트)
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx, cy - rim + 6], [cx - 4, cy - rim], [cx + 4, cy - rim]] as Array<Graphics.Point2D>);
            dc.setColor(0xB4EE96, Graphics.COLOR_TRANSPARENT);
            var d = (rim * 68) / 100;
            dc.fillCircle(cx + d, cy - d / 2, 2);
            dc.fillCircle(cx - d, cy - d / 2, 2);
            dc.fillCircle(cx + d, cy + d / 2, 2);
            dc.fillCircle(cx - d, cy + d / 2, 2);
            dc.fillCircle(cx, cy + rim - 3, 2);
        } else if (_styleId == 5) {
            // I6: Flieger ("60")
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, cy, Graphics.FONT_XTINY, "60", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else if (_styleId == 6) {
            // I7: Sport Wedge (4방향 쐐기)
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx - 3, cy - rim], [cx + 3, cy - rim], [cx + 1, cy - rim + 6], [cx - 1, cy - rim + 6]] as Array<Graphics.Point2D>);
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx + rim, cy - 3], [cx + rim, cy + 3], [cx + rim - 6, cy + 1], [cx + rim - 6, cy - 1]] as Array<Graphics.Point2D>);
            dc.fillPolygon([[cx - rim, cy - 3], [cx - rim, cy + 3], [cx - rim + 6, cy + 1], [cx - rim + 6, cy - 1]] as Array<Graphics.Point2D>);
            dc.fillPolygon([[cx - 3, cy + rim], [cx + 3, cy + rim], [cx + 1, cy + rim - 6], [cx - 1, cy + rim - 6]] as Array<Graphics.Point2D>);
        } else {
            // I8: Minimalist Dots
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy - rim + 2, 2);
            dc.setColor(0xCBD5E1, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx + rim - 2, cy, 2);
            dc.fillCircle(cx, cy + rim - 2, 2);
            dc.fillCircle(cx - rim + 2, cy, 2);
        }
        dc.setPenWidth(1);
    }

    private function drawHandGlyph(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        // 중앙 하단에서 12시 방향으로 뻗은 굵은 클로즈업 바늘 실루엣
        var topY = cy - r + 3;
        var botY = cy + r - 4;
        var midY = cy;
        var hw = (r * 24) / 100;
        if (hw < 3) { hw = 3; }

        if (_styleId == 0) {
            // H1: Skeleton Sword
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawLine(cx - hw + 1, botY, cx - hw, midY - 1);
            dc.drawLine(cx + hw - 1, botY, cx + hw, midY - 1);
            dc.fillPolygon([[cx - hw, midY], [cx, topY], [cx + hw, midY]] as Array<Graphics.Point2D>);
            dc.setColor(0xC8F4A4, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx - hw + 2, midY - 1], [cx, topY + 3], [cx + hw - 2, midY - 1]] as Array<Graphics.Point2D>);
        } else if (_styleId == 1) {
            // H2: Dauphine Faceted
            dc.setColor(0xF1F5F9, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx, botY], [cx - hw - 1, midY + 2], [cx, topY]] as Array<Graphics.Point2D>);
            dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx, botY], [cx + hw + 1, midY + 2], [cx, topY]] as Array<Graphics.Point2D>);
        } else if (_styleId == 2) {
            // H3: Mercedes Diver
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 2, topY + 2, 4, botY - topY - 2);
            var mr = hw + 2;
            dc.fillCircle(cx, midY - 2, mr);
            dc.setColor(0xC8F4A4, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, midY - 2, mr - 2);
            dc.setColor(0x1E293B, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawLine(cx, midY - 2, cx, midY - 2 - mr + 2);
            dc.drawLine(cx, midY - 2, cx - mr + 3, midY + mr - 4);
            dc.drawLine(cx, midY - 2, cx + mr - 3, midY + mr - 4);
        } else if (_styleId == 3) {
            // H4: Snowflake Sport
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 2, topY + 2, 4, botY - topY - 2);
            var sr = hw + 2;
            dc.fillPolygon([[cx, midY - 2 - sr], [cx + sr, midY - 2], [cx, midY - 2 + sr], [cx - sr, midY - 2]] as Array<Graphics.Point2D>);
            dc.setColor(0xC8F4A4, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx, midY - sr], [cx + sr - 2, midY - 2], [cx, midY - 4 + sr], [cx - sr + 2, midY - 2]] as Array<Graphics.Point2D>);
        } else if (_styleId == 4) {
            // H5: Cathedral
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([
                [cx - 2, botY], [cx - hw - 2, midY], [cx - 2, topY + 4], [cx, topY],
                [cx + 2, topY + 4], [cx + hw + 2, midY], [cx + 2, botY]
            ] as Array<Graphics.Point2D>);
            dc.setColor(0xC8F4A4, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, midY, hw - 1);
        } else if (_styleId == 5) {
            // H6: Modern Baton
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - hw + 1, topY + 1, (hw - 1) * 2, botY - topY - 1);
            dc.setColor(0xC8F4A4, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 1, topY + 3, 2, botY - topY - 6);
        } else if (_styleId == 6) {
            // H7: Syringe Chrono
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - hw + 1, midY - 3, (hw - 1) * 2, botY - midY + 3);
            dc.setPenWidth(2);
            dc.drawLine(cx, midY - 3, cx, topY);
            dc.setColor(0xC8F4A4, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 1, midY - 1, 2, botY - midY - 2);
        } else {
            // H8: Broad Arrow
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 2, midY - 2, 4, botY - midY + 2);
            dc.fillPolygon([[cx, topY], [cx - hw - 3, midY], [cx + hw + 3, midY]] as Array<Graphics.Point2D>);
            dc.setColor(0xC8F4A4, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx, topY + 3], [cx - hw, midY - 2], [cx + hw, midY - 2]] as Array<Graphics.Point2D>);
        }
        dc.setPenWidth(1);
    }

    private function drawSecondGlyph(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        var topY = cy - r + 4;
        var botY = cy + r - 4;
        dc.setPenWidth(2);

        if (_styleId == 0) {
            // S1: Classic Needle
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(cx, botY, cx, topY);
            dc.fillCircle(cx, cy + 2, 2);
        } else if (_styleId == 1) {
            // S2: Lollipop Dot
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(cx, botY, cx, topY);
            dc.fillCircle(cx, topY + 5, 4);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, topY + 5, 2);
        } else if (_styleId == 2) {
            // S3: Arrow Tip
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(cx, botY, cx, topY + 5);
            dc.fillPolygon([[cx, topY], [cx - 4, topY + 7], [cx + 4, topY + 7]] as Array<Graphics.Point2D>);
        } else if (_styleId == 3) {
            // S4: Ring Counterweight
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(cx, botY - 5, cx, topY);
            dc.drawCircle(cx, botY - 2, 3);
        } else if (_styleId == 4) {
            // S5: Lightning Bolt
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(cx, botY, cx, cy + 4);
            dc.drawLine(cx, cy + 4, cx - 4, cy);
            dc.drawLine(cx - 4, cy, cx + 4, cy - 4);
            dc.drawLine(cx + 4, cy - 4, cx, topY);
        } else {
            // S6: Dual-Tone Racing
            dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(cx, botY, cx, cy - 2);
            dc.setColor(0xFF6600, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(3);
            dc.drawLine(cx, cy - 2, cx, topY);
        }
        dc.setPenWidth(1);
    }

    private function drawAodGlyph(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        // 순수 블랙 AMOLED AOD 미니어처 미리보기 아이콘 (A1..A5)
        var innerR = r - 1;
        dc.setColor(0x000000, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, innerR);

        var rim = r - 3;
        var accentCol = 0x9E5824;
        var hrCol = 0x808A98;
        var mnCol = 0x909AA8;
        if (_styleId == 1) {
            accentCol = 0x58A668; hrCol = 0x6A7A70; mnCol = 0x58A668;
        } else if (_styleId == 2) {
            accentCol = 0x967F4E; hrCol = 0x967F4E; mnCol = 0x8892A2;
        } else if (_styleId == 3) {
            accentCol = 0xA46A2C; hrCol = 0x96622B; mnCol = 0xA87032;
        } else if (_styleId == 4) {
            accentCol = 0x3296B8; hrCol = 0x728290; mnCol = 0x8598A8;
        }

        // 외곽 링 / 브래킷 포인트
        dc.setColor(accentCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        if (_styleId == 2) {
            dc.drawCircle(cx, cy, rim);
        } else if (_styleId == 4) {
            dc.drawArc(cx, cy, rim - 1, Graphics.ARC_CLOCKWISE, 125, 55);
            dc.drawArc(cx, cy, rim - 1, Graphics.ARC_CLOCKWISE, 305, 235);
        }
        // 12시 마커
        dc.setPenWidth(2);
        dc.drawLine(cx, cy - rim, cx, cy - rim + 4);
        // 10:10 미니 1px 시침·분침
        dc.setPenWidth(1);
        dc.setColor(hrCol, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, cy, cx - (rim * 50) / 100, cy - (rim * 30) / 100);
        dc.setColor(mnCol, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, cy, cx + (rim * 64) / 100, cy - (rim * 38) / 100);
        // 중앙 링
        dc.setColor(accentCol, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, 2);
    }
}
