import Toybox.Activity;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.UserProfile;
import Toybox.WatchUi;

// Full-screen data field: previous step, current step, next step, live value.
// Layout coordinates are for a 454 px screen and scaled by X().
class View extends WatchUi.DataField {
    hidden var mCur = null;
    hidden var mNext = null;
    hidden var mPrev = null;
    hidden var mHasWorkout = false;

    // Per-step accumulators, reset on every step change.
    hidden var mStepStartTimer = 0;
    hidden var mStepStartDist = 0.0;
    hidden var mHrSum = 0;
    hidden var mHrN = 0;
    hidden var mPwrSum = 0;
    hidden var mPwrN = 0;
    hidden var mNeedReset = true;

    hidden var mTimer = 0;
    hidden var mDist = 0.0;
    hidden var mSpeed = null;
    hidden var mHr = null;

    // Last SMOOTH_N live values for the colour, last POWER_BUF_N power samples for the average.
    hidden var mBuf as Array<Float> = [];
    hidden var mPwrBuf as Array<Number> = [];

    // Settings, refreshed in onLayout and onSettingsChanged.
    hidden var mTheme = null;
    hidden var mThemeId = -1;
    hidden var mSizeId = -1;
    hidden var mFs = 1.0;
    hidden var mPwrAvgS = Settings.DEF_POWER_AVG_S;
    hidden var mExactDetect = true;
    hidden var mImperial = false;
    hidden var mIs24h = true;

    hidden var mS = 1.0;
    hidden var mFTitle = Graphics.FONT_XTINY;
    hidden var mFLineA as Array<FontType> = [Graphics.FONT_XTINY];
    hidden var mFNameA as Array<FontType> = [Graphics.FONT_XTINY];
    hidden var mFLabel = Graphics.FONT_XTINY;
    hidden var mFBig = Graphics.FONT_NUMBER_MILD;
    hidden var mFBigSmall = Graphics.FONT_NUMBER_MILD;
    hidden var mFLive = Graphics.FONT_NUMBER_MILD;

    hidden var mStr as Dictionary<Symbol, String> = {};

    function initialize() {
        DataField.initialize();
        mTheme = new Theme(Settings.THEME_STANDARD);
        var r = Rez.Strings;
        var ids = {
            :prev => r.LblPrev, :next => r.LblNext, :last => r.LblLast, :target => r.LblTarget,
            :targetLine => r.LblTargetLine, :left => r.LblLeft, :leftKm => r.LblLeftKm,
            :leftM => r.LblLeftM, :leftMi => r.LblLeftMi, :since => r.LblSince,
            :avgStep => r.LblAvgStep, :now => r.LblNow, :pace => r.LblPace, :hr => r.LblHr,
            :power => r.LblPower, :open => r.LblOpen, :noWorkout => r.LblNoWorkout,
            :interval => r.IntInterval, :rest => r.IntRest, :warmup => r.IntWarmup,
            :cooldown => r.IntCooldown, :recovery => r.IntRecovery
        };
        var keys = ids.keys();
        for (var i = 0; i < keys.size(); i++) {
            mStr[keys[i]] = WatchUi.loadResource(ids[keys[i]]) as String;
        }
    }

    // ---------- Settings ----------

    function onLayout(dc) {
        mS = dc.getWidth() / 454.0;
        mThemeId = -1;
        mSizeId = -1;
        loadSettings();
    }

    function onSettingsChanged() {
        loadSettings();
    }

    hidden function loadSettings() {
        applyLook(Settings.theme(), Settings.size());
        mPwrAvgS = Settings.powerAvgS();
        mExactDetect = Settings.exactDetect();
        var ds = System.getDeviceSettings();
        mImperial = ds.paceUnits == System.UNIT_STATUTE;
        mIs24h = ds.is24Hour;
    }

    hidden function applyLook(theme, size) {
        if (theme != mThemeId) {
            mTheme = new Theme(theme);
            mThemeId = theme;
        }
        if (size != mSizeId) {
            mFs = Settings.SIZE_FACTORS[size];
            mSizeId = size;
            applyFonts();
        }
    }

    // Text is set larger than the number fonts; lines that do not fit fall back to the smaller sizes.
    hidden function applyFonts() {
        mFTitle = vectorFont(32, Graphics.FONT_XTINY);
        mFLineA = [vectorFont(26, Graphics.FONT_XTINY), vectorFont(22, Graphics.FONT_XTINY), vectorFont(19, Graphics.FONT_XTINY)];
        mFNameA = [vectorFont(30, Graphics.FONT_XTINY), vectorFont(26, Graphics.FONT_XTINY), vectorFont(22, Graphics.FONT_XTINY)];
        mFLabel = vectorFont(22, Graphics.FONT_XTINY);
        mFBig = vectorFont(66, Graphics.FONT_NUMBER_MILD);
        mFBigSmall = vectorFont(50, Graphics.FONT_NUMBER_MILD);
        mFLive = vectorFont(60, Graphics.FONT_NUMBER_MILD);
    }

    hidden function vectorFont(size, fallback) {
        if (Graphics has :getVectorFont) {
            var f = Graphics.getVectorFont({:face => "RobotoCondensedBold", :size => (size * mS * mFs + 0.5).toNumber()});
            if (f != null) {
                return f;
            }
        }
        return fallback;
    }

    // ---------- Step lifecycle ----------

    function onWorkoutStarted() {
        mPrev = null;
        mNeedReset = true;
    }

    function onTimerReset() {
        mPrev = null;
        mNeedReset = true;
    }

    function onWorkoutStepComplete() {
        if (mCur != null) {
            var avg = stepAverage(mCur.kind);
            mCur.avgText = Fmt.value(mCur.kind, avg, mImperial);
            mCur.avgColor = colorFor(mCur, avg, true);
            mPrev = mCur;
        }
        resetStep(Activity.getActivityInfo());
    }

    hidden function resetStep(info) {
        mStepStartTimer = (info != null && info.timerTime != null) ? info.timerTime : mTimer;
        mStepStartDist = (info != null && info.elapsedDistance != null) ? info.elapsedDistance : mDist;
        mHrSum = 0;
        mHrN = 0;
        mPwrSum = 0;
        mPwrN = 0;
        mBuf = [];
        mNeedReset = false;
    }

    // ---------- Data, called once per second ----------

    function compute(info) {
        if (Demo.enabled()) {
            Demo.fill(self);
            return;
        }
        mTimer = info.timerTime != null ? info.timerTime : 0;
        mDist = info.elapsedDistance != null ? info.elapsedDistance : 0.0;
        mSpeed = info.currentSpeed;
        mHr = info.currentHeartRate;
        var power = info.currentPower;
        if (power != null) {
            mPwrBuf.add(power);
            if (mPwrBuf.size() > POWER_BUF_N) {
                mPwrBuf = mPwrBuf.slice(1, null);
            }
        }

        mCur = null;
        mNext = null;
        mHasWorkout = false;
        if (Activity has :getCurrentWorkoutStep) {
            var ci = Activity.getCurrentWorkoutStep();
            if (ci != null) {
                mHasWorkout = true;
                var zones = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_RUNNING);
                var ftp = Settings.ftp();
                mCur = decode(ci, zones, ftp);
                if (DebugLog.enabled()) {
                    DebugLog.step(ci);
                }
                if (Activity has :getNextWorkoutStep) {
                    mNext = decode(Activity.getNextWorkoutStep(), zones, ftp);
                }
            }
        }

        if (mNeedReset) {
            resetStep(info);
        }

        if (info.timerState == Activity.TIMER_STATE_ON) {
            if (mHr != null) {
                mHrSum += mHr;
                mHrN += 1;
            }
            if (power != null) {
                mPwrSum += power;
                mPwrN += 1;
            }
            var v = liveValue(mCur != null ? mCur.kind : K_PACE);
            if (v != null) {
                mBuf.add(v.toFloat());
                if (mBuf.size() > SMOOTH_N) {
                    mBuf = mBuf.slice(1, null);
                }
            }
        }
    }

    hidden function decode(si, zones, ftp) {
        var d = Targets.decode(si, zones, ftp, mExactDetect);
        if (d != null && d.name == null) {
            d.name = intensityName(si.intensity);
        }
        return d;
    }

    hidden function intensityName(i) {
        if (i == Activity.WORKOUT_INTENSITY_REST) { return mStr[:rest]; }
        if (i == Activity.WORKOUT_INTENSITY_WARMUP) { return mStr[:warmup]; }
        if (i == Activity.WORKOUT_INTENSITY_COOLDOWN) { return mStr[:cooldown]; }
        if (i == Activity.WORKOUT_INTENSITY_RECOVERY) { return mStr[:recovery]; }
        return mStr[:interval];
    }

    hidden function liveValue(kind) {
        if (kind == K_HR) { return mHr; }
        if (kind == K_POWER) { return powerAvg(); }
        return mSpeed;
    }

    // Mean of the last mPwrAvgS samples.
    hidden function powerAvg() {
        var n = mPwrBuf.size();
        if (n == 0) {
            return null;
        }
        var k = n < mPwrAvgS ? n : mPwrAvgS;
        var s = 0.0;
        for (var i = n - k; i < n; i++) {
            s += mPwrBuf[i];
        }
        return (s / k + 0.5).toNumber();
    }

    hidden function smoothed() {
        if (mBuf.size() == 0) {
            return null;
        }
        var s = 0.0;
        for (var i = 0; i < mBuf.size(); i++) {
            s += mBuf[i];
        }
        return s / mBuf.size();
    }

    hidden function stepElapsedMs() {
        var e = mTimer - mStepStartTimer;
        return e > 0 ? e : 0;
    }

    hidden function stepAverage(kind) {
        if (kind == K_HR) {
            return mHrN > 0 ? mHrSum.toFloat() / mHrN : null;
        }
        if (kind == K_POWER) {
            return mPwrN > 0 ? mPwrSum.toFloat() / mPwrN : null;
        }
        var t = stepElapsedMs() / 1000.0;
        var d = mDist - mStepStartDist;
        if (t < 1.0 || d <= 0.0) {
            return null;
        }
        return d / t;
    }

    hidden function colorFor(step, v, ignoreGrace) {
        if (!ignoreGrace && stepElapsedMs() < GRACE_MS) {
            return mTheme.text;
        }
        var j = Judge.rate(step, v);
        if (j == null) {
            return mTheme.text;
        }
        return j == DIR_NONE ? mTheme.inRange : mTheme.outRange;
    }

    hidden function kindLabel(kind) {
        if (kind == K_HR) { return mStr[:hr]; }
        if (kind == K_POWER) { return mStr[:power] + " Ø" + mPwrAvgS + "S"; }
        return mStr[:pace];
    }

    // Demo state for store screenshots, see Demo.mc.
    function setDemoState(cur, prev, next, timerMs, distM, speed, hr) {
        mHasWorkout = true;
        mCur = cur;
        mPrev = prev;
        mNext = next;
        mStepStartTimer = 0;
        mStepStartDist = 0.0;
        mTimer = timerMs;
        mDist = distM;
        mSpeed = speed;
        mHr = hr;
        mBuf = [speed, speed, speed];
        mNeedReset = false;
    }

    function inColor() {
        return mTheme.inRange;
    }

    // ---------- Drawing ----------

    hidden function X(v) {
        return (v * mS + 0.5).toNumber();
    }

    // Draws coloured text pieces side by side, centred as a whole, in the largest font of
    // fonts that fits into maxW. segs: [[text, colour, font or null], ...].
    hidden function drawSegments(dc, cx, cy, fonts as Array<FontType>, maxW, segs as Array<Array>) {
        var font = fonts[fonts.size() - 1];
        var total = 0;
        for (var k = 0; k < fonts.size(); k++) {
            total = 0;
            for (var i = 0; i < segs.size(); i++) {
                total += dc.getTextWidthInPixels(segs[i][0], segs[i][2] != null ? segs[i][2] : fonts[k]);
            }
            font = fonts[k];
            if (total <= maxW) {
                break;
            }
        }
        var x = cx - total / 2;
        for (var i = 0; i < segs.size(); i++) {
            var f = segs[i][2] != null ? segs[i][2] : font;
            dc.setColor(segs[i][1], Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, cy, f, segs[i][0], Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            x += dc.getTextWidthInPixels(segs[i][0], f);
        }
    }

    hidden function drawArrow(dc, cx, cy, dir, size) {
        var h = size / 2;
        if (dir == DIR_UP) {
            dc.fillPolygon([[cx - h, cy + h / 2], [cx + h, cy + h / 2], [cx, cy - h / 2 - 2]]);
        } else if (dir == DIR_DOWN) {
            dc.fillPolygon([[cx - h, cy - h / 2], [cx + h, cy - h / 2], [cx, cy + h / 2 + 2]]);
        }
    }

    function onUpdate(dc) {
        var cx = dc.getWidth() / 2;
        var t = mTheme;

        var title = null;
        if (Demo.enabled()) {
            var look = Demo.look() as Array<Number>;
            applyLook(look[0], look[1]);
            t = mTheme;
            title = "13:37";
        }

        dc.setColor(t.text, t.bg);
        dc.clear();

        if (!mHasWorkout || mCur == null) {
            drawNoWorkout(dc, cx);
            return;
        }

        // Header: clock (the API exposes no workout name).
        if (title == null) {
            var ct = System.getClockTime();
            title = Fmt.clock(ct.hour, ct.min, mIs24h);
        }
        dc.setColor(t.dim, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, X(50), mFTitle, title, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        if (mPrev != null) {
            drawSegments(dc, cx, X(96), mFLineA, X(340), [
                [mStr[:prev] + "  ", t.dimmer, null],
                [mPrev.name + " " + Fmt.duration(mPrev, mImperial) + "   ", t.dim, null],
                ["Ø ", t.dim, null],
                [mPrev.avgText != null ? mPrev.avgText : "--", mPrev.avgColor, null]
            ]);
        }

        drawCurrent(dc);

        if (mNext != null) {
            drawSegments(dc, cx, X(310), mFLineA, X(390), [
                [mStr[:next] + "  ", t.dimmer, null],
                [mNext.name + " " + Fmt.duration(mNext, mImperial) + "   ", t.dim, null],
                [mStr[:targetLine] + " " + Fmt.goal(mNext, mStr[:open], mImperial), t.dim, null]
            ]);
        } else {
            drawSegments(dc, cx, X(310), mFLineA, X(390), [[mStr[:last], t.dimmer, null]]);
        }

        dc.setColor(t.track, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(X(117), X(334), X(220), 2);

        drawLive(dc, cx);
    }

    hidden function drawCurrent(dc) {
        var t = mTheme;
        var x0 = X(28);
        var y0 = X(120);
        var pw = X(398);
        var ph = X(168);
        var left = X(48);
        var right = X(406);

        dc.setColor(t.panel, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x0, y0, pw, ph, X(22));
        dc.setColor(t.border, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(x0, y0, pw, ph, X(22));
        dc.setPenWidth(1);

        // Name left, target right, in the largest name font that fits both.
        var goal = Fmt.goal(mCur, mStr[:open], mImperial);
        var nf = mFNameA[mFNameA.size() - 1];
        for (var k = 0; k < mFNameA.size(); k++) {
            nf = mFNameA[k];
            var need = dc.getTextWidthInPixels(mCur.name, nf) + X(14)
                + dc.getTextWidthInPixels(mStr[:target], mFLabel) + X(6) + dc.getTextWidthInPixels(goal, nf);
            if (need <= right - left) {
                break;
            }
        }
        dc.setColor(t.text, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, X(146), nf, mCur.name, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(right, X(146), nf, goal, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        var gw = dc.getTextWidthInPixels(goal, nf);
        dc.setColor(t.dim, Graphics.COLOR_TRANSPARENT);
        dc.drawText(right - gw - X(6), X(146), mFLabel, mStr[:target], Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);

        // Remaining time or distance, progress.
        var elapsedS = stepElapsedMs() / 1000.0;
        var remainText;
        var remainLabel = mStr[:left];
        var progress = null;
        var dur = mCur.durValue;
        if (mCur.durType == Activity.WORKOUT_STEP_DURATION_TIME && dur != null && dur > 0) {
            var rem = dur - elapsedS;
            remainText = Fmt.mmss(rem > 0 ? rem : 0);
            progress = elapsedS / dur;
        } else if (mCur.durType == Activity.WORKOUT_STEP_DURATION_DISTANCE && dur != null && dur > 0) {
            var done = mDist - mStepStartDist;
            var r = Fmt.remaining(dur - done, mImperial) as Array<String>;
            remainText = r[0];
            remainLabel = r[1].equals("km") ? mStr[:leftKm] : (r[1].equals("mi") ? mStr[:leftMi] : mStr[:leftM]);
            progress = done / dur;
        } else {
            remainText = Fmt.mmss(elapsedS);
            remainLabel = mStr[:since];
        }

        dc.setColor(t.dim, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, X(181), mFLabel, remainLabel, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(right, X(181), mFLabel, mStr[:avgStep], Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);

        var avgKind = mCur.kind == K_NONE ? K_PACE : mCur.kind;
        var avg = stepAverage(avgKind);
        var avgText = Fmt.value(avgKind, avg, mImperial);
        // h:mm:ss next to the average can be too wide for the big font.
        var bf = mFBig;
        if (dc.getTextWidthInPixels(remainText, bf) + dc.getTextWidthInPixels(avgText, bf) + X(20) > right - left) {
            bf = mFBigSmall;
        }
        dc.setColor(t.text, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, X(229), bf, remainText, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(colorFor(mCur, avg, false), Graphics.COLOR_TRANSPARENT);
        dc.drawText(right, X(229), bf, avgText, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);

        var by = X(268);
        var bw = right - left;
        dc.setColor(t.track, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(left, by, bw, X(8), X(4));
        if (progress != null) {
            if (progress > 1.0) { progress = 1.0; }
            if (progress < 0.0) { progress = 0.0; }
            var fw = (bw * progress).toNumber();
            if (fw > 0) {
                dc.setColor(t.text, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(left, by, fw, X(8), X(4));
            }
        }
    }

    hidden function drawLive(dc, cx) {
        var t = mTheme;
        var kind = mCur.kind == K_NONE ? K_PACE : mCur.kind;
        dc.setColor(t.dim, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, X(355), mFLabel, kindLabel(kind) + " " + mStr[:now], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var live = liveValue(kind);
        var text = Fmt.value(kind, live, mImperial);
        // Power is already averaged; pace and heart rate use the 10 s mean for the colour.
        var dir = Judge.rate(mCur, kind == K_POWER ? live : smoothed());
        var color = t.text;
        if (dir != null) {
            color = dir == DIR_NONE ? t.inRange : t.outRange;
        }
        var vy = X(399);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, vy, mFLive, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        if (dir == DIR_UP || dir == DIR_DOWN) {
            var tw = dc.getTextWidthInPixels(text, mFLive);
            drawArrow(dc, cx - tw / 2 - X(26 * mFs), vy, dir, X(26 * mFs));
        }
    }

    hidden function drawNoWorkout(dc, cx) {
        var t = mTheme;
        dc.setColor(t.dim, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, X(150), mFNameA[0], mStr[:noWorkout], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(cx, X(200), mFLabel, mStr[:pace] + " " + mStr[:now], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(t.text, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, X(250), mFLive, Fmt.paceText(mSpeed, mImperial), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(t.dim, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, X(320), mFLabel, mStr[:hr], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(t.text, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, X(360), mFNameA[0], mHr != null ? mHr.format("%d") : "--", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
