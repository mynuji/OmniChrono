import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// ============================================================================
// OmniChrono Dynamic Dial Renderer
// Renders customizable Dial Background + 8 Index/Numeral Designs (I1..I8) +
// 3 Recessed Subdials with Customizable Border Ring into a cached
// BufferedBitmap (or direct Dc fallback).
// ============================================================================
class DialRenderer {

    private static const ROMANS = [
        "XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"
    ] as Array<String>;

    private static const FLIEGER = [
        "60", "05", "10", "15", "20", "25", "30", "35", "40", "45", "50", "55"
    ] as Array<String>;

    private static const TOP_HOURS_ALL = [11, 0, 1] as Array<Number>;
    private static const TOP_HOURS_12 = [0] as Array<Number>;
    private static const TOP_HOURS_FLIEGER = [11, 1] as Array<Number>;

    public static function drawCustomDial(
        dc as Dc,
        w as Number,
        h as Number,
        cx as Number,
        cy as Number,
        r as Number,
        subR as Number,
        sub9X as Number,
        sub9Y as Number,
        sub3X as Number,
        sub3Y as Number,
        sub6X as Number,
        sub6Y as Number,
        dialId as Number,
        indexStyle as Number,
        indexColorId as Number,
        subRingId as Number,
        accentColor as Number,
        fontSmall as Graphics.FontType,
        fontMicro as Graphics.FontType,
        hasAntiAlias as Boolean,
        sub9Track as Number,
        sub3Track as Number,
        sub6Track as Number,
        uniPrimary as Number,
        uniMuted as Number
    ) as Void {
        if (hasAntiAlias) {
            dc.setAntiAlias(true);
        }

        var dialHex = ThemeConfig.getDialHex(dialId);
        var subBgHex = ThemeConfig.getSubdialBgHex(dialId);
        var idxHex = (uniPrimary >= 0) ? uniPrimary : ThemeConfig.getIndexColorHex(indexColorId);
        var ringHex = (uniMuted >= 0) ? uniMuted : ThemeConfig.getSubdialRingHex(subRingId);
        var effAccent = (uniPrimary >= 0) ? uniPrimary : accentColor;
        var isLight = ThemeConfig.isLightDial(dialId);

        // 1. 바탕화면 채우기 + 외곽 챕터 링
        dc.setColor(dialHex, dialHex);
        dc.clear();
        dc.fillCircle(cx, cy, r);

        var outerRimCol = isLight ? 0xB8C2CE : 0x262C36;
        dc.setColor(outerRimCol, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawCircle(cx, cy, r - 1);
        dc.setPenWidth(1);

        // 2. 시간·분 표시 눈금 / 숫자 디자인 (I1..I8)
        drawIndices(dc, cx, cy, r, indexStyle, idxHex, effAccent, uniMuted, isLight, fontSmall, fontMicro);

        // 3. 9시·3시·6시 서브다이얼 배경 + 커스텀 테두리 + 슬롯별 트랙 베이스 (0=숨김, 1=270°, 2=120°, 3=220°, 4=링만)
        var trackBgCol = isLight ? 0xB4BFCC : 0x222832;
        var innerBevelCol = isLight ? 0xC4CDD8 : 0x1A2028;

        drawSubdialSlotBase(dc, sub9X, sub9Y, subR, subBgHex, ringHex, innerBevelCol, trackBgCol, sub9Track);
        drawSubdialSlotBase(dc, sub3X, sub3Y, subR, subBgHex, ringHex, innerBevelCol, trackBgCol, sub3Track);
        drawSubdialSlotBase(dc, sub6X, sub6Y, subR, subBgHex, ringHex, innerBevelCol, trackBgCol, sub6Track);
        dc.setPenWidth(1);
    }

    private static function drawSubdialSlotBase(
        dc as Dc,
        sx as Number,
        sy as Number,
        subR as Number,
        bgHex as Number,
        ringHex as Number,
        innerBevelHex as Number,
        trackBgHex as Number,
        trackType as Number
    ) as Void {
        if (trackType <= 0) {
            return;
        }
        drawSubdialBase(dc, sx, sy, subR, bgHex, ringHex, innerBevelHex);
        if (trackType == 4) {
            return;
        }
        dc.setColor(trackBgHex, Graphics.COLOR_TRANSPARENT);
        if (trackType == 1) {
            var tR = (subR * 0.815f).toNumber();
            var tW = (subR * 0.060f).toNumber();
            if (tW < 2) { tW = 2; }
            dc.setPenWidth(tW);
            dc.drawArc(sx, sy, tR, Graphics.ARC_CLOCKWISE, 225, 315);
        } else if (trackType == 2) {
            var tR2 = (subR * 0.819f).toNumber();
            var tW2 = (subR * 0.052f).toNumber();
            if (tW2 < 2) { tW2 = 2; }
            dc.setPenWidth(tW2);
            dc.drawArc(sx, sy, tR2, Graphics.ARC_CLOCKWISE, 150, 30);
        } else if (trackType == 3) {
            var tR3 = (subR * 0.805f).toNumber();
            var tW3 = (subR * 0.048f).toNumber();
            if (tW3 < 2) { tW3 = 2; }
            dc.setPenWidth(tW3);
            dc.drawArc(sx, sy, tR3, Graphics.ARC_CLOCKWISE, 200, 340);
        }
        dc.setPenWidth(1);
    }

    private static function drawSubdialBase(
        dc as Dc,
        sx as Number,
        sy as Number,
        subR as Number,
        bgHex as Number,
        ringHex as Number,
        innerBevelHex as Number
    ) as Void {
        dc.setColor(bgHex, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(sx, sy, subR);

        // 안쪽 음각 링
        dc.setColor(innerBevelHex, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawCircle(sx, sy, (subR * 0.92f).toNumber());

        // 외곽 사용자 지정 테두리 링
        var ringW = (subR >= 55) ? 3 : 2;
        dc.setColor(ringHex, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(ringW);
        dc.drawCircle(sx, sy, subR);
        dc.setPenWidth(1);
    }

    private static function drawIndices(
        dc as Dc,
        cx as Number,
        cy as Number,
        r as Number,
        styleId as Number,
        idxHex as Number,
        accentColor as Number,
        uniMuted as Number,
        isLight as Boolean,
        fontSmall as Graphics.FontType,
        fontMicro as Graphics.FontType
    ) as Void {
        var rf = r.toFloat();
        var minorTickCol = (uniMuted >= 0) ? uniMuted : (isLight ? 0x8A94A3 : 0x525B68);

        // 1) 60분 미세 눈금 / 레일로드 트랙 (I8 미니멀 제외)
        if (styleId != 7) {
            if (styleId == 3) {
                // I4 로마 클래식: 이중 레일로드 링
                dc.setColor(minorTickCol, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(1);
                dc.drawCircle(cx, cy, (rf * 0.968f).toNumber());
                dc.drawCircle(cx, cy, (rf * 0.920f).toNumber());
            }

            for (var i = 0; i < 60; i++) {
                var isHour = ((i % 5) == 0);
                var rad = (i.toFloat() * 6.0f - 90.0f) * Math.PI.toFloat() / 180.0f;
                var cosA = Math.cos(rad).toFloat();
                var sinA = Math.sin(rad).toFloat();

                if (styleId == 3) {
                    var rIn = rf * 0.920f;
                    var rOut = rf * 0.968f;
                    dc.setColor(isHour ? idxHex : minorTickCol, Graphics.COLOR_TRANSPARENT);
                    dc.setPenWidth(isHour ? 2 : 1);
                    dc.drawLine(
                        cx + (cosA * rIn).toNumber(), cy + (sinA * rIn).toNumber(),
                        cx + (cosA * rOut).toNumber(), cy + (sinA * rOut).toNumber()
                    );
                } else if (!isHour || styleId == 1 || styleId == 5) {
                    var rIn2 = rf * (isHour ? 0.916f : 0.935f);
                    var rOut2 = rf * 0.972f;
                    dc.setColor(isHour ? idxHex : minorTickCol, Graphics.COLOR_TRANSPARENT);
                    dc.setPenWidth(isHour ? 2 : 1);
                    dc.drawLine(
                        cx + (cosA * rIn2).toNumber(), cy + (sinA * rIn2).toNumber(),
                        cx + (cosA * rOut2).toNumber(), cy + (sinA * rOut2).toNumber()
                    );
                }
            }
            dc.setPenWidth(1);
        }

        // 2) 12개 시 마커 / 숫자
        for (var h = 0; h < 12; h++) {
            var is12 = (h == 0);
            var isCard = ((h % 3) == 0);
            var ang = (h.toFloat() * 30.0f) * Math.PI.toFloat() / 180.0f; // 0 = 12시
            var col = is12 ? accentColor : idxHex;

            if (styleId == 0) {
                // I1: 바톤 클래식 (12시 역삼각 + 바톤)
                if (is12) {
                    drawRotatedPoly(dc, cx, cy, ang, [
                        [ 0.0f,         -rf * 0.880f ],
                        [ -rf * 0.042f, -rf * 0.970f ],
                        [  rf * 0.042f, -rf * 0.970f ]
                    ] as Array<Graphics.Point2D>, col);
                } else {
                    var hw = rf * (isCard ? 0.017f : 0.011f);
                    var top = -rf * 0.968f;
                    var bot = top + rf * (isCard ? 0.088f : 0.068f);
                    drawRotatedPoly(dc, cx, cy, ang, [
                        [-hw, top], [hw, top], [hw, bot], [-hw, bot]
                    ] as Array<Graphics.Point2D>, col);
                }
            } else if (styleId == 1) {
                // I2: 아라비아 전체 (1..12)
                var numStr = is12 ? "12" : h.format("%d");
                var nr = rf * ((h == 3 || h == 6 || h == 9) ? 0.872f : (is12 ? 0.862f : 0.842f));
                var f = (h == 3 || h == 6 || h == 9) ? fontMicro : fontSmall;
                drawRadialLabel(dc, cx, cy, ang, nr, numStr, f, col);
            } else if (styleId == 2) {
                // I3: 카디널 숫자 (12·3·6·9) + 바톤
                if (isCard) {
                    var numStr2 = is12 ? "12" : h.format("%d");
                    var nr2 = rf * (is12 ? 0.875f : 0.882f);
                    var f2 = is12 ? fontSmall : fontMicro;
                    drawRadialLabel(dc, cx, cy, ang, nr2, numStr2, f2, col);
                } else {
                    var hw2 = rf * 0.011f;
                    drawRotatedPoly(dc, cx, cy, ang, [
                        [-hw2, -rf * 0.966f], [hw2, -rf * 0.966f],
                        [hw2, -rf * 0.896f],  [-hw2, -rf * 0.896f]
                    ] as Array<Graphics.Point2D>, col);
                }
            } else if (styleId == 3) {
                // I4: 로마 클래식 (XII, I..XI)
                var nr3 = rf * ((h == 3 || h == 6 || h == 9) ? 0.865f : (is12 ? 0.848f : 0.835f));
                var f3 = (h == 3 || h == 6 || h == 9) ? fontMicro : fontSmall;
                drawRadialLabel(dc, cx, cy, ang, nr3, ROMANS[h], f3, col);
            } else if (styleId == 4) {
                // I5: 다이버 야광 (12시 대형 삼각 + 3/6/9 바 + 원형 도트)
                if (is12) {
                    drawRotatedPoly(dc, cx, cy, ang, [
                        [ 0.0f,         -rf * 0.860f ],
                        [ -rf * 0.056f, -rf * 0.968f ],
                        [  rf * 0.056f, -rf * 0.968f ]
                    ] as Array<Graphics.Point2D>, col);
                } else if (isCard) {
                    var hw3 = rf * 0.022f;
                    drawRotatedPoly(dc, cx, cy, ang, [
                        [-hw3, -rf * 0.965f], [hw3, -rf * 0.965f],
                        [hw3, -rf * 0.882f],  [-hw3, -rf * 0.882f]
                    ] as Array<Graphics.Point2D>, col);
                } else {
                    var dotR = (rf * 0.032f).toNumber();
                    if (dotR < 3) { dotR = 3; }
                    var px = cx + (Math.sin(ang) * rf * 0.916f).toNumber();
                    var py = cy - (Math.cos(ang) * rf * 0.916f).toNumber();
                    dc.setColor(col, Graphics.COLOR_TRANSPARENT);
                    dc.fillCircle(px, py, dotR);
                }
            } else if (styleId == 5) {
                // I6: 파일럿 플리거 (12시 삼각+양옆 도트, 05..55 분 숫자)
                if (is12) {
                    drawRotatedPoly(dc, cx, cy, 0.0f, [
                        [ 0.0f,         -rf * 0.966f ],
                        [ -rf * 0.044f, -rf * 0.882f ],
                        [  rf * 0.044f, -rf * 0.882f ]
                    ] as Array<Graphics.Point2D>, col);
                    var pDot = (rf * 0.016f).toNumber();
                    if (pDot < 2) { pDot = 2; }
                    dc.setColor(col, Graphics.COLOR_TRANSPARENT);
                    dc.fillCircle(cx - (rf * 0.072f).toNumber(), cy - (rf * 0.918f).toNumber(), pDot);
                    dc.fillCircle(cx + (rf * 0.072f).toNumber(), cy - (rf * 0.918f).toNumber(), pDot);
                } else {
                    var nr4 = rf * ((h == 3 || h == 6 || h == 9) ? 0.868f : 0.838f);
                    drawRadialLabel(dc, cx, cy, ang, nr4, FLIEGER[h], fontMicro, col);
                }
            } else if (styleId == 6) {
                // I7: 스포츠 쐐기 (Wedge)
                var wOut = rf * (isCard ? 0.024f : 0.018f);
                var wIn  = rf * (isCard ? 0.010f : 0.006f);
                var topY = -rf * 0.970f;
                var botY = topY + rf * (isCard ? 0.092f : 0.078f);
                drawRotatedPoly(dc, cx, cy, ang, [
                    [-wOut, topY], [wOut, topY], [wIn, botY], [-wIn, botY]
                ] as Array<Graphics.Point2D>, col);
            } else {
                // I8: 모던 미니멀 (카디널 슬림 바 + 미니 도트)
                if (isCard) {
                    var hw4 = rf * 0.012f;
                    drawRotatedPoly(dc, cx, cy, ang, [
                        [-hw4, -rf * 0.955f], [hw4, -rf * 0.955f],
                        [hw4, -rf * 0.892f],  [-hw4, -rf * 0.892f]
                    ] as Array<Graphics.Point2D>, col);
                } else {
                    var mDot = (rf * 0.018f).toNumber();
                    if (mDot < 2) { mDot = 2; }
                    var px2 = cx + (Math.sin(ang) * rf * 0.922f).toNumber();
                    var py2 = cy - (Math.cos(ang) * rf * 0.922f).toNumber();
                    dc.setColor(col, Graphics.COLOR_TRANSPARENT);
                    dc.fillCircle(px2, py2, mDot);
                }
            }
        }
    }

    // 상단 주간 거리 아크(144°..36°) 위에 겹치는 숫자형 시 표기(11/12/1시, I2/I3/I4/I6)만 무삼각함수·4점 아웃라인으로 고속 재출력
    public static function drawTopNumericOverlay(
        dc as Dc,
        cx as Number,
        cy as Number,
        r as Number,
        dialId as Number,
        styleId as Number,
        indexColorId as Number,
        accentColor as Number,
        uniPrimary as Number,
        fontSmall as Graphics.FontType,
        fontMicro as Graphics.FontType
    ) as Void {
        if (styleId != 1 && styleId != 2 && styleId != 3 && styleId != 5) {
            return;
        }
        var rf = r.toFloat();
        var dialHex = ThemeConfig.getDialHex(dialId);
        var idxHex = (uniPrimary >= 0) ? uniPrimary : ThemeConfig.getIndexColorHex(indexColorId);
        var effAccent = (uniPrimary >= 0) ? uniPrimary : accentColor;
        var hx = (r >= 180) ? 2 : 1;

        var hours = TOP_HOURS_ALL;
        if (styleId == 2) {
            hours = TOP_HOURS_12;
        } else if (styleId == 5) {
            hours = TOP_HOURS_FLIEGER;
        }

        for (var i = 0; i < hours.size(); i++) {
            var h = hours[i];
            var is12 = (h == 0);
            var sinA = is12 ? 0.0f : ((h == 1) ? 0.5f : -0.5f);
            var cosA = is12 ? 1.0f : 0.8660254f;
            var col = is12 ? effAccent : idxHex;
            var text = "";
            var nr = rf * 0.842f;
            var f = fontSmall;

            if (styleId == 1) {
                text = is12 ? "12" : h.format("%d");
                nr = rf * (is12 ? 0.862f : 0.842f);
            } else if (styleId == 2) {
                text = "12";
                nr = rf * 0.875f;
            } else if (styleId == 3) {
                text = ROMANS[h];
                nr = rf * (is12 ? 0.848f : 0.835f);
            } else {
                text = FLIEGER[h];
                nr = rf * 0.838f;
                f = fontMicro;
            }
            var px = cx + (sinA * nr).toNumber();
            var py = cy - (cosA * nr).toNumber();
            drawLabelWithHalo(dc, px, py, text, f, col, dialHex, hx);
        }
    }

    private static function drawLabelWithHalo(
        dc as Dc,
        px as Number,
        py as Number,
        text as String,
        font as Graphics.FontType,
        col as Number,
        haloCol as Number,
        hx as Number
    ) as Void {
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(haloCol, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px - hx, py - 1, font, text, just);
        dc.drawText(px + hx, py - 1, font, text, just);
        dc.drawText(px - hx, py + 1, font, text, just);
        dc.drawText(px + hx, py + 1, font, text, just);

        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px, py, font, text, just);
    }

    private static function drawRadialLabel(
        dc as Dc,
        cx as Number,
        cy as Number,
        angFrom12 as Float,
        radius as Float,
        text as String,
        font as Graphics.FontType,
        col as Number
    ) as Void {
        var px = cx + (Math.sin(angFrom12) * radius).toNumber();
        var py = cy - (Math.cos(angFrom12) * radius).toNumber();
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px, py, font, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private static function drawRotatedPoly(
        dc as Dc,
        cx as Number,
        cy as Number,
        angle as Float,
        pts as Array<Graphics.Point2D>,
        col as Number
    ) as Void {
        var cosA = Math.cos(angle);
        var sinA = Math.sin(angle);
        var out = new Array<Graphics.Point2D>[pts.size()];
        for (var i = 0; i < pts.size(); i++) {
            var px = pts[i][0].toFloat();
            var py = pts[i][1].toFloat();
            out[i] = [
                (px * cosA - py * sinA + cx).toNumber(),
                (px * sinA + py * cosA + cy).toNumber()
            ];
        }
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(out);
    }
}
