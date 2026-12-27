import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// ============================================================================
// OmniChrono Custom Hand Renderer (Zero-Allocation 8Hz Battery-Optimized)
// - 8 Hour & Minute Hand Styles (H1..H8) with automatic light/dark dial metal
//   adaptation, soft drop shadows, and Super-LumiNova cores
// - 6 Second Hand Styles (S1..S6)
// - Static normalized float templates + reusable scratch polygon buffers:
//   ZERO heap allocations per frame during 8Hz smooth sweep.
// ============================================================================
class HandRenderer {

    // 8Hz 핫루프 절전용 그림자 RGBA 색상 캐시
    private static var _shadowFillCol as Number? = null;
    private static var _shadowStrokeCol as Number? = null;

    // 정점 개수별 재사용 스크래치 폴리곤 버퍼 (최초 사용 시 1회만 할당, 이후 8Hz 무할당 인플레이스 갱신)
    private static var _buf3 as Array<Graphics.Point2D>? = null;
    private static var _buf4 as Array<Graphics.Point2D>? = null;
    private static var _buf5 as Array<Graphics.Point2D>? = null;
    private static var _buf7 as Array<Graphics.Point2D>? = null;
    private static var _buf8 as Array<Graphics.Point2D>? = null;
    private static var _buf11 as Array<Graphics.Point2D>? = null;

    // 정규화 바늘 폴리곤 템플릿 [x0, y0, x1, y1, ...] (x *= halfW, y *= length)
    private static const T_H1_L     = [-0.55f, 0.14f, -0.90f, -0.18f, -0.98f, -0.54f, -0.52f, -0.54f, -0.36f, -0.14f] as Array<Float>;
    private static const T_H1_R     = [ 0.55f, 0.14f,  0.36f, -0.14f,  0.52f, -0.54f,  0.98f, -0.54f,  0.90f, -0.18f] as Array<Float>;
    private static const T_H1_TIP   = [-0.98f, -0.52f, -1.00f, -0.78f, 0.00f, -1.00f,  1.00f, -0.78f,  0.98f, -0.52f] as Array<Float>;
    private static const T_H1_LUME  = [-0.54f, -0.56f, -0.56f, -0.80f, 0.00f, -0.94f,  0.56f, -0.80f,  0.54f, -0.56f] as Array<Float>;

    private static const T_H2_L     = [ 0.00f, 0.14f, -1.15f, -0.08f,  0.00f, -1.00f] as Array<Float>;
    private static const T_H2_R     = [ 0.00f, 0.14f,  1.15f, -0.08f,  0.00f, -1.00f] as Array<Float>;

    private static const T_H3_SHAFT = [-0.56f, 0.14f, -0.56f, -0.88f,  0.00f, -1.00f,  0.56f, -0.88f,  0.56f,  0.14f] as Array<Float>;
    private static const T_H3_MLUME = [-0.28f, -0.16f, -0.28f, -0.82f, 0.28f, -0.82f,  0.28f, -0.16f] as Array<Float>;

    private static const T_H4_SHAFT = [-0.54f, 0.14f, -0.54f, -0.94f,  0.54f, -0.94f,  0.54f,  0.14f] as Array<Float>;
    private static const T_H4_MLUME = [-0.30f, -0.16f, -0.30f, -0.86f, 0.30f, -0.86f,  0.30f, -0.16f] as Array<Float>;

    private static const T_H5_OUT   = [
        -0.45f, 0.14f, -0.50f, -0.28f, -1.25f, -0.48f, -1.15f, -0.66f, -0.42f, -0.82f,
         0.00f, -1.00f, 0.42f, -0.82f,  1.15f, -0.66f,  1.25f, -0.48f,  0.50f, -0.28f,  0.45f, 0.14f
    ] as Array<Float>;
    private static const T_H5_LUME  = [
        -0.24f, -0.32f, -0.82f, -0.49f, -0.74f, -0.64f, -0.20f, -0.77f,
         0.20f, -0.77f,  0.74f, -0.64f,  0.82f, -0.49f,  0.24f, -0.32f
    ] as Array<Float>;

    private static const T_H6_OUT   = [-0.64f, 0.14f, -0.64f, -1.00f,  0.64f, -1.00f,  0.64f,  0.14f] as Array<Float>;
    private static const T_H6_LUME  = [-0.32f, -0.14f, -0.32f, -0.90f, 0.32f, -0.90f,  0.32f, -0.14f] as Array<Float>;

    private static const T_H7_OUT   = [-0.68f, 0.14f, -0.68f, -0.74f, -0.22f, -0.78f,  0.00f, -1.00f, 0.22f, -0.78f, 0.68f, -0.74f, 0.68f, 0.14f] as Array<Float>;
    private static const T_H7_LUME  = [-0.32f, -0.14f, -0.32f, -0.68f, 0.32f, -0.68f,  0.32f, -0.14f] as Array<Float>;

    private static const T_H8_HOUT  = [-0.52f, 0.14f, -0.52f, -0.66f, -1.55f, -0.66f,  0.00f, -1.00f, 1.55f, -0.66f, 0.52f, -0.66f, 0.52f, 0.14f] as Array<Float>;
    private static const T_H8_HLUME = [ 0.00f, -0.91f, -0.96f, -0.70f, 0.96f, -0.70f] as Array<Float>;
    private static const T_H8_MOUT  = [-0.54f, 0.14f, -0.54f, -0.74f,  0.00f, -1.00f,  0.54f, -0.74f, 0.54f, 0.14f] as Array<Float>;
    private static const T_H8_MLUME = [-0.26f, -0.16f, -0.26f, -0.76f, 0.26f, -0.76f,  0.26f, -0.16f] as Array<Float>;

    // 초침 템플릿 (x *= rf, y *= len)
    private static const T_S3_ARROW = [ 0.00f, -1.00f, -0.040f, -0.82f, 0.040f, -0.82f] as Array<Float>;
    private static const T_S5_BOLT  = [
        0.00f, 0.246073f, 0.00f, -0.16f, -0.046f, -0.30f, 0.046f, -0.44f,
       -0.046f, -0.58f,   0.036f, -0.72f, 0.00f, -0.82f,  0.00f, -1.00f
    ] as Array<Float>;

    // ========================================================================
    // 시침 / 분침 8종 렌더링 (8Hz 무할당 스크래치 버퍼 + 인플레이스 그림자/본체)
    // ========================================================================
    public static function drawHand(
        dc as Dc,
        cx as Number,
        cy as Number,
        angle as Float,
        length as Float,
        halfW as Float,
        styleId as Number,
        handColorId as Number,
        isMinute as Boolean,
        isLightDial as Boolean,
        shadowDx as Number,
        shadowDy as Number,
        hasCreateColor as Boolean,
        hasSetFill as Boolean,
        uniPrimary as Number,
        uniDark as Number
    ) as Void {
        var metalLight = (uniPrimary >= 0) ? uniPrimary : ThemeConfig.getHandMetalLight(handColorId, isLightDial);
        var metalDark  = (uniDark >= 0)    ? uniDark    : ThemeConfig.getHandMetalDark(handColorId, isLightDial);
        var lumeCol    = (uniPrimary >= 0) ? uniPrimary : (isLightDial ? 0xC8F098 : 0xC8F4A4);

        var cosA = Math.cos(angle).toFloat();
        var sinA = Math.sin(angle).toFloat();

        if (styleId == 0) {
            // H1: Skeleton Sword
            drawTmplShadowFill(dc, T_H1_L,    halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
            drawTmplShadowFill(dc, T_H1_R,    halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalDark,  hasCreateColor, hasSetFill);
            drawTmplShadowFill(dc, T_H1_TIP,  halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
            drawTmplFill(dc,       T_H1_LUME, halfW, length, cosA, sinA, cx, cy, lumeCol);

        } else if (styleId == 1) {
            // H2: Dauphine Faceted
            drawTmplShadowFill(dc, T_H2_L, halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
            drawTmplShadowFill(dc, T_H2_R, halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalDark,  hasCreateColor, hasSetFill);

        } else if (styleId == 2) {
            // H3: Mercedes Diver
            drawTmplShadowFill(dc, T_H3_SHAFT, halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
            if (!isMinute) {
                var my = -length * 0.62f;
                var mcx = cx + (-my * sinA).toNumber();
                var mcy = cy + (my * cosA).toNumber();
                var mr = (halfW * 1.48f).toNumber();
                if (mr < 6) { mr = 6; }

                setShadowFill(dc, hasCreateColor, hasSetFill);
                dc.fillCircle(mcx + shadowDx, mcy + shadowDy, mr);

                dc.setColor(metalLight, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(mcx, mcy, mr);
                dc.setColor(lumeCol, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(mcx, mcy, (mr * 74) / 100);

                // 3분할 메르세데스 스포크 (cosA/sinA 회전 공식 활용으로 추가 삼각함수 호출 제거)
                var sr = mr.toFloat() * 0.78f;
                var kSin1 = -0.5f * sinA + 0.8660254f * cosA;
                var kCos1 = -0.5f * cosA - 0.8660254f * sinA;
                var kSin2 = -0.5f * sinA - 0.8660254f * cosA;
                var kCos2 = -0.5f * cosA + 0.8660254f * sinA;
                dc.setColor(metalDark, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(2);
                dc.drawLine(mcx, mcy, mcx + (sinA * sr).toNumber(),  mcy - (cosA * sr).toNumber());
                dc.drawLine(mcx, mcy, mcx + (kSin1 * sr).toNumber(), mcy - (kCos1 * sr).toNumber());
                dc.drawLine(mcx, mcy, mcx + (kSin2 * sr).toNumber(), mcy - (kCos2 * sr).toNumber());
                dc.setPenWidth(1);
            } else {
                drawTmplFill(dc, T_H3_MLUME, halfW, length, cosA, sinA, cx, cy, lumeCol);
            }

        } else if (styleId == 3) {
            // H4: Snowflake Sport
            drawTmplShadowFill(dc, T_H4_SHAFT, halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
            if (!isMinute) {
                var sy = -length * 0.68f;
                var sr = halfW * 1.48f;
                drawDiamondInPlace(dc, sy, sr, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, true, hasCreateColor, hasSetFill);
                drawDiamondInPlace(dc, sy, sr * 0.68f, cosA, sinA, cx, cy, 0, 0, lumeCol, false, false, false);
            } else {
                drawTmplFill(dc, T_H4_MLUME, halfW, length, cosA, sinA, cx, cy, lumeCol);
            }

        } else if (styleId == 4) {
            // H5: Cathedral Vintage
            drawTmplShadowFill(dc, T_H5_OUT,  halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
            drawTmplFill(dc,       T_H5_LUME, halfW, length, cosA, sinA, cx, cy, lumeCol);

        } else if (styleId == 5) {
            // H6: Modern Baton
            drawTmplShadowFill(dc, T_H6_OUT,  halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
            drawTmplFill(dc,       T_H6_LUME, halfW, length, cosA, sinA, cx, cy, lumeCol);

        } else if (styleId == 6) {
            // H7: Syringe Chrono
            drawTmplShadowFill(dc, T_H7_OUT,  halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
            drawTmplFill(dc,       T_H7_LUME, halfW, length, cosA, sinA, cx, cy, lumeCol);

        } else {
            // H8: Broad Arrow
            if (!isMinute) {
                drawTmplShadowFill(dc, T_H8_HOUT,  halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
                drawTmplFill(dc,       T_H8_HLUME, halfW, length, cosA, sinA, cx, cy, lumeCol);
            } else {
                drawTmplShadowFill(dc, T_H8_MOUT,  halfW, length, cosA, sinA, cx, cy, shadowDx, shadowDy, metalLight, hasCreateColor, hasSetFill);
                drawTmplFill(dc,       T_H8_MLUME, halfW, length, cosA, sinA, cx, cy, lumeCol);
            }
        }
    }

    // ========================================================================
    // 초침 6종 렌더링 (S1..S6, 8Hz 무할당)
    // ========================================================================
    public static function drawSecondHand(
        dc as Dc,
        cx as Number,
        cy as Number,
        r as Number,
        angle as Float,
        styleId as Number,
        accentColor as Number,
        isLightDial as Boolean,
        hasCreateColor as Boolean,
        hasSetStroke as Boolean,
        hasSetFill as Boolean
    ) as Void {
        var sinA = Math.sin(angle).toFloat();
        var cosA = Math.cos(angle).toFloat();
        var rf = r.toFloat();
        var len  = rf * 0.955f;
        var tail = rf * 0.235f;
        var penW = (r >= 180) ? 3 : 2;

        var xTail = cx - (sinA * tail).toNumber();
        var yTail = cy + (cosA * tail).toNumber();
        var xTip  = cx + (sinA * len).toNumber();
        var yTip  = cy - (cosA * len).toNumber();

        if (styleId == 0) {
            // S1: Classic Needle
            setShadowStroke(dc, hasCreateColor, hasSetStroke);
            dc.setPenWidth(penW);
            dc.drawLine(xTail + 2, yTail + 3, xTip + 2, yTip + 3);
            dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(xTail, yTail, xTip, yTip);
            dc.setPenWidth(1);

        } else if (styleId == 1) {
            // S2: Lollipop Dot
            var dotDist = len * 0.74f;
            var dx = cx + (sinA * dotDist).toNumber();
            var dy = cy - (cosA * dotDist).toNumber();
            var dotR = (rf * 0.044f).toNumber();
            if (dotR < 4) { dotR = 4; }

            setShadowStroke(dc, hasCreateColor, hasSetStroke);
            dc.setPenWidth(penW);
            dc.drawLine(xTail + 2, yTail + 3, xTip + 2, yTip + 3);
            setShadowFill(dc, hasCreateColor, hasSetFill);
            dc.fillCircle(dx + 2, dy + 3, dotR);

            dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(xTail, yTail, xTip, yTip);
            dc.fillCircle(dx, dy, dotR);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(dx, dy, (dotR * 55) / 100);
            dc.setPenWidth(1);

        } else if (styleId == 2) {
            // S3: Arrow Tip (무할당 스크래치 버퍼 사용)
            var xNeck = cx + (sinA * (len * 0.84f)).toNumber();
            var yNeck = cy - (cosA * (len * 0.84f)).toNumber();

            setShadowStroke(dc, hasCreateColor, hasSetStroke);
            dc.setPenWidth(penW);
            dc.drawLine(xTail + 2, yTail + 3, xNeck + 2, yNeck + 3);
            dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(xTail, yTail, xNeck, yNeck);
            drawTmplShadowFill(dc, T_S3_ARROW, rf, len, cosA, sinA, cx, cy, 2, 3, accentColor, hasCreateColor, hasSetFill);
            dc.setPenWidth(1);

        } else if (styleId == 3) {
            // S4: Ring Counterweight
            var xShortTail = cx - (sinA * (tail * 0.52f)).toNumber();
            var yShortTail = cy + (cosA * (tail * 0.52f)).toNumber();
            var ringDist = tail * 0.85f;
            var rx = cx - (sinA * ringDist).toNumber();
            var ry = cy + (cosA * ringDist).toNumber();
            var ringR = (rf * 0.048f).toNumber();
            if (ringR < 4) { ringR = 4; }

            setShadowStroke(dc, hasCreateColor, hasSetStroke);
            dc.setPenWidth(penW);
            dc.drawLine(xShortTail + 2, yShortTail + 3, xTip + 2, yTip + 3);
            dc.drawCircle(rx + 2, ry + 3, ringR);

            dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(xShortTail, yShortTail, xTip, yTip);
            dc.drawCircle(rx, ry, ringR);
            dc.setPenWidth(1);

        } else if (styleId == 4) {
            // S5: Lightning Bolt (무할당 스크래치 버퍼 사용)
            var rotPt = fillBufFromTmpl(T_S5_BOLT, rf, len, cosA, sinA, cx, cy);
            var nBolt = rotPt.size() - 1;

            setShadowStroke(dc, hasCreateColor, hasSetStroke);
            dc.setPenWidth(penW);
            for (var i = 0; i < nBolt; i++) {
                dc.drawLine(rotPt[i][0] + 2, rotPt[i][1] + 3, rotPt[i + 1][0] + 2, rotPt[i + 1][1] + 3);
            }
            dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
            for (var j = 0; j < nBolt; j++) {
                dc.drawLine(rotPt[j][0], rotPt[j][1], rotPt[j + 1][0], rotPt[j + 1][1]);
            }
            dc.setPenWidth(1);

        } else {
            // S6: Dual-Tone Racing Tip
            var xSplit = cx + (sinA * (len * 0.72f)).toNumber();
            var ySplit = cy - (cosA * (len * 0.72f)).toNumber();
            var shaftCol = isLightDial ? 0x1F2937 : 0xE2E8F0;

            setShadowStroke(dc, hasCreateColor, hasSetStroke);
            dc.setPenWidth(penW);
            dc.drawLine(xTail + 2, yTail + 3, xTip + 2, yTip + 3);

            dc.setColor(shaftCol, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(xTail, yTail, xSplit, ySplit);

            dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(penW + 1);
            dc.drawLine(xSplit, ySplit, xTip, yTip);
            dc.setPenWidth(1);
        }
    }

    // ========================================================================
    // 무할당 스크래치 버퍼 & 인플레이스 회전/그림자 헬퍼
    // ========================================================================
    private static function allocPolyBuf(n as Number) as Array<Graphics.Point2D> {
        var arr = new Array<Graphics.Point2D>[n];
        for (var i = 0; i < n; i++) {
            arr[i] = [0, 0];
        }
        return arr;
    }

    private static function getPolyBuf(n as Number) as Array<Graphics.Point2D> {
        if (n == 3) {
            if (_buf3 == null) { _buf3 = allocPolyBuf(3); }
            return _buf3 as Array<Graphics.Point2D>;
        }
        if (n == 4) {
            if (_buf4 == null) { _buf4 = allocPolyBuf(4); }
            return _buf4 as Array<Graphics.Point2D>;
        }
        if (n == 5) {
            if (_buf5 == null) { _buf5 = allocPolyBuf(5); }
            return _buf5 as Array<Graphics.Point2D>;
        }
        if (n == 7) {
            if (_buf7 == null) { _buf7 = allocPolyBuf(7); }
            return _buf7 as Array<Graphics.Point2D>;
        }
        if (n == 8) {
            if (_buf8 == null) { _buf8 = allocPolyBuf(8); }
            return _buf8 as Array<Graphics.Point2D>;
        }
        if (_buf11 == null) { _buf11 = allocPolyBuf(11); }
        return _buf11 as Array<Graphics.Point2D>;
    }

    private static function fillBufFromTmpl(
        tmpl as Array<Float>,
        sx as Float,
        sy as Float,
        cosA as Float,
        sinA as Float,
        ox as Number,
        oy as Number
    ) as Array<Graphics.Point2D> {
        var n = tmpl.size() / 2;
        var buf = getPolyBuf(n);
        for (var i = 0; i < n; i++) {
            var px = tmpl[i * 2] * sx;
            var py = tmpl[i * 2 + 1] * sy;
            var pt = buf[i];
            pt[0] = (px * cosA - py * sinA + ox).toNumber();
            pt[1] = (px * sinA + py * cosA + oy).toNumber();
        }
        return buf;
    }

    private static function drawTmplFill(
        dc as Dc,
        tmpl as Array<Float>,
        sx as Float,
        sy as Float,
        cosA as Float,
        sinA as Float,
        ox as Number,
        oy as Number,
        col as Number
    ) as Void {
        var buf = fillBufFromTmpl(tmpl, sx, sy, cosA, sinA, ox, oy);
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(buf);
    }

    private static function drawTmplShadowFill(
        dc as Dc,
        tmpl as Array<Float>,
        sx as Float,
        sy as Float,
        cosA as Float,
        sinA as Float,
        ox as Number,
        oy as Number,
        sdx as Number,
        sdy as Number,
        col as Number,
        hasCreateColor as Boolean,
        hasSetFill as Boolean
    ) as Void {
        var buf = fillBufFromTmpl(tmpl, sx, sy, cosA, sinA, ox + sdx, oy + sdy);
        setShadowFill(dc, hasCreateColor, hasSetFill);
        dc.fillPolygon(buf);

        var n = buf.size();
        for (var i = 0; i < n; i++) {
            var pt = buf[i];
            pt[0] = pt[0] - sdx;
            pt[1] = pt[1] - sdy;
        }
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(buf);
    }

    private static function drawDiamondInPlace(
        dc as Dc,
        sy as Float,
        sr as Float,
        cosA as Float,
        sinA as Float,
        cx as Number,
        cy as Number,
        sdx as Number,
        sdy as Number,
        col as Number,
        withShadow as Boolean,
        hasCreateColor as Boolean,
        hasSetFill as Boolean
    ) as Void {
        var ox = withShadow ? (cx + sdx) : cx;
        var oy = withShadow ? (cy + sdy) : cy;
        var buf = getPolyBuf(4);

        var p0 = buf[0];
        p0[0] = (-(sy - sr) * sinA + ox).toNumber();
        p0[1] = ( (sy - sr) * cosA + oy).toNumber();

        var p1 = buf[1];
        p1[0] = ( sr * cosA - sy * sinA + ox).toNumber();
        p1[1] = ( sr * sinA + sy * cosA + oy).toNumber();

        var p2 = buf[2];
        p2[0] = (-(sy + sr) * sinA + ox).toNumber();
        p2[1] = ( (sy + sr) * cosA + oy).toNumber();

        var p3 = buf[3];
        p3[0] = (-sr * cosA - sy * sinA + ox).toNumber();
        p3[1] = (-sr * sinA + sy * cosA + oy).toNumber();

        if (withShadow) {
            setShadowFill(dc, hasCreateColor, hasSetFill);
            dc.fillPolygon(buf);
            for (var i = 0; i < 4; i++) {
                var pt = buf[i];
                pt[0] = pt[0] - sdx;
                pt[1] = pt[1] - sdy;
            }
        }
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(buf);
    }

    private static function setShadowFill(dc as Dc, hasCreateColor as Boolean, hasSetFill as Boolean) as Void {
        if (hasCreateColor && hasSetFill) {
            var c = _shadowFillCol;
            if (c == null) {
                c = Graphics.createColor(95, 0, 0, 0);
                _shadowFillCol = c;
            }
            dc.setFill(c);
        } else {
            dc.setColor(0x101215, Graphics.COLOR_TRANSPARENT);
        }
    }

    private static function setShadowStroke(dc as Dc, hasCreateColor as Boolean, hasSetStroke as Boolean) as Void {
        if (hasCreateColor && hasSetStroke) {
            var c = _shadowStrokeCol;
            if (c == null) {
                c = Graphics.createColor(110, 0, 0, 0);
                _shadowStrokeCol = c;
            }
            dc.setStroke(c);
        } else {
            dc.setColor(0x101215, Graphics.COLOR_TRANSPARENT);
        }
    }
}
