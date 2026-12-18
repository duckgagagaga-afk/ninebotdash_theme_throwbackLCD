// Copyright (c) 2026 @duckgagagaga-afk
// SPDX-License-Identifier: GPL-3.0-only
// Self-contained monochrome backlit segment-LCD theme for NinebotDash v1.7+

import Foundation

// @ninebot-theme
// id: throwback_lcd
// version: 1.0.0
// minAppVersion: 1.7.0
// name: 复古单色液晶
// shortTag: 复古液晶
// subtitle: 三时段白背光LCD · 48段弧形功率 · 极简导航与天气
// description: 专为 5 寸屏 (848×480) 打造的复古白背光单色段码液晶仪表主题：还原导光板背光梯度、玻璃视差投影、ITO 电极鬼影与微磨砂质感；按日出日落自动切换白天/傍晚/夜间三套光学参数；集成 10 段弧形电量、高辨识大号车速、左侧极简转向导航、右侧单色天气（夜间自动切弯月）、48 段垂直切格弧形功率条、实时电压/挡位、续航、闪烁冒号时钟及右下胎压气温。
// author: @duckgagagaga-afk
// authorUrl: https://github.com/duckgagagaga-afk
// license: GPL-3.0-only
// appearance: dark
// brands: ninebot
// screens: 5inch
// tags: mechanical, minimal, navigation
// entry: drawThrowbackLcdTheme
// reactive: false
// navigation: true
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// requiresNinebotBLE: false
// customWallpaper: false

// MARK: - Optical Parameters & Runtime State

private struct TbOptics {
    let bl: Double
    let tint: Double
    let amb: Double
    let parallax: Double
    let ghostAmt: Double
    let bgCenter: DashColor
    let bgMid: DashColor
    let bgEdge: DashColor
    let activeInk: DashColor
    let activeAlpha: Double
    let ghostInk: DashColor
    let ghostAlpha: Double
    let shadowInk: DashColor
    let shadowAlpha: Double
    let spillColor: DashColor
    let spillStrength: Double
}

private final class TbRuntimeState {
    var initialized: Bool = false
    var ch: [Double] = []
}

private final class TbAssets {
    var outerBezel: DashPath = DashPath()
    var innerGlass: DashPath = DashPath()
    var batBars: [DashPath] = []
    var pwrFrame: DashPath = DashPath()
    var pwrBlocks: [DashPath] = []
    var mainUnitSegs: [DashPath] = []
    var wideUnitSegs: [DashPath] = []
    var speed2Segs: [DashPath] = []
    var speed3Segs: [DashPath] = []
    var rangeSegs: [DashPath] = []
    var timeSegs: [DashPath] = []
    var pwrDigitSegs: [DashPath] = []
    var voltDigitSegs: [DashPath] = []
    var tpmsFSegs: [DashPath] = []
    var tpmsRSegs: [DashPath] = []
    var tempSegs: [DashPath] = []
    var triUp: DashPath = DashPath()
    var triDown: DashPath = DashPath()
    var divCenter: DashPath = DashPath()
    var divRight: DashPath = DashPath()
    var staticLabels: DashPath = DashPath()
    var tpmsFLabel: DashPath = DashPath()
    var tpmsRLabel: DashPath = DashPath()
    var tempCLabel: DashPath = DashPath()
    var gearBoxGhost: DashPath = DashPath()
    var gearCutouts: [DashPath] = []
    var ghostMainFill: DashPath = DashPath()
    var ghostSpeed2Fill: DashPath = DashPath()
    var ghostSpeed3Fill: DashPath = DashPath()
    var ghostTpmsFill: DashPath = DashPath()
    var ghostTempFill: DashPath = DashPath()
    var unitGlyphs: [DashPath] = []
    var unitAdvs: [Double] = []
    var wxCloudFgDay: DashPath = DashPath()
    var wxCloudHaloDayClip: DashPath = DashPath()
    var wxCloudFgOvercast: DashPath = DashPath()
    var wxCloudHaloOvercastClip: DashPath = DashPath()
    var wxCloudBackOvercast: DashPath = DashPath()
    var wxCloudRain: DashPath = DashPath()
    var wxCloudThunder: DashPath = DashPath()
    var wxCloudSnow: DashPath = DashPath()
    var wxCloudFog: DashPath = DashPath()
    var wxSunCoreMain: DashPath = DashPath()
    var wxSunCorePeek: DashPath = DashPath()
    var wxCrescentNight: DashPath = DashPath()
    var wxCrescentCloudy: DashPath = DashPath()
    var wxBolt: DashPath = DashPath()
    var navFills: [DashPath] = []
    var navStrokeGroups: [[DashPath]] = []
    var navStrokeWidths: [[Double]] = []
}

private func tbMixRGB(_ r1: Double, _ g1: Double, _ b1: Double, _ r2: Double, _ g2: Double, _ b2: Double, _ t: Double) -> DashColor {
    let k = dClamp(t, 0.0, 1.0)
    return rgba(
        r1 + (r2 - r1) * k,
        g1 + (g2 - g1) * k,
        b1 + (b2 - b1) * k,
        1.0
    )
}

private func tbBuildOptics(_ blPct: Double, _ tintPct: Double, _ amb: Double, _ parallaxPct: Double, _ ghostPct: Double) -> TbOptics {
    let bl = dClamp(blPct / 100.0, 0.0, 1.0)
    let tint = dClamp(tintPct / 100.0, 0.0, 1.0)
    let parallax = dClamp(parallaxPct / 100.0, 0.0, 1.0)
    let ghostAmt = dClamp(ghostPct / 100.0, 0.0, 1.0)

    let lumDrive = dClamp(bl * 0.94 + amb * 0.18, 0.10, 1.0)
    let neutralBg = tbMixRGB(74.0, 80.0, 84.0, 233.0, 236.0, 238.0, lumDrive)
    let iceBg = tbMixRGB(56.0, 78.0, 96.0, 176.0, 212.0, 236.0, lumDrive)
    let dayBase = tbMixRGB(194.0, 205.0, 203.0, 182.0, 205.0, 214.0, tint * 0.65)

    var bgCenter = mixColor(neutralBg, iceBg, tint)
    if amb > 0.01 {
        bgCenter = mixColor(bgCenter, dayBase, amb * 0.84)
    }

    let edgeDrop = dLerp(24.0, 34.0, amb * 0.6 + (1.0 - bl) * 0.4)
    let bgMid = rgba(
        dMax(0.0, bgCenter.r - (edgeDrop * 0.36 + tint * 5.0)),
        dMax(0.0, bgCenter.g - (edgeDrop * 0.30 + tint * 2.0)),
        dMax(0.0, bgCenter.b - (edgeDrop * 0.22)),
        1.0
    )
    let bgEdge = rgba(
        dMax(0.0, bgCenter.r - (edgeDrop + tint * 10.0)),
        dMax(0.0, bgCenter.g - (edgeDrop * 0.85 + tint * 5.0)),
        dMax(0.0, bgCenter.b - (edgeDrop * 0.65)),
        1.0
    )

    let nightInk = tbMixRGB(22.0, 26.0, 31.0, 21.0, 48.0, 76.0, tint * 0.92)
    let dayInk = tbMixRGB(54.0, 63.0, 69.0, 48.0, 66.0, 82.0, tint * 0.65)
    let activeInk = mixColor(nightInk, dayInk, amb * 0.90)
    let activeAlpha = dLerp(0.95, 0.86, amb * 0.68 + bl * 0.10)

    let ghostInk = tbMixRGB(40.0, 48.0, 56.0, 28.0, 62.0, 92.0, tint * 0.82)
    let ghostAlpha = 0.010 + ghostAmt * 0.092

    let shadowInk = tbMixRGB(16.0, 20.0, 26.0, 14.0, 34.0, 54.0, tint * 0.78)
    let shadowAlpha = parallax * dLerp(0.24, 0.36, amb)

    let spillColor = tbMixRGB(224.0, 232.0, 238.0, 156.0, 208.0, 245.0, tint * 0.88)
    let spillStrength = dClamp(bl * (1.0 - amb * 0.92), 0.0, 1.0)

    return TbOptics(
        bl: bl, tint: tint, amb: amb, parallax: parallax, ghostAmt: ghostAmt,
        bgCenter: bgCenter, bgMid: bgMid, bgEdge: bgEdge,
        activeInk: activeInk, activeAlpha: activeAlpha,
        ghostInk: ghostInk, ghostAlpha: ghostAlpha,
        shadowInk: shadowInk, shadowAlpha: shadowAlpha,
        spillColor: spillColor, spillStrength: spillStrength
    )
}

// 3 Time-of-Day Optical Presets:
//   Day  (08:00-16:59): backlight 0%,  tint 0%,  parallax 100%, ghost 25%, amb 1.00
//   Dusk (07:00-07:59 & 17:00-17:59): backlight 40%, tint 15%, parallax 100%, ghost 30%, amb 0.30
//   Night (18:00-06:59): backlight 80%, tint 40%, parallax 100%, ghost 60%, amb 0.00
private let gTbOptDay = tbBuildOptics(0.0, 0.0, 1.0, 100.0, 25.0)
private let gTbOptDusk = tbBuildOptics(40.0, 15.0, 0.30, 100.0, 30.0)
private let gTbOptNight = tbBuildOptics(80.0, 40.0, 0.0, 100.0, 60.0)

// MARK: - Precomputed Concentric Contours, Battery Bars & 48-Slice Power Bar

private func tbBuildOuterBezel() -> DashPath {
    let p = DashPath()
    p.moveTo(2.0, 454.0)
    p.lineTo(2.0, 168.5)
    p.lineTo(2.33, 160.27)
    p.lineTo(3.3, 152.09)
    p.lineTo(4.93, 144.01)
    p.lineTo(7.18, 136.08)
    p.lineTo(10.06, 128.36)
    p.lineTo(13.54, 120.89)
    p.lineTo(17.6, 113.72)
    p.lineTo(22.22, 106.89)
    p.lineTo(27.36, 100.45)
    p.lineTo(32.99, 94.44)
    p.lineTo(39.09, 88.89)
    p.lineTo(45.6, 83.84)
    p.lineTo(52.5, 79.32)
    p.lineTo(59.73, 75.37)
    p.lineTo(67.24, 71.99)
    p.lineTo(75.01, 69.23)
    p.lineTo(82.97, 67.09)
    p.lineTo(91.07, 65.58)
    p.lineTo(106.4, 63.44)
    p.lineTo(121.75, 61.45)
    p.lineTo(137.11, 59.63)
    p.lineTo(152.5, 57.96)
    p.lineTo(167.9, 56.45)
    p.lineTo(183.32, 55.09)
    p.lineTo(198.75, 53.9)
    p.lineTo(214.2, 52.87)
    p.lineTo(229.65, 51.99)
    p.lineTo(245.11, 51.27)
    p.lineTo(260.58, 50.72)
    p.lineTo(276.05, 50.32)
    p.lineTo(291.52, 50.08)
    p.lineTo(307.0, 50.0)
    p.lineTo(322.48, 50.08)
    p.lineTo(337.95, 50.32)
    p.lineTo(353.42, 50.72)
    p.lineTo(368.89, 51.27)
    p.lineTo(384.35, 51.99)
    p.lineTo(399.8, 52.87)
    p.lineTo(415.25, 53.9)
    p.lineTo(430.68, 55.09)
    p.lineTo(446.1, 56.45)
    p.lineTo(461.5, 57.96)
    p.lineTo(476.89, 59.63)
    p.lineTo(492.25, 61.45)
    p.lineTo(507.6, 63.44)
    p.lineTo(522.93, 65.58)
    p.lineTo(531.03, 67.09)
    p.lineTo(538.99, 69.23)
    p.lineTo(546.76, 71.99)
    p.lineTo(554.27, 75.37)
    p.lineTo(561.5, 79.32)
    p.lineTo(568.4, 83.84)
    p.lineTo(574.91, 88.89)
    p.lineTo(581.01, 94.44)
    p.lineTo(586.64, 100.45)
    p.lineTo(591.78, 106.89)
    p.lineTo(596.4, 113.72)
    p.lineTo(600.46, 120.89)
    p.lineTo(603.94, 128.36)
    p.lineTo(606.82, 136.08)
    p.lineTo(609.07, 144.01)
    p.lineTo(610.7, 152.09)
    p.lineTo(611.67, 160.27)
    p.lineTo(612.0, 168.5)
    p.lineTo(612.0, 260.0)
    p.lineTo(612.12, 261.56)
    p.lineTo(612.49, 263.09)
    p.lineTo(613.09, 264.54)
    p.lineTo(613.91, 265.88)
    p.lineTo(614.93, 267.07)
    p.lineTo(616.12, 268.09)
    p.lineTo(617.46, 268.91)
    p.lineTo(618.91, 269.51)
    p.lineTo(620.44, 269.88)
    p.lineTo(622.0, 270.0)
    p.lineTo(828.0, 270.0)
    p.lineTo(830.82, 270.22)
    p.lineTo(833.56, 270.88)
    p.lineTo(836.17, 271.96)
    p.lineTo(838.58, 273.44)
    p.lineTo(840.73, 275.27)
    p.lineTo(842.56, 277.42)
    p.lineTo(844.04, 279.83)
    p.lineTo(845.12, 282.44)
    p.lineTo(845.78, 285.18)
    p.lineTo(846.0, 288.0)
    p.lineTo(846.0, 454.0)
    p.lineTo(845.7, 457.75)
    p.lineTo(844.83, 461.42)
    p.lineTo(843.38, 464.9)
    p.lineTo(841.42, 468.11)
    p.lineTo(838.97, 470.97)
    p.lineTo(836.11, 473.42)
    p.lineTo(832.9, 475.38)
    p.lineTo(829.42, 476.83)
    p.lineTo(825.75, 477.7)
    p.lineTo(822.0, 478.0)
    p.lineTo(26.0, 478.0)
    p.lineTo(22.25, 477.7)
    p.lineTo(18.58, 476.83)
    p.lineTo(15.1, 475.38)
    p.lineTo(11.89, 473.42)
    p.lineTo(9.03, 470.97)
    p.lineTo(6.58, 468.11)
    p.lineTo(4.62, 464.9)
    p.lineTo(3.17, 461.42)
    p.lineTo(2.3, 457.75)
    p.close()
    return p
}

private func tbBuildInnerGlass() -> DashPath {
    let p = DashPath()
    p.moveTo(6.0, 454.0)
    p.lineTo(6.0, 168.5)
    p.lineTo(6.31, 160.59)
    p.lineTo(7.25, 152.72)
    p.lineTo(8.81, 144.95)
    p.lineTo(10.98, 137.33)
    p.lineTo(13.75, 129.9)
    p.lineTo(17.1, 122.72)
    p.lineTo(21.0, 115.82)
    p.lineTo(25.44, 109.26)
    p.lineTo(30.38, 103.07)
    p.lineTo(35.8, 97.28)
    p.lineTo(41.66, 91.95)
    p.lineTo(47.93, 87.1)
    p.lineTo(54.55, 82.75)
    p.lineTo(61.5, 78.95)
    p.lineTo(68.74, 75.71)
    p.lineTo(76.2, 73.05)
    p.lineTo(83.85, 70.99)
    p.lineTo(91.64, 69.54)
    p.lineTo(106.93, 67.4)
    p.lineTo(122.24, 65.42)
    p.lineTo(137.57, 63.6)
    p.lineTo(152.91, 61.94)
    p.lineTo(168.27, 60.43)
    p.lineTo(183.65, 59.08)
    p.lineTo(199.04, 57.89)
    p.lineTo(214.44, 56.86)
    p.lineTo(229.85, 55.99)
    p.lineTo(245.27, 55.27)
    p.lineTo(260.7, 54.71)
    p.lineTo(276.13, 54.32)
    p.lineTo(291.56, 54.08)
    p.lineTo(307.0, 54.0)
    p.lineTo(322.44, 54.08)
    p.lineTo(337.87, 54.32)
    p.lineTo(353.3, 54.71)
    p.lineTo(368.73, 55.27)
    p.lineTo(384.15, 55.99)
    p.lineTo(399.56, 56.86)
    p.lineTo(414.96, 57.89)
    p.lineTo(430.35, 59.08)
    p.lineTo(445.73, 60.43)
    p.lineTo(461.09, 61.94)
    p.lineTo(476.43, 63.6)
    p.lineTo(491.76, 65.42)
    p.lineTo(507.07, 67.4)
    p.lineTo(522.36, 69.54)
    p.lineTo(530.15, 70.99)
    p.lineTo(537.8, 73.05)
    p.lineTo(545.26, 75.71)
    p.lineTo(552.5, 78.95)
    p.lineTo(559.45, 82.75)
    p.lineTo(566.07, 87.1)
    p.lineTo(572.34, 91.95)
    p.lineTo(578.2, 97.28)
    p.lineTo(583.62, 103.07)
    p.lineTo(588.56, 109.26)
    p.lineTo(593.0, 115.82)
    p.lineTo(596.9, 122.72)
    p.lineTo(600.25, 129.9)
    p.lineTo(603.02, 137.33)
    p.lineTo(605.19, 144.95)
    p.lineTo(606.75, 152.72)
    p.lineTo(607.69, 160.59)
    p.lineTo(608.0, 168.5)
    p.lineTo(608.0, 260.0)
    p.lineTo(608.17, 262.19)
    p.lineTo(608.69, 264.33)
    p.lineTo(609.53, 266.36)
    p.lineTo(610.67, 268.23)
    p.lineTo(612.1, 269.9)
    p.lineTo(613.77, 271.33)
    p.lineTo(615.64, 272.47)
    p.lineTo(617.67, 273.31)
    p.lineTo(619.81, 273.83)
    p.lineTo(622.0, 274.0)
    p.lineTo(828.0, 274.0)
    p.lineTo(830.19, 274.17)
    p.lineTo(832.33, 274.69)
    p.lineTo(834.36, 275.53)
    p.lineTo(836.23, 276.67)
    p.lineTo(837.9, 278.1)
    p.lineTo(839.33, 279.77)
    p.lineTo(840.47, 281.64)
    p.lineTo(841.31, 283.67)
    p.lineTo(841.83, 285.81)
    p.lineTo(842.0, 288.0)
    p.lineTo(842.0, 454.0)
    p.lineTo(841.75, 457.13)
    p.lineTo(841.02, 460.18)
    p.lineTo(839.82, 463.08)
    p.lineTo(838.18, 465.76)
    p.lineTo(836.14, 468.14)
    p.lineTo(833.76, 470.18)
    p.lineTo(831.08, 471.82)
    p.lineTo(828.18, 473.02)
    p.lineTo(825.13, 473.75)
    p.lineTo(822.0, 474.0)
    p.lineTo(26.0, 474.0)
    p.lineTo(22.87, 473.75)
    p.lineTo(19.82, 473.02)
    p.lineTo(16.92, 471.82)
    p.lineTo(14.24, 470.18)
    p.lineTo(11.86, 468.14)
    p.lineTo(9.82, 465.76)
    p.lineTo(8.18, 463.08)
    p.lineTo(6.98, 460.18)
    p.lineTo(6.25, 457.13)
    p.close()
    return p
}

private func tbBuildBatBars() -> [DashPath] {
    var bars: [DashPath] = []
    let b0 = DashPath()
    b0.moveTo(26.0, 325.0)
    b0.lineTo(26.0, 317.89)
    b0.lineTo(26.0, 310.78)
    b0.lineTo(26.0, 303.67)
    b0.lineTo(26.0, 296.55)
    b0.lineTo(26.0, 289.44)
    b0.lineTo(26.0, 282.33)
    b0.lineTo(26.0, 275.22)
    b0.lineTo(26.0, 268.11)
    b0.lineTo(26.0, 261.0)
    b0.lineTo(26.0, 253.88)
    bars.append(b0)
    let b1 = DashPath()
    b1.moveTo(26.0, 225.38)
    b1.lineTo(26.0, 218.27)
    b1.lineTo(26.0, 211.16)
    b1.lineTo(26.0, 204.05)
    b1.lineTo(26.0, 196.94)
    b1.lineTo(26.0, 189.83)
    b1.lineTo(26.0, 182.72)
    b1.lineTo(26.0, 175.6)
    b1.lineTo(26.0, 168.49)
    b1.lineTo(26.34, 161.39)
    b1.lineTo(27.31, 154.35)
    bars.append(b1)
    let b2 = DashPath()
    b2.moveTo(37.19, 127.79)
    b2.lineTo(41.06, 121.83)
    b2.lineTo(45.45, 116.23)
    b2.lineTo(50.34, 111.07)
    b2.lineTo(55.67, 106.37)
    b2.lineTo(61.4, 102.16)
    b2.lineTo(67.47, 98.47)
    b2.lineTo(73.84, 95.32)
    b2.lineTo(80.46, 92.74)
    b2.lineTo(87.29, 90.76)
    b2.lineTo(94.26, 89.38)
    bars.append(b2)
    let b3 = DashPath()
    b3.moveTo(122.5, 85.55)
    b3.lineTo(129.56, 84.69)
    b3.lineTo(136.62, 83.85)
    b3.lineTo(143.69, 83.05)
    b3.lineTo(150.76, 82.29)
    b3.lineTo(157.83, 81.55)
    b3.lineTo(164.91, 80.85)
    b3.lineTo(171.99, 80.18)
    b3.lineTo(179.07, 79.56)
    b3.lineTo(186.16, 78.95)
    b3.lineTo(193.25, 78.4)
    bars.append(b3)
    let b4 = DashPath()
    b4.moveTo(221.68, 76.48)
    b4.lineTo(228.78, 76.08)
    b4.lineTo(235.89, 75.73)
    b4.lineTo(242.99, 75.4)
    b4.lineTo(250.1, 75.11)
    b4.lineTo(257.2, 74.85)
    b4.lineTo(264.31, 74.63)
    b4.lineTo(271.42, 74.45)
    b4.lineTo(278.53, 74.28)
    b4.lineTo(285.64, 74.17)
    b4.lineTo(292.75, 74.07)
    bars.append(b4)
    let b5 = DashPath()
    b5.moveTo(321.25, 74.07)
    b5.lineTo(328.36, 74.17)
    b5.lineTo(335.47, 74.28)
    b5.lineTo(342.58, 74.45)
    b5.lineTo(349.69, 74.63)
    b5.lineTo(356.8, 74.85)
    b5.lineTo(363.9, 75.11)
    b5.lineTo(371.01, 75.4)
    b5.lineTo(378.11, 75.73)
    b5.lineTo(385.22, 76.08)
    b5.lineTo(392.32, 76.48)
    bars.append(b5)
    let b6 = DashPath()
    b6.moveTo(420.75, 78.4)
    b6.lineTo(427.84, 78.95)
    b6.lineTo(434.93, 79.56)
    b6.lineTo(442.01, 80.18)
    b6.lineTo(449.09, 80.85)
    b6.lineTo(456.17, 81.55)
    b6.lineTo(463.24, 82.29)
    b6.lineTo(470.31, 83.05)
    b6.lineTo(477.38, 83.85)
    b6.lineTo(484.44, 84.69)
    b6.lineTo(491.5, 85.55)
    bars.append(b6)
    let b7 = DashPath()
    b7.moveTo(519.74, 89.38)
    b7.lineTo(526.71, 90.76)
    b7.lineTo(533.54, 92.74)
    b7.lineTo(540.16, 95.32)
    b7.lineTo(546.53, 98.47)
    b7.lineTo(552.6, 102.16)
    b7.lineTo(558.33, 106.37)
    b7.lineTo(563.66, 111.07)
    b7.lineTo(568.55, 116.23)
    b7.lineTo(572.94, 121.83)
    b7.lineTo(576.81, 127.79)
    bars.append(b7)
    let b8 = DashPath()
    b8.moveTo(586.69, 154.35)
    b8.lineTo(587.66, 161.39)
    b8.lineTo(588.0, 168.49)
    b8.lineTo(588.0, 175.6)
    b8.lineTo(588.0, 182.72)
    b8.lineTo(588.0, 189.83)
    b8.lineTo(588.0, 196.94)
    b8.lineTo(588.0, 204.05)
    b8.lineTo(588.0, 211.16)
    b8.lineTo(588.0, 218.27)
    b8.lineTo(588.0, 225.38)
    bars.append(b8)
    let b9 = DashPath()
    b9.moveTo(588.0, 253.88)
    b9.lineTo(588.0, 261.0)
    b9.lineTo(588.0, 268.11)
    b9.lineTo(588.0, 275.22)
    b9.lineTo(588.0, 282.33)
    b9.lineTo(588.0, 289.44)
    b9.lineTo(588.0, 296.55)
    b9.lineTo(588.0, 303.67)
    b9.lineTo(588.0, 310.78)
    b9.lineTo(588.0, 317.89)
    b9.lineTo(588.0, 325.0)
    bars.append(b9)
    return bars
}

private func tbBuildPwrFrame() -> DashPath {
    let p = DashPath()
    p.moveTo(22.0, 356.6)
    p.lineTo(39.81, 355.14)
    p.lineTo(57.62, 353.78)
    p.lineTo(75.44, 352.52)
    p.lineTo(93.25, 351.34)
    p.lineTo(111.06, 350.27)
    p.lineTo(128.88, 349.28)
    p.lineTo(146.69, 348.39)
    p.lineTo(164.5, 347.6)
    p.lineTo(182.31, 346.89)
    p.lineTo(200.12, 346.28)
    p.lineTo(217.94, 345.77)
    p.lineTo(235.75, 345.35)
    p.lineTo(253.56, 345.02)
    p.lineTo(271.38, 344.79)
    p.lineTo(289.19, 344.65)
    p.lineTo(307.0, 344.6)
    p.lineTo(324.81, 344.65)
    p.lineTo(342.62, 344.79)
    p.lineTo(360.44, 345.02)
    p.lineTo(378.25, 345.35)
    p.lineTo(396.06, 345.77)
    p.lineTo(413.88, 346.28)
    p.lineTo(431.69, 346.89)
    p.lineTo(449.5, 347.6)
    p.lineTo(467.31, 348.39)
    p.lineTo(485.12, 349.28)
    p.lineTo(502.94, 350.27)
    p.lineTo(520.75, 351.34)
    p.lineTo(538.56, 352.52)
    p.lineTo(556.38, 353.78)
    p.lineTo(574.19, 355.14)
    p.lineTo(592.0, 356.6)
    p.lineTo(592.0, 385.9)
    p.lineTo(574.19, 384.44)
    p.lineTo(556.38, 383.08)
    p.lineTo(538.56, 381.82)
    p.lineTo(520.75, 380.64)
    p.lineTo(502.94, 379.57)
    p.lineTo(485.12, 378.58)
    p.lineTo(467.31, 377.69)
    p.lineTo(449.5, 376.9)
    p.lineTo(431.69, 376.19)
    p.lineTo(413.88, 375.58)
    p.lineTo(396.06, 375.07)
    p.lineTo(378.25, 374.65)
    p.lineTo(360.44, 374.32)
    p.lineTo(342.62, 374.09)
    p.lineTo(324.81, 373.95)
    p.lineTo(307.0, 373.9)
    p.lineTo(289.19, 373.95)
    p.lineTo(271.38, 374.09)
    p.lineTo(253.56, 374.32)
    p.lineTo(235.75, 374.65)
    p.lineTo(217.94, 375.07)
    p.lineTo(200.12, 375.58)
    p.lineTo(182.31, 376.19)
    p.lineTo(164.5, 376.9)
    p.lineTo(146.69, 377.69)
    p.lineTo(128.88, 378.58)
    p.lineTo(111.06, 379.57)
    p.lineTo(93.25, 380.64)
    p.lineTo(75.44, 381.82)
    p.lineTo(57.62, 383.08)
    p.lineTo(39.81, 384.44)
    p.lineTo(22.0, 385.9)
    p.close()
    return p
}

private func tbBuildPwrBlocks() -> [DashPath] {
    var arr: [DashPath] = []
    let k0 = DashPath()
    k0.moveTo(24.6, 358.78)
    k0.lineTo(29.21, 358.4)
    k0.lineTo(33.82, 358.02)
    k0.lineTo(33.82, 382.52)
    k0.lineTo(29.21, 382.9)
    k0.lineTo(24.6, 383.28)
    k0.close()
    arr.append(k0)
    let k1 = DashPath()
    k1.moveTo(36.42, 357.81)
    k1.lineTo(41.03, 357.45)
    k1.lineTo(45.64, 357.09)
    k1.lineTo(45.64, 381.59)
    k1.lineTo(41.03, 381.95)
    k1.lineTo(36.42, 382.31)
    k1.close()
    arr.append(k1)
    let k2 = DashPath()
    k2.moveTo(48.24, 356.89)
    k2.lineTo(52.85, 356.54)
    k2.lineTo(57.46, 356.2)
    k2.lineTo(57.46, 380.7)
    k2.lineTo(52.85, 381.04)
    k2.lineTo(48.24, 381.39)
    k2.close()
    arr.append(k2)
    let k3 = DashPath()
    k3.moveTo(60.06, 356.0)
    k3.lineTo(64.67, 355.67)
    k3.lineTo(69.28, 355.34)
    k3.lineTo(69.28, 379.84)
    k3.lineTo(64.67, 380.17)
    k3.lineTo(60.06, 380.5)
    k3.close()
    arr.append(k3)
    let k4 = DashPath()
    k4.moveTo(71.88, 355.16)
    k4.lineTo(76.49, 354.84)
    k4.lineTo(81.1, 354.53)
    k4.lineTo(81.1, 379.03)
    k4.lineTo(76.49, 379.34)
    k4.lineTo(71.88, 379.66)
    k4.close()
    arr.append(k4)
    let k5 = DashPath()
    k5.moveTo(83.7, 354.36)
    k5.lineTo(88.31, 354.06)
    k5.lineTo(92.92, 353.77)
    k5.lineTo(92.92, 378.27)
    k5.lineTo(88.31, 378.56)
    k5.lineTo(83.7, 378.86)
    k5.close()
    arr.append(k5)
    let k6 = DashPath()
    k6.moveTo(95.53, 353.6)
    k6.lineTo(100.14, 353.32)
    k6.lineTo(104.75, 353.04)
    k6.lineTo(104.75, 377.54)
    k6.lineTo(100.14, 377.82)
    k6.lineTo(95.53, 378.1)
    k6.close()
    arr.append(k6)
    let k7 = DashPath()
    k7.moveTo(107.35, 352.88)
    k7.lineTo(111.96, 352.61)
    k7.lineTo(116.57, 352.35)
    k7.lineTo(116.57, 376.85)
    k7.lineTo(111.96, 377.11)
    k7.lineTo(107.35, 377.38)
    k7.close()
    arr.append(k7)
    let k8 = DashPath()
    k8.moveTo(119.17, 352.21)
    k8.lineTo(123.78, 351.95)
    k8.lineTo(128.39, 351.71)
    k8.lineTo(128.39, 376.21)
    k8.lineTo(123.78, 376.45)
    k8.lineTo(119.17, 376.71)
    k8.close()
    arr.append(k8)
    let k9 = DashPath()
    k9.moveTo(130.99, 351.57)
    k9.lineTo(135.6, 351.34)
    k9.lineTo(140.21, 351.11)
    k9.lineTo(140.21, 375.61)
    k9.lineTo(135.6, 375.84)
    k9.lineTo(130.99, 376.07)
    k9.close()
    arr.append(k9)
    let k10 = DashPath()
    k10.moveTo(142.81, 350.98)
    k10.lineTo(147.42, 350.76)
    k10.lineTo(152.03, 350.54)
    k10.lineTo(152.03, 375.04)
    k10.lineTo(147.42, 375.26)
    k10.lineTo(142.81, 375.48)
    k10.close()
    arr.append(k10)
    let k11 = DashPath()
    k11.moveTo(154.63, 350.43)
    k11.lineTo(159.24, 350.22)
    k11.lineTo(163.85, 350.02)
    k11.lineTo(163.85, 374.52)
    k11.lineTo(159.24, 374.72)
    k11.lineTo(154.63, 374.93)
    k11.close()
    arr.append(k11)
    let k12 = DashPath()
    k12.moveTo(166.45, 349.91)
    k12.lineTo(171.06, 349.73)
    k12.lineTo(175.67, 349.54)
    k12.lineTo(175.67, 374.04)
    k12.lineTo(171.06, 374.23)
    k12.lineTo(166.45, 374.41)
    k12.close()
    arr.append(k12)
    let k13 = DashPath()
    k13.moveTo(178.27, 349.44)
    k13.lineTo(182.88, 349.27)
    k13.lineTo(187.49, 349.11)
    k13.lineTo(187.49, 373.61)
    k13.lineTo(182.88, 373.77)
    k13.lineTo(178.27, 373.94)
    k13.close()
    arr.append(k13)
    let k14 = DashPath()
    k14.moveTo(190.09, 349.02)
    k14.lineTo(194.7, 348.86)
    k14.lineTo(199.31, 348.71)
    k14.lineTo(199.31, 373.21)
    k14.lineTo(194.7, 373.36)
    k14.lineTo(190.09, 373.52)
    k14.close()
    arr.append(k14)
    let k15 = DashPath()
    k15.moveTo(201.91, 348.63)
    k15.lineTo(206.52, 348.49)
    k15.lineTo(211.13, 348.36)
    k15.lineTo(211.13, 372.86)
    k15.lineTo(206.52, 372.99)
    k15.lineTo(201.91, 373.13)
    k15.close()
    arr.append(k15)
    let k16 = DashPath()
    k16.moveTo(213.73, 348.28)
    k16.lineTo(218.34, 348.16)
    k16.lineTo(222.95, 348.04)
    k16.lineTo(222.95, 372.54)
    k16.lineTo(218.34, 372.66)
    k16.lineTo(213.73, 372.78)
    k16.close()
    arr.append(k16)
    let k17 = DashPath()
    k17.moveTo(225.55, 347.98)
    k17.lineTo(230.16, 347.87)
    k17.lineTo(234.77, 347.77)
    k17.lineTo(234.77, 372.27)
    k17.lineTo(230.16, 372.37)
    k17.lineTo(225.55, 372.48)
    k17.close()
    arr.append(k17)
    let k18 = DashPath()
    k18.moveTo(237.37, 347.71)
    k18.lineTo(241.99, 347.62)
    k18.lineTo(246.6, 347.54)
    k18.lineTo(246.6, 372.04)
    k18.lineTo(241.99, 372.12)
    k18.lineTo(237.37, 372.21)
    k18.close()
    arr.append(k18)
    let k19 = DashPath()
    k19.moveTo(249.2, 347.49)
    k19.lineTo(253.81, 347.42)
    k19.lineTo(258.42, 347.35)
    k19.lineTo(258.42, 371.85)
    k19.lineTo(253.81, 371.92)
    k19.lineTo(249.2, 371.99)
    k19.close()
    arr.append(k19)
    let k20 = DashPath()
    k20.moveTo(261.02, 347.31)
    k20.lineTo(265.63, 347.25)
    k20.lineTo(270.24, 347.2)
    k20.lineTo(270.24, 371.7)
    k20.lineTo(265.63, 371.75)
    k20.lineTo(261.02, 371.81)
    k20.close()
    arr.append(k20)
    let k21 = DashPath()
    k21.moveTo(272.84, 347.17)
    k21.lineTo(277.45, 347.13)
    k21.lineTo(282.06, 347.09)
    k21.lineTo(282.06, 371.59)
    k21.lineTo(277.45, 371.63)
    k21.lineTo(272.84, 371.67)
    k21.close()
    arr.append(k21)
    let k22 = DashPath()
    k22.moveTo(284.66, 347.07)
    k22.lineTo(289.27, 347.05)
    k22.lineTo(293.88, 347.03)
    k22.lineTo(293.88, 371.53)
    k22.lineTo(289.27, 371.55)
    k22.lineTo(284.66, 371.57)
    k22.close()
    arr.append(k22)
    let k23 = DashPath()
    k23.moveTo(296.48, 347.02)
    k23.lineTo(301.09, 347.01)
    k23.lineTo(305.7, 347.0)
    k23.lineTo(305.7, 371.5)
    k23.lineTo(301.09, 371.51)
    k23.lineTo(296.48, 371.52)
    k23.close()
    arr.append(k23)
    let k24 = DashPath()
    k24.moveTo(308.3, 347.0)
    k24.lineTo(312.91, 347.01)
    k24.lineTo(317.52, 347.02)
    k24.lineTo(317.52, 371.52)
    k24.lineTo(312.91, 371.51)
    k24.lineTo(308.3, 371.5)
    k24.close()
    arr.append(k24)
    let k25 = DashPath()
    k25.moveTo(320.12, 347.03)
    k25.lineTo(324.73, 347.05)
    k25.lineTo(329.34, 347.07)
    k25.lineTo(329.34, 371.57)
    k25.lineTo(324.73, 371.55)
    k25.lineTo(320.12, 371.53)
    k25.close()
    arr.append(k25)
    let k26 = DashPath()
    k26.moveTo(331.94, 347.09)
    k26.lineTo(336.55, 347.13)
    k26.lineTo(341.16, 347.17)
    k26.lineTo(341.16, 371.67)
    k26.lineTo(336.55, 371.63)
    k26.lineTo(331.94, 371.59)
    k26.close()
    arr.append(k26)
    let k27 = DashPath()
    k27.moveTo(343.76, 347.2)
    k27.lineTo(348.37, 347.25)
    k27.lineTo(352.98, 347.31)
    k27.lineTo(352.98, 371.81)
    k27.lineTo(348.37, 371.75)
    k27.lineTo(343.76, 371.7)
    k27.close()
    arr.append(k27)
    let k28 = DashPath()
    k28.moveTo(355.58, 347.35)
    k28.lineTo(360.19, 347.42)
    k28.lineTo(364.8, 347.49)
    k28.lineTo(364.8, 371.99)
    k28.lineTo(360.19, 371.92)
    k28.lineTo(355.58, 371.85)
    k28.close()
    arr.append(k28)
    let k29 = DashPath()
    k29.moveTo(367.4, 347.54)
    k29.lineTo(372.01, 347.62)
    k29.lineTo(376.63, 347.71)
    k29.lineTo(376.63, 372.21)
    k29.lineTo(372.01, 372.12)
    k29.lineTo(367.4, 372.04)
    k29.close()
    arr.append(k29)
    let k30 = DashPath()
    k30.moveTo(379.23, 347.77)
    k30.lineTo(383.84, 347.87)
    k30.lineTo(388.45, 347.98)
    k30.lineTo(388.45, 372.48)
    k30.lineTo(383.84, 372.37)
    k30.lineTo(379.23, 372.27)
    k30.close()
    arr.append(k30)
    let k31 = DashPath()
    k31.moveTo(391.05, 348.04)
    k31.lineTo(395.66, 348.16)
    k31.lineTo(400.27, 348.28)
    k31.lineTo(400.27, 372.78)
    k31.lineTo(395.66, 372.66)
    k31.lineTo(391.05, 372.54)
    k31.close()
    arr.append(k31)
    let k32 = DashPath()
    k32.moveTo(402.87, 348.36)
    k32.lineTo(407.48, 348.49)
    k32.lineTo(412.09, 348.63)
    k32.lineTo(412.09, 373.13)
    k32.lineTo(407.48, 372.99)
    k32.lineTo(402.87, 372.86)
    k32.close()
    arr.append(k32)
    let k33 = DashPath()
    k33.moveTo(414.69, 348.71)
    k33.lineTo(419.3, 348.86)
    k33.lineTo(423.91, 349.02)
    k33.lineTo(423.91, 373.52)
    k33.lineTo(419.3, 373.36)
    k33.lineTo(414.69, 373.21)
    k33.close()
    arr.append(k33)
    let k34 = DashPath()
    k34.moveTo(426.51, 349.11)
    k34.lineTo(431.12, 349.27)
    k34.lineTo(435.73, 349.44)
    k34.lineTo(435.73, 373.94)
    k34.lineTo(431.12, 373.77)
    k34.lineTo(426.51, 373.61)
    k34.close()
    arr.append(k34)
    let k35 = DashPath()
    k35.moveTo(438.33, 349.54)
    k35.lineTo(442.94, 349.73)
    k35.lineTo(447.55, 349.91)
    k35.lineTo(447.55, 374.41)
    k35.lineTo(442.94, 374.23)
    k35.lineTo(438.33, 374.04)
    k35.close()
    arr.append(k35)
    let k36 = DashPath()
    k36.moveTo(450.15, 350.02)
    k36.lineTo(454.76, 350.22)
    k36.lineTo(459.37, 350.43)
    k36.lineTo(459.37, 374.93)
    k36.lineTo(454.76, 374.72)
    k36.lineTo(450.15, 374.52)
    k36.close()
    arr.append(k36)
    let k37 = DashPath()
    k37.moveTo(461.97, 350.54)
    k37.lineTo(466.58, 350.76)
    k37.lineTo(471.19, 350.98)
    k37.lineTo(471.19, 375.48)
    k37.lineTo(466.58, 375.26)
    k37.lineTo(461.97, 375.04)
    k37.close()
    arr.append(k37)
    let k38 = DashPath()
    k38.moveTo(473.79, 351.11)
    k38.lineTo(478.4, 351.34)
    k38.lineTo(483.01, 351.57)
    k38.lineTo(483.01, 376.07)
    k38.lineTo(478.4, 375.84)
    k38.lineTo(473.79, 375.61)
    k38.close()
    arr.append(k38)
    let k39 = DashPath()
    k39.moveTo(485.61, 351.71)
    k39.lineTo(490.22, 351.95)
    k39.lineTo(494.83, 352.21)
    k39.lineTo(494.83, 376.71)
    k39.lineTo(490.22, 376.45)
    k39.lineTo(485.61, 376.21)
    k39.close()
    arr.append(k39)
    let k40 = DashPath()
    k40.moveTo(497.43, 352.35)
    k40.lineTo(502.04, 352.61)
    k40.lineTo(506.65, 352.88)
    k40.lineTo(506.65, 377.38)
    k40.lineTo(502.04, 377.11)
    k40.lineTo(497.43, 376.85)
    k40.close()
    arr.append(k40)
    let k41 = DashPath()
    k41.moveTo(509.25, 353.04)
    k41.lineTo(513.86, 353.32)
    k41.lineTo(518.48, 353.6)
    k41.lineTo(518.48, 378.1)
    k41.lineTo(513.86, 377.82)
    k41.lineTo(509.25, 377.54)
    k41.close()
    arr.append(k41)
    let k42 = DashPath()
    k42.moveTo(521.07, 353.77)
    k42.lineTo(525.69, 354.06)
    k42.lineTo(530.3, 354.36)
    k42.lineTo(530.3, 378.86)
    k42.lineTo(525.69, 378.56)
    k42.lineTo(521.07, 378.27)
    k42.close()
    arr.append(k42)
    let k43 = DashPath()
    k43.moveTo(532.9, 354.53)
    k43.lineTo(537.51, 354.84)
    k43.lineTo(542.12, 355.16)
    k43.lineTo(542.12, 379.66)
    k43.lineTo(537.51, 379.34)
    k43.lineTo(532.9, 379.03)
    k43.close()
    arr.append(k43)
    let k44 = DashPath()
    k44.moveTo(544.72, 355.34)
    k44.lineTo(549.33, 355.67)
    k44.lineTo(553.94, 356.0)
    k44.lineTo(553.94, 380.5)
    k44.lineTo(549.33, 380.17)
    k44.lineTo(544.72, 379.84)
    k44.close()
    arr.append(k44)
    let k45 = DashPath()
    k45.moveTo(556.54, 356.2)
    k45.lineTo(561.15, 356.54)
    k45.lineTo(565.76, 356.89)
    k45.lineTo(565.76, 381.39)
    k45.lineTo(561.15, 381.04)
    k45.lineTo(556.54, 380.7)
    k45.close()
    arr.append(k45)
    let k46 = DashPath()
    k46.moveTo(568.36, 357.09)
    k46.lineTo(572.97, 357.45)
    k46.lineTo(577.58, 357.81)
    k46.lineTo(577.58, 382.31)
    k46.lineTo(572.97, 381.95)
    k46.lineTo(568.36, 381.59)
    k46.close()
    arr.append(k46)
    let k47 = DashPath()
    k47.moveTo(580.18, 358.02)
    k47.lineTo(584.79, 358.4)
    k47.lineTo(589.4, 358.78)
    k47.lineTo(589.4, 383.28)
    k47.lineTo(584.79, 382.9)
    k47.lineTo(580.18, 382.52)
    k47.close()
    arr.append(k47)
    return arr
}

private func tbMainSegPath(_ segIdx: Int, _ ox: Double, _ oy: Double, _ w: Double, _ h: Double) -> DashPath {
    let sx = w / 117.0
    let sy = h / 208.0
    let p = DashPath()
    if segIdx == 0 {
        p.moveTo(ox + 17.0 * sx, oy + 10.2 * sy)
        p.lineTo(ox + 17.0 * sx, oy + 6.8 * sy)
        p.lineTo(ox + 18.19 * sx, oy + 5.19 * sy)
        p.lineTo(ox + 19.84 * sx, oy + 3.8 * sy)
        p.lineTo(ox + 21.9 * sx, oy + 2.63 * sy)
        p.lineTo(ox + 24.31 * sx, oy + 1.68 * sy)
        p.lineTo(ox + 27.03 * sx, oy + 0.94 * sy)
        p.lineTo(ox + 30.01 * sx, oy + 0.42 * sy)
        p.lineTo(ox + 33.18 * sx, oy + 0.1 * sy)
        p.lineTo(ox + 36.5 * sx, oy + 0.0 * sy)
        p.lineTo(ox + 80.5 * sx, oy + 0.0 * sy)
        p.lineTo(ox + 83.82 * sx, oy + 0.1 * sy)
        p.lineTo(ox + 86.99 * sx, oy + 0.42 * sy)
        p.lineTo(ox + 89.97 * sx, oy + 0.94 * sy)
        p.lineTo(ox + 92.69 * sx, oy + 1.68 * sy)
        p.lineTo(ox + 95.1 * sx, oy + 2.63 * sy)
        p.lineTo(ox + 97.16 * sx, oy + 3.8 * sy)
        p.lineTo(ox + 98.81 * sx, oy + 5.19 * sy)
        p.lineTo(ox + 100.0 * sx, oy + 6.8 * sy)
        p.lineTo(ox + 100.0 * sx, oy + 10.2 * sy)
        p.lineTo(ox + 83.0 * sx, oy + 27.3 * sy)
        p.lineTo(ox + 34.0 * sx, oy + 27.3 * sy)
        p.close()
    }
    else if segIdx == 1 {
        p.moveTo(ox + 107.5 * sx, oy + 17.0 * sy)
        p.lineTo(ox + 109.5 * sx, oy + 17.0 * sy)
        p.lineTo(ox + 111.34 * sx, oy + 18.76 * sy)
        p.lineTo(ox + 112.91 * sx, oy + 20.65 * sy)
        p.lineTo(ox + 114.2 * sx, oy + 22.67 * sy)
        p.lineTo(ox + 115.24 * sx, oy + 24.81 * sy)
        p.lineTo(ox + 116.02 * sx, oy + 27.07 * sy)
        p.lineTo(ox + 116.57 * sx, oy + 29.45 * sy)
        p.lineTo(ox + 116.9 * sx, oy + 31.92 * sy)
        p.lineTo(ox + 117.0 * sx, oy + 34.5 * sy)
        p.lineTo(ox + 117.0 * sx, oy + 84.5 * sy)
        p.lineTo(ox + 116.84 * sx, oy + 86.87 * sy)
        p.lineTo(ox + 116.35 * sx, oy + 88.98 * sy)
        p.lineTo(ox + 115.56 * sx, oy + 90.81 * sy)
        p.lineTo(ox + 114.48 * sx, oy + 92.35 * sy)
        p.lineTo(ox + 113.12 * sx, oy + 93.59 * sy)
        p.lineTo(ox + 111.5 * sx, oy + 94.5 * sy)
        p.lineTo(ox + 109.5 * sx, oy + 94.5 * sy)
        p.lineTo(ox + 89.5 * sx, oy + 82.5 * sy)
        p.lineTo(ox + 89.5 * sx, oy + 35.0 * sy)
        p.close()
    }
    else if segIdx == 2 {
        p.moveTo(ox + 89.5 * sx, oy + 173.0 * sy)
        p.lineTo(ox + 89.5 * sx, oy + 125.5 * sy)
        p.lineTo(ox + 109.5 * sx, oy + 113.5 * sy)
        p.lineTo(ox + 111.5 * sx, oy + 113.5 * sy)
        p.lineTo(ox + 113.12 * sx, oy + 114.41 * sy)
        p.lineTo(ox + 114.48 * sx, oy + 115.65 * sy)
        p.lineTo(ox + 115.56 * sx, oy + 117.19 * sy)
        p.lineTo(ox + 116.35 * sx, oy + 119.02 * sy)
        p.lineTo(ox + 116.84 * sx, oy + 121.13 * sy)
        p.lineTo(ox + 117.0 * sx, oy + 123.5 * sy)
        p.lineTo(ox + 117.0 * sx, oy + 173.5 * sy)
        p.lineTo(ox + 116.9 * sx, oy + 176.08 * sy)
        p.lineTo(ox + 116.57 * sx, oy + 178.55 * sy)
        p.lineTo(ox + 116.02 * sx, oy + 180.93 * sy)
        p.lineTo(ox + 115.24 * sx, oy + 183.19 * sy)
        p.lineTo(ox + 114.2 * sx, oy + 185.33 * sy)
        p.lineTo(ox + 112.91 * sx, oy + 187.35 * sy)
        p.lineTo(ox + 111.34 * sx, oy + 189.24 * sy)
        p.lineTo(ox + 109.5 * sx, oy + 191.0 * sy)
        p.lineTo(ox + 107.5 * sx, oy + 191.0 * sy)
        p.close()
    }
    else if segIdx == 3 {
        p.moveTo(ox + 34.0 * sx, oy + 180.7 * sy)
        p.lineTo(ox + 83.0 * sx, oy + 180.7 * sy)
        p.lineTo(ox + 100.0 * sx, oy + 197.8 * sy)
        p.lineTo(ox + 100.0 * sx, oy + 201.2 * sy)
        p.lineTo(ox + 98.81 * sx, oy + 202.81 * sy)
        p.lineTo(ox + 97.16 * sx, oy + 204.2 * sy)
        p.lineTo(ox + 95.1 * sx, oy + 205.37 * sy)
        p.lineTo(ox + 92.69 * sx, oy + 206.32 * sy)
        p.lineTo(ox + 89.97 * sx, oy + 207.06 * sy)
        p.lineTo(ox + 86.99 * sx, oy + 207.58 * sy)
        p.lineTo(ox + 83.82 * sx, oy + 207.9 * sy)
        p.lineTo(ox + 80.5 * sx, oy + 208.0 * sy)
        p.lineTo(ox + 36.5 * sx, oy + 208.0 * sy)
        p.lineTo(ox + 33.18 * sx, oy + 207.9 * sy)
        p.lineTo(ox + 30.01 * sx, oy + 207.58 * sy)
        p.lineTo(ox + 27.03 * sx, oy + 207.06 * sy)
        p.lineTo(ox + 24.31 * sx, oy + 206.32 * sy)
        p.lineTo(ox + 21.9 * sx, oy + 205.37 * sy)
        p.lineTo(ox + 19.84 * sx, oy + 204.2 * sy)
        p.lineTo(ox + 18.19 * sx, oy + 202.81 * sy)
        p.lineTo(ox + 17.0 * sx, oy + 201.2 * sy)
        p.lineTo(ox + 17.0 * sx, oy + 197.8 * sy)
        p.close()
    }
    else if segIdx == 4 {
        p.moveTo(ox + 9.5 * sx, oy + 191.0 * sy)
        p.lineTo(ox + 7.5 * sx, oy + 191.0 * sy)
        p.lineTo(ox + 5.66 * sx, oy + 189.24 * sy)
        p.lineTo(ox + 4.09 * sx, oy + 187.35 * sy)
        p.lineTo(ox + 2.8 * sx, oy + 185.33 * sy)
        p.lineTo(ox + 1.76 * sx, oy + 183.19 * sy)
        p.lineTo(ox + 0.98 * sx, oy + 180.93 * sy)
        p.lineTo(ox + 0.43 * sx, oy + 178.55 * sy)
        p.lineTo(ox + 0.1 * sx, oy + 176.08 * sy)
        p.lineTo(ox + 0.0 * sx, oy + 173.5 * sy)
        p.lineTo(ox + 0.0 * sx, oy + 123.5 * sy)
        p.lineTo(ox + 0.16 * sx, oy + 121.13 * sy)
        p.lineTo(ox + 0.65 * sx, oy + 119.02 * sy)
        p.lineTo(ox + 1.44 * sx, oy + 117.19 * sy)
        p.lineTo(ox + 2.52 * sx, oy + 115.65 * sy)
        p.lineTo(ox + 3.88 * sx, oy + 114.41 * sy)
        p.lineTo(ox + 5.5 * sx, oy + 113.5 * sy)
        p.lineTo(ox + 7.5 * sx, oy + 113.5 * sy)
        p.lineTo(ox + 27.5 * sx, oy + 125.5 * sy)
        p.lineTo(ox + 27.5 * sx, oy + 173.0 * sy)
        p.close()
    }
    else if segIdx == 5 {
        p.moveTo(ox + 27.5 * sx, oy + 35.0 * sy)
        p.lineTo(ox + 27.5 * sx, oy + 82.5 * sy)
        p.lineTo(ox + 7.5 * sx, oy + 94.5 * sy)
        p.lineTo(ox + 5.5 * sx, oy + 94.5 * sy)
        p.lineTo(ox + 3.88 * sx, oy + 93.59 * sy)
        p.lineTo(ox + 2.52 * sx, oy + 92.35 * sy)
        p.lineTo(ox + 1.44 * sx, oy + 90.81 * sy)
        p.lineTo(ox + 0.65 * sx, oy + 88.98 * sy)
        p.lineTo(ox + 0.16 * sx, oy + 86.87 * sy)
        p.lineTo(ox + 0.0 * sx, oy + 84.5 * sy)
        p.lineTo(ox + 0.0 * sx, oy + 34.5 * sy)
        p.lineTo(ox + 0.1 * sx, oy + 31.92 * sy)
        p.lineTo(ox + 0.43 * sx, oy + 29.45 * sy)
        p.lineTo(ox + 0.98 * sx, oy + 27.07 * sy)
        p.lineTo(ox + 1.76 * sx, oy + 24.81 * sy)
        p.lineTo(ox + 2.8 * sx, oy + 22.67 * sy)
        p.lineTo(ox + 4.09 * sx, oy + 20.65 * sy)
        p.lineTo(ox + 5.66 * sx, oy + 18.76 * sy)
        p.lineTo(ox + 7.5 * sx, oy + 17.0 * sy)
        p.lineTo(ox + 9.5 * sx, oy + 17.0 * sy)
        p.close()
    }
    else if segIdx == 6 {
        p.moveTo(ox + 14.0 * sx, oy + 103.2 * sy)
        p.lineTo(ox + 36.2 * sx, oy + 90.2 * sy)
        p.lineTo(ox + 80.8 * sx, oy + 90.2 * sy)
        p.lineTo(ox + 103.0 * sx, oy + 103.2 * sy)
        p.lineTo(ox + 103.0 * sx, oy + 104.8 * sy)
        p.lineTo(ox + 80.8 * sx, oy + 117.8 * sy)
        p.lineTo(ox + 36.2 * sx, oy + 117.8 * sy)
        p.lineTo(ox + 14.0 * sx, oy + 104.8 * sy)
        p.close()
    }
    return p
}

private func tbWideSegPath(_ segIdx: Int, _ ox: Double, _ oy: Double, _ w: Double, _ h: Double) -> DashPath {
    let sx = w / 114.0
    let sy = h / 100.0
    let p = DashPath()
    if segIdx == 0 {
        p.moveTo(ox + 8.2 * sx, oy + 4.2 * sy)
        p.lineTo(ox + 10.2 * sx, oy + 1.8 * sy)
        p.lineTo(ox + 14.0 * sx, oy + 0.0 * sy)
        p.lineTo(ox + 19.5 * sx, oy + 0.0 * sy)
        p.lineTo(ox + 94.5 * sx, oy + 0.0 * sy)
        p.lineTo(ox + 100.0 * sx, oy + 0.0 * sy)
        p.lineTo(ox + 103.8 * sx, oy + 1.8 * sy)
        p.lineTo(ox + 105.8 * sx, oy + 4.2 * sy)
        p.lineTo(ox + 93.2 * sx, oy + 16.8 * sy)
        p.lineTo(ox + 20.8 * sx, oy + 16.8 * sy)
        p.close()
    }
    else if segIdx == 1 {
        p.moveTo(ox + 112.8 * sx, oy + 11.0 * sy)
        p.lineTo(ox + 114.0 * sx, oy + 15.2 * sy)
        p.lineTo(ox + 114.0 * sx, oy + 41.2 * sy)
        p.lineTo(ox + 113.2 * sx, oy + 44.8 * sy)
        p.lineTo(ox + 111.2 * sx, oy + 47.2 * sy)
        p.lineTo(ox + 108.0 * sx, oy + 47.2 * sy)
        p.lineTo(ox + 97.2 * sx, oy + 40.6 * sy)
        p.lineTo(ox + 97.2 * sx, oy + 20.8 * sy)
        p.lineTo(ox + 109.8 * sx, oy + 8.2 * sy)
        p.close()
    }
    else if segIdx == 2 {
        p.moveTo(ox + 109.8 * sx, oy + 91.8 * sy)
        p.lineTo(ox + 97.2 * sx, oy + 79.2 * sy)
        p.lineTo(ox + 97.2 * sx, oy + 59.4 * sy)
        p.lineTo(ox + 108.0 * sx, oy + 52.8 * sy)
        p.lineTo(ox + 111.2 * sx, oy + 52.8 * sy)
        p.lineTo(ox + 113.2 * sx, oy + 55.2 * sy)
        p.lineTo(ox + 114.0 * sx, oy + 58.8 * sy)
        p.lineTo(ox + 114.0 * sx, oy + 84.8 * sy)
        p.lineTo(ox + 112.8 * sx, oy + 89.0 * sy)
        p.close()
    }
    else if segIdx == 3 {
        p.moveTo(ox + 20.8 * sx, oy + 83.2 * sy)
        p.lineTo(ox + 93.2 * sx, oy + 83.2 * sy)
        p.lineTo(ox + 105.8 * sx, oy + 95.8 * sy)
        p.lineTo(ox + 103.8 * sx, oy + 98.2 * sy)
        p.lineTo(ox + 100.0 * sx, oy + 100.0 * sy)
        p.lineTo(ox + 94.5 * sx, oy + 100.0 * sy)
        p.lineTo(ox + 19.5 * sx, oy + 100.0 * sy)
        p.lineTo(ox + 14.0 * sx, oy + 100.0 * sy)
        p.lineTo(ox + 10.2 * sx, oy + 98.2 * sy)
        p.lineTo(ox + 8.2 * sx, oy + 95.8 * sy)
        p.close()
    }
    else if segIdx == 4 {
        p.moveTo(ox + 1.2 * sx, oy + 89.0 * sy)
        p.lineTo(ox + 0.0 * sx, oy + 84.8 * sy)
        p.lineTo(ox + 0.0 * sx, oy + 58.8 * sy)
        p.lineTo(ox + 0.8 * sx, oy + 55.2 * sy)
        p.lineTo(ox + 2.8 * sx, oy + 52.8 * sy)
        p.lineTo(ox + 6.0 * sx, oy + 52.8 * sy)
        p.lineTo(ox + 16.8 * sx, oy + 59.4 * sy)
        p.lineTo(ox + 16.8 * sx, oy + 79.2 * sy)
        p.lineTo(ox + 4.2 * sx, oy + 91.8 * sy)
        p.close()
    }
    else if segIdx == 5 {
        p.moveTo(ox + 4.2 * sx, oy + 8.2 * sy)
        p.lineTo(ox + 16.8 * sx, oy + 20.8 * sy)
        p.lineTo(ox + 16.8 * sx, oy + 40.6 * sy)
        p.lineTo(ox + 6.0 * sx, oy + 47.2 * sy)
        p.lineTo(ox + 2.8 * sx, oy + 47.2 * sy)
        p.lineTo(ox + 0.8 * sx, oy + 44.8 * sy)
        p.lineTo(ox + 0.0 * sx, oy + 41.2 * sy)
        p.lineTo(ox + 0.0 * sx, oy + 15.2 * sy)
        p.lineTo(ox + 1.2 * sx, oy + 11.0 * sy)
        p.close()
    }
    else if segIdx == 6 {
        p.moveTo(ox + 9.6 * sx, oy + 49.4 * sy)
        p.lineTo(ox + 21.8 * sx, oy + 41.6 * sy)
        p.lineTo(ox + 92.2 * sx, oy + 41.6 * sy)
        p.lineTo(ox + 104.4 * sx, oy + 49.4 * sy)
        p.lineTo(ox + 104.4 * sx, oy + 50.6 * sy)
        p.lineTo(ox + 92.2 * sx, oy + 58.4 * sy)
        p.lineTo(ox + 21.8 * sx, oy + 58.4 * sy)
        p.lineTo(ox + 9.6 * sx, oy + 50.6 * sy)
        p.close()
    }
    return p
}

private func tbBuildStaticLabels() -> DashPath {
    let p = DashPath()
    p.moveTo(46.0, 304.0)
    p.lineTo(66.0, 304.0)
    p.lineTo(66.0, 309.55)
    p.lineTo(51.55, 309.55)
    p.lineTo(51.55, 316.23)
    p.lineTo(63.2, 316.23)
    p.lineTo(63.2, 321.77)
    p.lineTo(51.55, 321.77)
    p.lineTo(51.55, 328.45)
    p.lineTo(66.0, 328.45)
    p.lineTo(66.0, 334.0)
    p.lineTo(46.0, 334.0)
    p.close()
    p.moveTo(548.0, 304.0)
    p.lineTo(568.0, 304.0)
    p.lineTo(568.0, 309.55)
    p.lineTo(553.55, 309.55)
    p.lineTo(553.55, 316.23)
    p.lineTo(565.0, 316.23)
    p.lineTo(565.0, 321.77)
    p.lineTo(553.55, 321.77)
    p.lineTo(553.55, 334.0)
    p.lineTo(548.0, 334.0)
    p.close()
    p.moveTo(250.87, 448.3)
    p.lineTo(254.15, 448.3)
    p.lineTo(256.78, 460.11)
    p.lineTo(259.73, 448.3)
    p.lineTo(263.34, 448.3)
    p.lineTo(266.29, 460.11)
    p.lineTo(268.91, 448.3)
    p.lineTo(272.19, 448.3)
    p.lineTo(268.09, 464.7)
    p.lineTo(264.48, 464.7)
    p.lineTo(261.53, 453.06)
    p.lineTo(258.58, 464.7)
    p.lineTo(254.97, 464.7)
    p.close()
    p.moveTo(471.67, 448.3)
    p.lineTo(475.28, 448.3)
    p.lineTo(479.54, 460.44)
    p.lineTo(483.8, 448.3)
    p.lineTo(487.41, 448.3)
    p.lineTo(481.34, 464.7)
    p.lineTo(477.74, 464.7)
    p.close()
    p.moveTo(520.78, 448.3)
    p.lineTo(525.21, 448.3)
    p.lineTo(530.13, 459.45)
    p.lineTo(535.05, 448.3)
    p.lineTo(539.48, 448.3)
    p.lineTo(539.48, 464.7)
    p.lineTo(536.2, 464.7)
    p.lineTo(536.2, 453.22)
    p.lineTo(531.44, 464.04)
    p.lineTo(528.82, 464.04)
    p.lineTo(524.06, 453.22)
    p.lineTo(524.06, 464.7)
    p.lineTo(520.78, 464.7)
    p.close()
    p.moveTo(542.26, 448.3)
    p.lineTo(557.02, 448.3)
    p.lineTo(557.02, 451.25)
    p.lineTo(551.28, 451.25)
    p.lineTo(551.28, 464.7)
    p.lineTo(548.0, 464.7)
    p.lineTo(548.0, 451.25)
    p.lineTo(542.26, 451.25)
    p.close()
    return p
}

private func tbBuildTpmsFLabel() -> DashPath {
    let p = DashPath()
    p.moveTo(605.66, 413.22)
    p.lineTo(618.78, 413.22)
    p.lineTo(618.78, 416.17)
    p.lineTo(608.94, 416.17)
    p.lineTo(608.94, 420.11)
    p.lineTo(617.46, 420.11)
    p.lineTo(617.46, 423.06)
    p.lineTo(608.94, 423.06)
    p.lineTo(608.94, 429.62)
    p.lineTo(605.66, 429.62)
    p.close()
    return p
}

private func tbBuildTpmsRLabel() -> DashPath {
    let p = DashPath()
    p.moveTo(605.66, 446.22)
    p.lineTo(615.82, 446.22)
    p.lineTo(616.76, 446.34)
    p.lineTo(617.63, 446.7)
    p.lineTo(618.38, 447.28)
    p.lineTo(618.95, 448.02)
    p.lineTo(619.31, 448.89)
    p.lineTo(619.43, 449.83)
    p.lineTo(619.43, 452.29)
    p.lineTo(619.32, 453.19)
    p.lineTo(618.99, 454.03)
    p.lineTo(618.45, 454.76)
    p.lineTo(617.76, 455.34)
    p.lineTo(616.94, 455.72)
    p.lineTo(620.74, 462.62)
    p.lineTo(617.14, 462.62)
    p.lineTo(613.69, 456.06)
    p.lineTo(608.94, 456.06)
    p.lineTo(608.94, 462.62)
    p.lineTo(605.66, 462.62)
    p.close()
    p.moveTo(608.94, 453.27)
    p.lineTo(615.0, 453.27)
    p.lineTo(615.51, 453.17)
    p.lineTo(615.93, 452.89)
    p.lineTo(616.22, 452.46)
    p.lineTo(616.32, 451.96)
    p.lineTo(616.32, 450.48)
    p.lineTo(616.22, 449.98)
    p.lineTo(615.93, 449.56)
    p.lineTo(615.51, 449.27)
    p.lineTo(615.0, 449.17)
    p.lineTo(608.94, 449.17)
    p.close()
    return p
}

private func tbBuildTempCLabel() -> DashPath {
    let p = DashPath()
    p.moveTo(829.93, 442.88)
    p.lineTo(829.93, 442.39)
    p.lineTo(829.85, 441.89)
    p.lineTo(829.61, 441.43)
    p.lineTo(829.25, 441.07)
    p.lineTo(828.79, 440.83)
    p.lineTo(828.29, 440.75)
    p.lineTo(822.71, 440.75)
    p.lineTo(822.21, 440.83)
    p.lineTo(821.75, 441.07)
    p.lineTo(821.39, 441.43)
    p.lineTo(821.15, 441.89)
    p.lineTo(821.07, 442.39)
    p.lineTo(821.07, 449.61)
    p.lineTo(821.15, 450.11)
    p.lineTo(821.39, 450.57)
    p.lineTo(821.75, 450.93)
    p.lineTo(822.21, 451.17)
    p.lineTo(822.71, 451.25)
    p.lineTo(828.29, 451.25)
    p.lineTo(828.79, 451.17)
    p.lineTo(829.25, 450.93)
    p.lineTo(829.61, 450.57)
    p.lineTo(829.85, 450.11)
    p.lineTo(829.93, 449.61)
    p.lineTo(829.93, 449.12)
    p.lineTo(833.21, 449.12)
    p.lineTo(833.21, 450.1)
    p.lineTo(833.07, 451.16)
    p.lineTo(832.66, 452.15)
    p.lineTo(832.01, 453.0)
    p.lineTo(831.16, 453.65)
    p.lineTo(830.17, 454.06)
    p.lineTo(829.11, 454.2)
    p.lineTo(821.89, 454.2)
    p.lineTo(820.83, 454.06)
    p.lineTo(819.84, 453.65)
    p.lineTo(818.99, 453.0)
    p.lineTo(818.34, 452.15)
    p.lineTo(817.93, 451.16)
    p.lineTo(817.79, 450.1)
    p.lineTo(817.79, 441.9)
    p.lineTo(817.93, 440.84)
    p.lineTo(818.34, 439.85)
    p.lineTo(818.99, 439.0)
    p.lineTo(819.84, 438.35)
    p.lineTo(820.83, 437.94)
    p.lineTo(821.89, 437.8)
    p.lineTo(829.11, 437.8)
    p.lineTo(830.17, 437.94)
    p.lineTo(831.16, 438.35)
    p.lineTo(832.01, 439.0)
    p.lineTo(832.66, 439.85)
    p.lineTo(833.07, 440.84)
    p.lineTo(833.21, 441.9)
    p.lineTo(833.21, 442.88)
    p.close()
    p.moveTo(815.6, 424.5)
    p.lineTo(815.21, 426.45)
    p.lineTo(814.11, 428.11)
    p.lineTo(812.45, 429.21)
    p.lineTo(810.5, 429.6)
    p.lineTo(808.55, 429.21)
    p.lineTo(806.89, 428.11)
    p.lineTo(805.79, 426.45)
    p.lineTo(805.4, 424.5)
    p.lineTo(805.79, 422.55)
    p.lineTo(806.89, 420.89)
    p.lineTo(808.55, 419.79)
    p.lineTo(810.5, 419.4)
    p.lineTo(812.45, 419.79)
    p.lineTo(814.11, 420.89)
    p.lineTo(815.21, 422.55)
    p.close()
    p.moveTo(813.0, 424.5)
    p.lineTo(812.75, 423.42)
    p.lineTo(812.06, 422.55)
    p.lineTo(811.06, 422.06)
    p.lineTo(809.94, 422.06)
    p.lineTo(808.94, 422.55)
    p.lineTo(808.25, 423.42)
    p.lineTo(808.0, 424.5)
    p.lineTo(808.25, 425.58)
    p.lineTo(808.94, 426.45)
    p.lineTo(809.94, 426.94)
    p.lineTo(811.06, 426.94)
    p.lineTo(812.06, 426.45)
    p.lineTo(812.75, 425.58)
    p.close()
    return p
}

private func tbBuildTriUp() -> DashPath {
    let p = DashPath()
    p.moveTo(56.26, 447.0)
    p.lineTo(67.26, 465.0)
    p.lineTo(45.26, 465.0)
    p.close()
    return p
}

private func tbBuildTriDown() -> DashPath {
    let p = DashPath()
    p.moveTo(78.26, 447.0)
    p.lineTo(100.26, 447.0)
    p.lineTo(89.26, 465.0)
    p.close()
    return p
}

private func tbBuildDivCenter() -> DashPath {
    let p = DashPath()
    p.moveTo(292.32, 388.0)
    p.lineTo(292.93, 388.12)
    p.lineTo(293.45, 388.47)
    p.lineTo(293.8, 388.99)
    p.lineTo(293.92, 389.6)
    p.lineTo(293.92, 465.4)
    p.lineTo(293.8, 466.01)
    p.lineTo(293.45, 466.53)
    p.lineTo(292.93, 466.88)
    p.lineTo(292.32, 467.0)
    p.lineTo(292.12, 467.0)
    p.lineTo(291.51, 466.88)
    p.lineTo(290.99, 466.53)
    p.lineTo(290.64, 466.01)
    p.lineTo(290.52, 465.4)
    p.lineTo(290.52, 389.6)
    p.lineTo(290.64, 388.99)
    p.lineTo(290.99, 388.47)
    p.lineTo(291.51, 388.12)
    p.lineTo(292.12, 388.0)
    p.close()
    return p
}

private func tbBuildDivRight() -> DashPath {
    let p = DashPath()
    p.moveTo(698.4, 408.0)
    p.lineTo(698.94, 408.11)
    p.lineTo(699.39, 408.41)
    p.lineTo(699.69, 408.86)
    p.lineTo(699.8, 409.4)
    p.lineTo(699.8, 464.6)
    p.lineTo(699.69, 465.14)
    p.lineTo(699.39, 465.59)
    p.lineTo(698.94, 465.89)
    p.lineTo(698.4, 466.0)
    p.lineTo(698.4, 466.0)
    p.lineTo(697.86, 465.89)
    p.lineTo(697.41, 465.59)
    p.lineTo(697.11, 465.14)
    p.lineTo(697.0, 464.6)
    p.lineTo(697.0, 409.4)
    p.lineTo(697.11, 408.86)
    p.lineTo(697.41, 408.41)
    p.lineTo(697.86, 408.11)
    p.lineTo(698.4, 408.0)
    p.close()
    return p
}

private func tbBuildGearBoxGhost() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    return p
}

private func tbBuildGearCutout_0() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(521.74, 430.0)
    p.lineTo(528.2, 430.0)
    p.lineTo(528.2, 417.08)
    p.lineTo(548.94, 417.08)
    p.lineTo(550.7, 416.85)
    p.lineTo(552.34, 416.17)
    p.lineTo(553.75, 415.09)
    p.lineTo(554.83, 413.68)
    p.lineTo(555.51, 412.04)
    p.lineTo(555.74, 410.28)
    p.lineTo(555.74, 402.8)
    p.lineTo(555.51, 401.04)
    p.lineTo(554.83, 399.4)
    p.lineTo(553.75, 397.99)
    p.lineTo(552.34, 396.91)
    p.lineTo(550.7, 396.23)
    p.lineTo(548.94, 396.0)
    p.lineTo(521.74, 396.0)
    p.close()
    p.moveTo(528.2, 401.78)
    p.lineTo(546.56, 401.78)
    p.lineTo(547.6, 401.99)
    p.lineTo(548.48, 402.58)
    p.lineTo(549.07, 403.46)
    p.lineTo(549.28, 404.5)
    p.lineTo(549.28, 408.58)
    p.lineTo(549.07, 409.62)
    p.lineTo(548.48, 410.5)
    p.lineTo(547.6, 411.09)
    p.lineTo(546.56, 411.3)
    p.lineTo(528.2, 411.3)
    p.close()
    return p
}

private func tbBuildGearCutout_1() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(519.7, 430.0)
    p.lineTo(527.18, 430.0)
    p.lineTo(530.07, 422.52)
    p.lineTo(547.41, 422.52)
    p.lineTo(550.3, 430.0)
    p.lineTo(557.78, 430.0)
    p.lineTo(544.18, 396.0)
    p.lineTo(533.3, 396.0)
    p.close()
    p.moveTo(536.7, 401.78)
    p.lineTo(540.78, 401.78)
    p.lineTo(545.2, 416.74)
    p.lineTo(532.28, 416.74)
    p.close()
    return p
}

private func tbBuildGearCutout_2() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(530.58, 402.12)
    p.lineTo(538.06, 402.12)
    p.lineTo(538.06, 430.0)
    p.lineTo(544.86, 430.0)
    p.lineTo(544.86, 396.0)
    p.lineTo(530.58, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_3() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(527.52, 406.88)
    p.lineTo(527.52, 403.82)
    p.lineTo(527.68, 403.04)
    p.lineTo(528.12, 402.38)
    p.lineTo(528.78, 401.94)
    p.lineTo(529.56, 401.78)
    p.lineTo(547.92, 401.78)
    p.lineTo(548.7, 401.94)
    p.lineTo(549.36, 402.38)
    p.lineTo(549.8, 403.04)
    p.lineTo(549.96, 403.82)
    p.lineTo(549.96, 407.9)
    p.lineTo(549.8, 408.68)
    p.lineTo(549.36, 409.34)
    p.lineTo(548.7, 409.78)
    p.lineTo(547.92, 409.94)
    p.lineTo(527.52, 409.94)
    p.lineTo(525.76, 410.17)
    p.lineTo(524.12, 410.85)
    p.lineTo(522.71, 411.93)
    p.lineTo(521.63, 413.34)
    p.lineTo(520.95, 414.98)
    p.lineTo(520.72, 416.74)
    p.lineTo(520.72, 430.0)
    p.lineTo(556.76, 430.0)
    p.lineTo(556.76, 424.22)
    p.lineTo(527.52, 424.22)
    p.lineTo(527.52, 417.76)
    p.lineTo(527.68, 416.98)
    p.lineTo(528.12, 416.32)
    p.lineTo(528.78, 415.88)
    p.lineTo(529.56, 415.72)
    p.lineTo(549.62, 415.72)
    p.lineTo(551.38, 415.49)
    p.lineTo(553.02, 414.81)
    p.lineTo(554.43, 413.73)
    p.lineTo(555.51, 412.32)
    p.lineTo(556.19, 410.68)
    p.lineTo(556.42, 408.92)
    p.lineTo(556.42, 402.8)
    p.lineTo(556.19, 401.04)
    p.lineTo(555.51, 399.4)
    p.lineTo(554.43, 397.99)
    p.lineTo(553.02, 396.91)
    p.lineTo(551.38, 396.23)
    p.lineTo(549.62, 396.0)
    p.lineTo(527.86, 396.0)
    p.lineTo(526.1, 396.23)
    p.lineTo(524.46, 396.91)
    p.lineTo(523.05, 397.99)
    p.lineTo(521.97, 399.4)
    p.lineTo(521.29, 401.04)
    p.lineTo(521.06, 402.8)
    p.lineTo(521.06, 406.88)
    p.close()
    return p
}

private func tbBuildGearCutout_4() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(521.4, 401.78)
    p.lineTo(547.58, 401.78)
    p.lineTo(548.36, 401.94)
    p.lineTo(549.02, 402.38)
    p.lineTo(549.46, 403.04)
    p.lineTo(549.62, 403.82)
    p.lineTo(549.62, 407.9)
    p.lineTo(549.46, 408.68)
    p.lineTo(549.02, 409.34)
    p.lineTo(548.36, 409.78)
    p.lineTo(547.58, 409.94)
    p.lineTo(530.58, 409.94)
    p.lineTo(530.58, 415.72)
    p.lineTo(547.92, 415.72)
    p.lineTo(548.83, 415.9)
    p.lineTo(549.6, 416.42)
    p.lineTo(550.12, 417.19)
    p.lineTo(550.3, 418.1)
    p.lineTo(550.3, 421.84)
    p.lineTo(550.12, 422.75)
    p.lineTo(549.6, 423.52)
    p.lineTo(548.83, 424.04)
    p.lineTo(547.92, 424.22)
    p.lineTo(529.56, 424.22)
    p.lineTo(528.78, 424.06)
    p.lineTo(528.12, 423.62)
    p.lineTo(527.68, 422.96)
    p.lineTo(527.52, 422.18)
    p.lineTo(527.52, 419.46)
    p.lineTo(521.06, 419.46)
    p.lineTo(521.06, 423.2)
    p.lineTo(521.29, 424.96)
    p.lineTo(521.97, 426.6)
    p.lineTo(523.05, 428.01)
    p.lineTo(524.46, 429.09)
    p.lineTo(526.1, 429.77)
    p.lineTo(527.86, 430.0)
    p.lineTo(549.96, 430.0)
    p.lineTo(551.72, 429.77)
    p.lineTo(553.36, 429.09)
    p.lineTo(554.77, 428.01)
    p.lineTo(555.85, 426.6)
    p.lineTo(556.53, 424.96)
    p.lineTo(556.76, 423.2)
    p.lineTo(556.76, 419.12)
    p.lineTo(556.45, 417.26)
    p.lineTo(555.57, 415.6)
    p.lineTo(554.19, 414.32)
    p.lineTo(552.48, 413.54)
    p.lineTo(553.36, 413.0)
    p.lineTo(552.05, 412.47)
    p.lineTo(553.66, 411.74)
    p.lineTo(554.95, 410.53)
    p.lineTo(555.79, 408.97)
    p.lineTo(556.08, 407.22)
    p.lineTo(556.08, 402.46)
    p.lineTo(555.86, 400.79)
    p.lineTo(555.21, 399.23)
    p.lineTo(554.19, 397.89)
    p.lineTo(552.85, 396.87)
    p.lineTo(551.29, 396.22)
    p.lineTo(549.62, 396.0)
    p.lineTo(521.4, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_5() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(520.38, 416.4)
    p.lineTo(520.38, 422.52)
    p.lineTo(544.18, 422.52)
    p.lineTo(544.18, 430.0)
    p.lineTo(550.98, 430.0)
    p.lineTo(550.98, 422.52)
    p.lineTo(557.1, 422.52)
    p.lineTo(557.1, 416.74)
    p.lineTo(550.98, 416.74)
    p.lineTo(550.98, 396.0)
    p.lineTo(541.46, 396.0)
    p.close()
    p.moveTo(544.18, 401.78)
    p.lineTo(544.18, 416.74)
    p.lineTo(527.86, 416.74)
    p.close()
    return p
}

private func tbBuildGearCutout_6() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(521.06, 430.0)
    p.lineTo(556.42, 430.0)
    p.lineTo(556.42, 424.22)
    p.lineTo(527.52, 424.22)
    p.lineTo(527.52, 415.89)
    p.lineTo(552.34, 415.89)
    p.lineTo(552.34, 410.11)
    p.lineTo(527.52, 410.11)
    p.lineTo(527.52, 401.78)
    p.lineTo(555.74, 401.78)
    p.lineTo(555.74, 396.0)
    p.lineTo(521.06, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_7() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(521.06, 430.0)
    p.lineTo(547.58, 430.0)
    p.lineTo(549.87, 429.7)
    p.lineTo(552.0, 428.82)
    p.lineTo(553.83, 427.41)
    p.lineTo(555.24, 425.58)
    p.lineTo(556.12, 423.45)
    p.lineTo(556.42, 421.16)
    p.lineTo(556.42, 404.84)
    p.lineTo(556.12, 402.55)
    p.lineTo(555.24, 400.42)
    p.lineTo(553.83, 398.59)
    p.lineTo(552.0, 397.18)
    p.lineTo(549.87, 396.3)
    p.lineTo(547.58, 396.0)
    p.lineTo(521.06, 396.0)
    p.close()
    p.moveTo(527.52, 401.78)
    p.lineTo(546.22, 401.78)
    p.lineTo(547.38, 401.96)
    p.lineTo(548.42, 402.49)
    p.lineTo(549.25, 403.32)
    p.lineTo(549.78, 404.36)
    p.lineTo(549.96, 405.52)
    p.lineTo(549.96, 420.48)
    p.lineTo(549.78, 421.64)
    p.lineTo(549.25, 422.68)
    p.lineTo(548.42, 423.51)
    p.lineTo(547.38, 424.04)
    p.lineTo(546.22, 424.22)
    p.lineTo(527.52, 424.22)
    p.close()
    return p
}

private func tbBuildGearCutout_8() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(556.08, 405.86)
    p.lineTo(556.08, 402.46)
    p.lineTo(555.86, 400.79)
    p.lineTo(555.21, 399.23)
    p.lineTo(554.19, 397.89)
    p.lineTo(552.85, 396.87)
    p.lineTo(551.29, 396.22)
    p.lineTo(549.62, 396.0)
    p.lineTo(527.86, 396.0)
    p.lineTo(526.1, 396.23)
    p.lineTo(524.46, 396.91)
    p.lineTo(523.05, 397.99)
    p.lineTo(521.97, 399.4)
    p.lineTo(521.29, 401.04)
    p.lineTo(521.06, 402.8)
    p.lineTo(521.06, 408.92)
    p.lineTo(521.29, 410.68)
    p.lineTo(521.97, 412.32)
    p.lineTo(523.05, 413.73)
    p.lineTo(524.46, 414.81)
    p.lineTo(526.1, 415.49)
    p.lineTo(527.86, 415.72)
    p.lineTo(547.92, 415.72)
    p.lineTo(548.7, 415.88)
    p.lineTo(549.36, 416.32)
    p.lineTo(549.8, 416.98)
    p.lineTo(549.96, 417.76)
    p.lineTo(549.96, 422.18)
    p.lineTo(549.8, 422.96)
    p.lineTo(549.36, 423.62)
    p.lineTo(548.7, 424.06)
    p.lineTo(547.92, 424.22)
    p.lineTo(529.56, 424.22)
    p.lineTo(528.78, 424.06)
    p.lineTo(528.12, 423.62)
    p.lineTo(527.68, 422.96)
    p.lineTo(527.52, 422.18)
    p.lineTo(527.52, 419.8)
    p.lineTo(520.72, 419.8)
    p.lineTo(520.72, 423.2)
    p.lineTo(520.95, 424.96)
    p.lineTo(521.63, 426.6)
    p.lineTo(522.71, 428.01)
    p.lineTo(524.12, 429.09)
    p.lineTo(525.76, 429.77)
    p.lineTo(527.52, 430.0)
    p.lineTo(549.96, 430.0)
    p.lineTo(551.72, 429.77)
    p.lineTo(553.36, 429.09)
    p.lineTo(554.77, 428.01)
    p.lineTo(555.85, 426.6)
    p.lineTo(556.53, 424.96)
    p.lineTo(556.76, 423.2)
    p.lineTo(556.76, 416.74)
    p.lineTo(556.53, 414.98)
    p.lineTo(555.85, 413.34)
    p.lineTo(554.77, 411.93)
    p.lineTo(553.36, 410.85)
    p.lineTo(551.72, 410.17)
    p.lineTo(549.96, 409.94)
    p.lineTo(529.56, 409.94)
    p.lineTo(528.78, 409.78)
    p.lineTo(528.12, 409.34)
    p.lineTo(527.68, 408.68)
    p.lineTo(527.52, 407.9)
    p.lineTo(527.52, 403.82)
    p.lineTo(527.68, 403.04)
    p.lineTo(528.12, 402.38)
    p.lineTo(528.78, 401.94)
    p.lineTo(529.56, 401.78)
    p.lineTo(547.58, 401.78)
    p.lineTo(548.36, 401.94)
    p.lineTo(549.02, 402.38)
    p.lineTo(549.46, 403.04)
    p.lineTo(549.62, 403.82)
    p.lineTo(549.62, 405.86)
    p.close()
    return p
}

private func tbBuildGearCutout_9() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(556.42, 406.2)
    p.lineTo(556.42, 404.16)
    p.lineTo(556.14, 402.05)
    p.lineTo(555.33, 400.08)
    p.lineTo(554.03, 398.39)
    p.lineTo(552.34, 397.09)
    p.lineTo(550.37, 396.28)
    p.lineTo(548.26, 396.0)
    p.lineTo(529.22, 396.0)
    p.lineTo(527.11, 396.28)
    p.lineTo(525.14, 397.09)
    p.lineTo(523.45, 398.39)
    p.lineTo(522.15, 400.08)
    p.lineTo(521.34, 402.05)
    p.lineTo(521.06, 404.16)
    p.lineTo(521.06, 421.84)
    p.lineTo(521.34, 423.95)
    p.lineTo(522.15, 425.92)
    p.lineTo(523.45, 427.61)
    p.lineTo(525.14, 428.91)
    p.lineTo(527.11, 429.72)
    p.lineTo(529.22, 430.0)
    p.lineTo(548.26, 430.0)
    p.lineTo(550.37, 429.72)
    p.lineTo(552.34, 428.91)
    p.lineTo(554.03, 427.61)
    p.lineTo(555.33, 425.92)
    p.lineTo(556.14, 423.95)
    p.lineTo(556.42, 421.84)
    p.lineTo(556.42, 419.8)
    p.lineTo(549.62, 419.8)
    p.lineTo(549.62, 420.82)
    p.lineTo(549.45, 421.87)
    p.lineTo(548.97, 422.82)
    p.lineTo(548.22, 423.57)
    p.lineTo(547.27, 424.05)
    p.lineTo(546.22, 424.22)
    p.lineTo(531.26, 424.22)
    p.lineTo(530.21, 424.05)
    p.lineTo(529.26, 423.57)
    p.lineTo(528.51, 422.82)
    p.lineTo(528.03, 421.87)
    p.lineTo(527.86, 420.82)
    p.lineTo(527.86, 405.18)
    p.lineTo(528.03, 404.13)
    p.lineTo(528.51, 403.18)
    p.lineTo(529.26, 402.43)
    p.lineTo(530.21, 401.95)
    p.lineTo(531.26, 401.78)
    p.lineTo(546.22, 401.78)
    p.lineTo(547.27, 401.95)
    p.lineTo(548.22, 402.43)
    p.lineTo(548.97, 403.18)
    p.lineTo(549.45, 404.13)
    p.lineTo(549.62, 405.18)
    p.lineTo(549.62, 406.2)
    p.close()
    return p
}

private func tbBuildGearCutout_10() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(521.74, 430.0)
    p.lineTo(528.54, 430.0)
    p.lineTo(528.54, 416.06)
    p.lineTo(551.66, 416.06)
    p.lineTo(551.66, 410.28)
    p.lineTo(528.54, 410.28)
    p.lineTo(528.54, 401.78)
    p.lineTo(555.74, 401.78)
    p.lineTo(555.74, 396.0)
    p.lineTo(521.74, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_11() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(521.06, 430.0)
    p.lineTo(527.86, 430.0)
    p.lineTo(527.86, 404.84)
    p.lineTo(548.26, 430.0)
    p.lineTo(556.42, 430.0)
    p.lineTo(556.42, 396.0)
    p.lineTo(549.62, 396.0)
    p.lineTo(549.62, 421.16)
    p.lineTo(529.22, 396.0)
    p.lineTo(521.06, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_12() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(521.74, 430.0)
    p.lineTo(528.54, 430.0)
    p.lineTo(528.54, 416.06)
    p.lineTo(541.12, 416.06)
    p.lineTo(548.6, 430.0)
    p.lineTo(556.42, 430.0)
    p.lineTo(550.02, 415.83)
    p.lineTo(551.66, 415.15)
    p.lineTo(553.07, 414.07)
    p.lineTo(554.15, 412.66)
    p.lineTo(554.83, 411.02)
    p.lineTo(555.06, 409.26)
    p.lineTo(555.06, 402.8)
    p.lineTo(554.83, 401.04)
    p.lineTo(554.15, 399.4)
    p.lineTo(553.07, 397.99)
    p.lineTo(551.66, 396.91)
    p.lineTo(550.02, 396.23)
    p.lineTo(548.26, 396.0)
    p.lineTo(521.74, 396.0)
    p.close()
    p.moveTo(528.54, 401.78)
    p.lineTo(545.88, 401.78)
    p.lineTo(546.92, 401.99)
    p.lineTo(547.8, 402.58)
    p.lineTo(548.39, 403.46)
    p.lineTo(548.6, 404.5)
    p.lineTo(548.6, 407.9)
    p.lineTo(548.39, 408.94)
    p.lineTo(547.8, 409.82)
    p.lineTo(546.92, 410.41)
    p.lineTo(545.88, 410.62)
    p.lineTo(528.54, 410.62)
    p.close()
    return p
}

private func tbBuildGearCutout_13() -> DashPath {
    let p = DashPath()
    p.moveTo(564.74, 388.0)
    p.lineTo(566.81, 388.27)
    p.lineTo(568.74, 389.07)
    p.lineTo(570.4, 390.34)
    p.lineTo(571.67, 392.0)
    p.lineTo(572.47, 393.93)
    p.lineTo(572.74, 396.0)
    p.lineTo(572.74, 430.0)
    p.lineTo(572.47, 432.07)
    p.lineTo(571.67, 434.0)
    p.lineTo(570.4, 435.66)
    p.lineTo(568.74, 436.93)
    p.lineTo(566.81, 437.73)
    p.lineTo(564.74, 438.0)
    p.lineTo(512.74, 438.0)
    p.lineTo(510.67, 437.73)
    p.lineTo(508.74, 436.93)
    p.lineTo(507.08, 435.66)
    p.lineTo(505.81, 434.0)
    p.lineTo(505.01, 432.07)
    p.lineTo(504.74, 430.0)
    p.lineTo(504.74, 396.0)
    p.lineTo(505.01, 393.93)
    p.lineTo(505.81, 392.0)
    p.lineTo(507.08, 390.34)
    p.lineTo(508.74, 389.07)
    p.lineTo(510.67, 388.27)
    p.lineTo(512.74, 388.0)
    p.close()
    p.moveTo(525.14, 416.06)
    p.lineTo(552.34, 416.06)
    p.lineTo(552.34, 409.94)
    p.lineTo(525.14, 409.94)
    p.close()
    return p
}

private func tbBuildAllGearCutouts() -> [DashPath] {
    return [
        tbBuildGearCutout_0(),
        tbBuildGearCutout_1(),
        tbBuildGearCutout_2(),
        tbBuildGearCutout_3(),
        tbBuildGearCutout_4(),
        tbBuildGearCutout_5(),
        tbBuildGearCutout_6(),
        tbBuildGearCutout_7(),
        tbBuildGearCutout_8(),
        tbBuildGearCutout_9(),
        tbBuildGearCutout_10(),
        tbBuildGearCutout_11(),
        tbBuildGearCutout_12(),
        tbBuildGearCutout_13()
    ]
}

private func tbBuildNavUnitGlyph_0() -> DashPath {
    let p = DashPath()
    p.moveTo(4.0, 0.0)
    p.lineTo(31.0, 0.0)
    p.lineTo(61.0, 68.0)
    p.lineTo(91.0, 0.0)
    p.lineTo(118.0, 0.0)
    p.lineTo(118.0, 100.0)
    p.lineTo(98.0, 100.0)
    p.lineTo(98.0, 30.0)
    p.lineTo(69.0, 96.0)
    p.lineTo(53.0, 96.0)
    p.lineTo(24.0, 30.0)
    p.lineTo(24.0, 100.0)
    p.lineTo(4.0, 100.0)
    p.close()
    return p
}

private func tbBuildNavUnitGlyph_1() -> DashPath {
    let p = DashPath()
    p.moveTo(4.0, 0.0)
    p.lineTo(24.0, 0.0)
    p.lineTo(24.0, 42.0)
    p.lineTo(69.0, 0.0)
    p.lineTo(95.0, 0.0)
    p.lineTo(49.0, 45.0)
    p.lineTo(97.0, 100.0)
    p.lineTo(71.0, 100.0)
    p.lineTo(34.0, 57.0)
    p.lineTo(24.0, 66.0)
    p.lineTo(24.0, 100.0)
    p.lineTo(4.0, 100.0)
    p.close()
    return p
}

// MARK: - Precomputed Monochrome LCD Weather Icons (Right Pocket cx=514, cy=222)

private func tbBuildWxCloudFgDay() -> DashPath {
    let p = DashPath()
    p.moveTo(484.41, 236.63)
    p.lineTo(483.96, 234.94)
    p.lineTo(484.2, 232.9)
    p.lineTo(485.19, 231.02)
    p.lineTo(486.74, 229.48)
    p.lineTo(488.61, 228.25)
    p.lineTo(490.73, 227.53)
    p.lineTo(492.92, 227.28)
    p.lineTo(494.75, 227.32)
    p.lineTo(496.12, 224.12)
    p.lineTo(498.18, 221.32)
    p.lineTo(500.81, 219.05)
    p.lineTo(503.91, 217.44)
    p.lineTo(507.28, 216.56)
    p.lineTo(510.77, 216.47)
    p.lineTo(514.18, 217.16)
    p.lineTo(517.35, 218.6)
    p.lineTo(520.1, 220.73)
    p.lineTo(522.29, 223.43)
    p.lineTo(523.82, 226.56)
    p.lineTo(525.64, 226.15)
    p.lineTo(527.52, 226.22)
    p.lineTo(529.33, 226.78)
    p.lineTo(530.96, 227.77)
    p.lineTo(532.29, 229.13)
    p.lineTo(533.26, 230.77)
    p.lineTo(533.78, 232.6)
    p.lineTo(533.82, 234.49)
    p.lineTo(533.38, 236.33)
    p.lineTo(532.5, 238.01)
    p.lineTo(531.22, 239.42)
    p.lineTo(529.63, 240.46)
    p.lineTo(527.84, 241.06)
    p.lineTo(525.95, 241.2)
    p.lineTo(492.68, 241.24)
    p.lineTo(490.56, 241.11)
    p.lineTo(488.48, 240.53)
    p.lineTo(486.66, 239.5)
    p.lineTo(485.27, 238.17)
    p.close()
    return p
}

private func tbBuildWxCloudHaloDayClip() -> DashPath {
    let p = DashPath()
    p.moveTo(460.0, 168.0)
    p.lineTo(568.0, 168.0)
    p.lineTo(568.0, 276.0)
    p.lineTo(460.0, 276.0)
    p.close()
    p.moveTo(481.12, 236.46)
    p.lineTo(480.88, 233.99)
    p.lineTo(481.43, 231.39)
    p.lineTo(482.83, 229.0)
    p.lineTo(484.92, 226.98)
    p.lineTo(487.45, 225.48)
    p.lineTo(490.29, 224.55)
    p.lineTo(492.51, 224.28)
    p.lineTo(494.12, 221.13)
    p.lineTo(496.48, 218.26)
    p.lineTo(499.45, 215.97)
    p.lineTo(502.94, 214.33)
    p.lineTo(506.7, 213.44)
    p.lineTo(510.64, 213.3)
    p.lineTo(514.54, 213.95)
    p.lineTo(518.16, 215.42)
    p.lineTo(521.38, 217.68)
    p.lineTo(523.98, 220.62)
    p.lineTo(525.51, 222.98)
    p.lineTo(527.84, 223.08)
    p.lineTo(530.27, 223.77)
    p.lineTo(532.49, 225.07)
    p.lineTo(534.3, 226.88)
    p.lineTo(535.67, 229.14)
    p.lineTo(536.49, 231.7)
    p.lineTo(536.7, 234.37)
    p.lineTo(536.29, 237.04)
    p.lineTo(535.19, 239.5)
    p.lineTo(533.48, 241.55)
    p.lineTo(531.23, 243.09)
    p.lineTo(528.59, 244.01)
    p.lineTo(525.92, 244.36)
    p.lineTo(492.61, 244.39)
    p.lineTo(489.74, 244.18)
    p.lineTo(487.07, 243.33)
    p.lineTo(484.71, 241.86)
    p.lineTo(482.8, 239.84)
    p.lineTo(481.6, 237.89)
    p.close()
    return p
}

private func tbBuildWxCloudFgOvercast() -> DashPath {
    let p = DashPath()
    p.moveTo(482.34, 235.24)
    p.lineTo(481.87, 233.5)
    p.lineTo(482.12, 231.42)
    p.lineTo(483.13, 229.5)
    p.lineTo(484.71, 227.92)
    p.lineTo(486.63, 226.66)
    p.lineTo(488.8, 225.93)
    p.lineTo(491.03, 225.67)
    p.lineTo(492.91, 225.71)
    p.lineTo(494.31, 222.45)
    p.lineTo(496.41, 219.58)
    p.lineTo(499.1, 217.26)
    p.lineTo(502.26, 215.62)
    p.lineTo(505.71, 214.72)
    p.lineTo(509.28, 214.62)
    p.lineTo(512.77, 215.33)
    p.lineTo(516.0, 216.8)
    p.lineTo(518.81, 218.98)
    p.lineTo(521.06, 221.73)
    p.lineTo(522.62, 224.94)
    p.lineTo(524.48, 224.52)
    p.lineTo(526.4, 224.59)
    p.lineTo(528.25, 225.16)
    p.lineTo(529.92, 226.17)
    p.lineTo(531.28, 227.57)
    p.lineTo(532.27, 229.24)
    p.lineTo(532.8, 231.11)
    p.lineTo(532.84, 233.05)
    p.lineTo(532.39, 234.93)
    p.lineTo(531.49, 236.65)
    p.lineTo(530.18, 238.08)
    p.lineTo(528.56, 239.14)
    p.lineTo(526.73, 239.76)
    p.lineTo(524.8, 239.9)
    p.lineTo(490.79, 239.95)
    p.lineTo(488.62, 239.81)
    p.lineTo(486.49, 239.21)
    p.lineTo(484.64, 238.17)
    p.lineTo(483.21, 236.81)
    p.close()
    return p
}

private func tbBuildWxCloudHaloOvercastClip() -> DashPath {
    let p = DashPath()
    p.moveTo(460.0, 168.0)
    p.lineTo(568.0, 168.0)
    p.lineTo(568.0, 276.0)
    p.lineTo(460.0, 276.0)
    p.close()
    p.moveTo(478.97, 235.05)
    p.lineTo(478.73, 232.54)
    p.lineTo(479.29, 229.88)
    p.lineTo(480.72, 227.43)
    p.lineTo(482.85, 225.37)
    p.lineTo(485.44, 223.83)
    p.lineTo(488.34, 222.89)
    p.lineTo(490.61, 222.61)
    p.lineTo(492.26, 219.39)
    p.lineTo(494.67, 216.46)
    p.lineTo(497.71, 214.11)
    p.lineTo(501.28, 212.43)
    p.lineTo(505.12, 211.53)
    p.lineTo(509.14, 211.39)
    p.lineTo(513.13, 212.05)
    p.lineTo(516.83, 213.55)
    p.lineTo(520.12, 215.86)
    p.lineTo(522.78, 218.87)
    p.lineTo(524.35, 221.28)
    p.lineTo(526.73, 221.38)
    p.lineTo(529.21, 222.08)
    p.lineTo(531.48, 223.41)
    p.lineTo(533.34, 225.26)
    p.lineTo(534.73, 227.57)
    p.lineTo(535.57, 230.19)
    p.lineTo(535.78, 232.92)
    p.lineTo(535.36, 235.65)
    p.lineTo(534.24, 238.17)
    p.lineTo(532.5, 240.26)
    p.lineTo(530.19, 241.84)
    p.lineTo(527.5, 242.78)
    p.lineTo(524.77, 243.13)
    p.lineTo(490.72, 243.16)
    p.lineTo(487.78, 242.95)
    p.lineTo(485.06, 242.08)
    p.lineTo(482.64, 240.58)
    p.lineTo(480.69, 238.51)
    p.lineTo(479.46, 236.52)
    p.close()
    return p
}

private func tbBuildWxCloudBackOvercast() -> DashPath {
    let p = DashPath()
    p.moveTo(499.15, 221.46)
    p.lineTo(498.76, 219.99)
    p.lineTo(498.97, 218.22)
    p.lineTo(499.83, 216.59)
    p.lineTo(501.16, 215.26)
    p.lineTo(502.79, 214.19)
    p.lineTo(504.63, 213.57)
    p.lineTo(506.52, 213.35)
    p.lineTo(508.11, 213.38)
    p.lineTo(509.3, 210.62)
    p.lineTo(511.08, 208.19)
    p.lineTo(513.36, 206.22)
    p.lineTo(516.04, 204.82)
    p.lineTo(518.97, 204.07)
    p.lineTo(521.99, 203.98)
    p.lineTo(524.95, 204.58)
    p.lineTo(527.69, 205.83)
    p.lineTo(530.08, 207.68)
    p.lineTo(531.98, 210.01)
    p.lineTo(533.31, 212.73)
    p.lineTo(534.88, 212.37)
    p.lineTo(536.51, 212.44)
    p.lineTo(538.08, 212.92)
    p.lineTo(539.49, 213.78)
    p.lineTo(540.65, 214.95)
    p.lineTo(541.48, 216.38)
    p.lineTo(541.93, 217.96)
    p.lineTo(541.97, 219.6)
    p.lineTo(541.59, 221.2)
    p.lineTo(540.82, 222.66)
    p.lineTo(539.71, 223.87)
    p.lineTo(538.34, 224.77)
    p.lineTo(536.79, 225.29)
    p.lineTo(535.15, 225.41)
    p.lineTo(506.32, 225.45)
    p.lineTo(504.48, 225.33)
    p.lineTo(502.67, 224.83)
    p.lineTo(501.1, 223.94)
    p.lineTo(499.89, 222.79)
    p.close()
    return p
}

private func tbBuildWxCloudRain() -> DashPath {
    let p = DashPath()
    p.moveTo(486.75, 220.4)
    p.lineTo(486.26, 218.56)
    p.lineTo(486.52, 216.34)
    p.lineTo(487.6, 214.29)
    p.lineTo(489.28, 212.61)
    p.lineTo(491.32, 211.27)
    p.lineTo(493.63, 210.49)
    p.lineTo(496.01, 210.21)
    p.lineTo(498.01, 210.26)
    p.lineTo(499.5, 206.78)
    p.lineTo(501.74, 203.73)
    p.lineTo(504.61, 201.25)
    p.lineTo(507.97, 199.5)
    p.lineTo(511.65, 198.55)
    p.lineTo(515.44, 198.45)
    p.lineTo(519.16, 199.2)
    p.lineTo(522.61, 200.77)
    p.lineTo(525.6, 203.09)
    p.lineTo(527.99, 206.02)
    p.lineTo(529.66, 209.43)
    p.lineTo(531.64, 208.99)
    p.lineTo(533.69, 209.07)
    p.lineTo(535.66, 209.67)
    p.lineTo(537.43, 210.75)
    p.lineTo(538.88, 212.23)
    p.lineTo(539.93, 214.02)
    p.lineTo(540.5, 216.01)
    p.lineTo(540.54, 218.07)
    p.lineTo(540.07, 220.08)
    p.lineTo(539.11, 221.91)
    p.lineTo(537.71, 223.43)
    p.lineTo(535.99, 224.57)
    p.lineTo(534.04, 225.22)
    p.lineTo(531.98, 225.37)
    p.lineTo(495.75, 225.42)
    p.lineTo(493.44, 225.27)
    p.lineTo(491.17, 224.64)
    p.lineTo(489.2, 223.52)
    p.lineTo(487.68, 222.08)
    p.close()
    return p
}

private func tbBuildWxCloudThunder() -> DashPath {
    let p = DashPath()
    p.moveTo(486.75, 218.88)
    p.lineTo(486.26, 217.04)
    p.lineTo(486.52, 214.82)
    p.lineTo(487.6, 212.77)
    p.lineTo(489.28, 211.09)
    p.lineTo(491.32, 209.75)
    p.lineTo(493.63, 208.97)
    p.lineTo(496.01, 208.69)
    p.lineTo(498.01, 208.74)
    p.lineTo(499.5, 205.26)
    p.lineTo(501.74, 202.21)
    p.lineTo(504.61, 199.73)
    p.lineTo(507.97, 197.98)
    p.lineTo(511.65, 197.03)
    p.lineTo(515.44, 196.93)
    p.lineTo(519.16, 197.68)
    p.lineTo(522.61, 199.25)
    p.lineTo(525.6, 201.57)
    p.lineTo(527.99, 204.5)
    p.lineTo(529.66, 207.91)
    p.lineTo(531.64, 207.47)
    p.lineTo(533.69, 207.55)
    p.lineTo(535.66, 208.15)
    p.lineTo(537.43, 209.23)
    p.lineTo(538.88, 210.71)
    p.lineTo(539.93, 212.5)
    p.lineTo(540.5, 214.49)
    p.lineTo(540.54, 216.55)
    p.lineTo(540.07, 218.56)
    p.lineTo(539.11, 220.39)
    p.lineTo(537.71, 221.91)
    p.lineTo(535.99, 223.05)
    p.lineTo(534.04, 223.7)
    p.lineTo(531.98, 223.85)
    p.lineTo(495.75, 223.9)
    p.lineTo(493.44, 223.75)
    p.lineTo(491.17, 223.12)
    p.lineTo(489.2, 222.0)
    p.lineTo(487.68, 220.56)
    p.close()
    return p
}

private func tbBuildWxCloudSnow() -> DashPath {
    let p = DashPath()
    p.moveTo(486.75, 219.64)
    p.lineTo(486.26, 217.8)
    p.lineTo(486.52, 215.58)
    p.lineTo(487.6, 213.53)
    p.lineTo(489.28, 211.85)
    p.lineTo(491.32, 210.51)
    p.lineTo(493.63, 209.73)
    p.lineTo(496.01, 209.45)
    p.lineTo(498.01, 209.5)
    p.lineTo(499.5, 206.02)
    p.lineTo(501.74, 202.97)
    p.lineTo(504.61, 200.49)
    p.lineTo(507.97, 198.74)
    p.lineTo(511.65, 197.79)
    p.lineTo(515.44, 197.69)
    p.lineTo(519.16, 198.44)
    p.lineTo(522.61, 200.01)
    p.lineTo(525.6, 202.33)
    p.lineTo(527.99, 205.26)
    p.lineTo(529.66, 208.67)
    p.lineTo(531.64, 208.23)
    p.lineTo(533.69, 208.31)
    p.lineTo(535.66, 208.91)
    p.lineTo(537.43, 209.99)
    p.lineTo(538.88, 211.47)
    p.lineTo(539.93, 213.26)
    p.lineTo(540.5, 215.25)
    p.lineTo(540.54, 217.31)
    p.lineTo(540.07, 219.32)
    p.lineTo(539.11, 221.15)
    p.lineTo(537.71, 222.67)
    p.lineTo(535.99, 223.81)
    p.lineTo(534.04, 224.46)
    p.lineTo(531.98, 224.61)
    p.lineTo(495.75, 224.66)
    p.lineTo(493.44, 224.51)
    p.lineTo(491.17, 223.88)
    p.lineTo(489.2, 222.76)
    p.lineTo(487.68, 221.32)
    p.close()
    return p
}

private func tbBuildWxCloudFog() -> DashPath {
    let p = DashPath()
    p.moveTo(487.86, 218.64)
    p.lineTo(487.39, 216.87)
    p.lineTo(487.64, 214.74)
    p.lineTo(488.67, 212.77)
    p.lineTo(490.29, 211.17)
    p.lineTo(492.25, 209.88)
    p.lineTo(494.46, 209.13)
    p.lineTo(496.75, 208.87)
    p.lineTo(498.66, 208.91)
    p.lineTo(500.09, 205.57)
    p.lineTo(502.24, 202.64)
    p.lineTo(504.99, 200.27)
    p.lineTo(508.22, 198.59)
    p.lineTo(511.74, 197.68)
    p.lineTo(515.39, 197.58)
    p.lineTo(518.95, 198.3)
    p.lineTo(522.26, 199.81)
    p.lineTo(525.13, 202.03)
    p.lineTo(527.42, 204.84)
    p.lineTo(529.02, 208.11)
    p.lineTo(530.92, 207.69)
    p.lineTo(532.88, 207.76)
    p.lineTo(534.77, 208.34)
    p.lineTo(536.48, 209.38)
    p.lineTo(537.87, 210.8)
    p.lineTo(538.88, 212.52)
    p.lineTo(539.42, 214.42)
    p.lineTo(539.46, 216.4)
    p.lineTo(539.0, 218.32)
    p.lineTo(538.08, 220.08)
    p.lineTo(536.75, 221.55)
    p.lineTo(535.09, 222.63)
    p.lineTo(533.22, 223.26)
    p.lineTo(531.25, 223.4)
    p.lineTo(496.5, 223.45)
    p.lineTo(494.28, 223.31)
    p.lineTo(492.1, 222.7)
    p.lineTo(490.21, 221.63)
    p.lineTo(488.75, 220.25)
    p.close()
    return p
}

private func tbBuildWxSunCoreMain() -> DashPath {
    let p = DashPath()
    p.moveTo(528.06, 222.0)
    p.lineTo(527.37, 226.34)
    p.lineTo(525.37, 230.26)
    p.lineTo(522.26, 233.37)
    p.lineTo(518.34, 235.37)
    p.lineTo(514.0, 236.06)
    p.lineTo(509.66, 235.37)
    p.lineTo(505.74, 233.37)
    p.lineTo(502.63, 230.26)
    p.lineTo(500.63, 226.34)
    p.lineTo(499.94, 222.0)
    p.lineTo(500.63, 217.66)
    p.lineTo(502.63, 213.74)
    p.lineTo(505.74, 210.63)
    p.lineTo(509.66, 208.63)
    p.lineTo(514.0, 207.94)
    p.lineTo(518.34, 208.63)
    p.lineTo(522.26, 210.63)
    p.lineTo(525.37, 213.74)
    p.lineTo(527.37, 217.66)
    p.close()
    return p
}

private func tbBuildWxSunCorePeek() -> DashPath {
    let p = DashPath()
    p.moveTo(535.66, 211.36)
    p.lineTo(535.12, 214.77)
    p.lineTo(533.56, 217.84)
    p.lineTo(531.12, 220.28)
    p.lineTo(528.05, 221.84)
    p.lineTo(524.64, 222.38)
    p.lineTo(521.23, 221.84)
    p.lineTo(518.16, 220.28)
    p.lineTo(515.72, 217.84)
    p.lineTo(514.16, 214.77)
    p.lineTo(513.62, 211.36)
    p.lineTo(514.16, 207.95)
    p.lineTo(515.72, 204.88)
    p.lineTo(518.16, 202.44)
    p.lineTo(521.23, 200.88)
    p.lineTo(524.64, 200.34)
    p.lineTo(528.05, 200.88)
    p.lineTo(531.12, 202.44)
    p.lineTo(533.56, 204.88)
    p.lineTo(535.12, 207.95)
    p.close()
    return p
}

private func tbBuildWxCrescentNight() -> DashPath {
    let p = DashPath()
    p.moveTo(530.74, 238.94)
    p.lineTo(527.66, 242.23)
    p.lineTo(524.05, 244.91)
    p.lineTo(520.01, 246.91)
    p.lineTo(515.68, 248.15)
    p.lineTo(511.2, 248.6)
    p.lineTo(506.71, 248.24)
    p.lineTo(502.36, 247.08)
    p.lineTo(498.29, 245.16)
    p.lineTo(494.62, 242.55)
    p.lineTo(491.48, 239.32)
    p.lineTo(488.97, 235.58)
    p.lineTo(487.17, 231.45)
    p.lineTo(486.13, 227.07)
    p.lineTo(485.9, 222.57)
    p.lineTo(486.47, 218.1)
    p.lineTo(487.84, 213.81)
    p.lineTo(489.94, 209.83)
    p.lineTo(492.73, 206.29)
    p.lineTo(496.11, 203.31)
    p.lineTo(499.96, 200.98)
    p.lineTo(504.17, 199.38)
    p.lineTo(508.6, 198.55)
    p.lineTo(513.1, 198.53)
    p.lineTo(517.53, 199.32)
    p.lineTo(514.08, 200.29)
    p.lineTo(510.85, 201.83)
    p.lineTo(507.92, 203.9)
    p.lineTo(505.39, 206.43)
    p.lineTo(503.32, 209.36)
    p.lineTo(501.77, 212.59)
    p.lineTo(500.8, 216.04)
    p.lineTo(500.43, 219.61)
    p.lineTo(500.67, 223.19)
    p.lineTo(501.51, 226.67)
    p.lineTo(502.93, 229.96)
    p.lineTo(504.88, 232.97)
    p.lineTo(507.32, 235.59)
    p.lineTo(510.17, 237.77)
    p.lineTo(513.34, 239.44)
    p.lineTo(516.75, 240.54)
    p.lineTo(520.3, 241.04)
    p.lineTo(523.88, 240.94)
    p.lineTo(527.4, 240.23)
    p.close()
    p.moveTo(529.52, 212.99)
    p.lineTo(524.95, 214.43)
    p.lineTo(523.5, 219.01)
    p.lineTo(522.05, 214.43)
    p.lineTo(517.48, 212.99)
    p.lineTo(522.05, 211.54)
    p.lineTo(523.5, 206.97)
    p.lineTo(524.95, 211.54)
    p.close()
    p.moveTo(536.54, 224.02)
    p.lineTo(533.49, 224.99)
    p.lineTo(532.53, 228.03)
    p.lineTo(531.56, 224.99)
    p.lineTo(528.52, 224.02)
    p.lineTo(531.56, 223.06)
    p.lineTo(532.53, 220.01)
    p.lineTo(533.49, 223.06)
    p.close()
    return p
}

private func tbBuildWxCrescentCloudy() -> DashPath {
    let p = DashPath()
    p.moveTo(538.75, 221.17)
    p.lineTo(536.79, 223.26)
    p.lineTo(534.49, 224.97)
    p.lineTo(531.92, 226.24)
    p.lineTo(529.17, 227.03)
    p.lineTo(526.31, 227.32)
    p.lineTo(523.46, 227.09)
    p.lineTo(520.69, 226.35)
    p.lineTo(518.09, 225.13)
    p.lineTo(515.76, 223.47)
    p.lineTo(513.76, 221.41)
    p.lineTo(512.17, 219.03)
    p.lineTo(511.02, 216.41)
    p.lineTo(510.36, 213.62)
    p.lineTo(510.21, 210.76)
    p.lineTo(510.58, 207.91)
    p.lineTo(511.44, 205.18)
    p.lineTo(512.79, 202.65)
    p.lineTo(514.56, 200.4)
    p.lineTo(516.71, 198.5)
    p.lineTo(519.16, 197.02)
    p.lineTo(521.84, 196.0)
    p.lineTo(524.66, 195.47)
    p.lineTo(527.52, 195.46)
    p.lineTo(530.34, 195.96)
    p.lineTo(528.15, 196.58)
    p.lineTo(526.09, 197.56)
    p.lineTo(524.23, 198.87)
    p.lineTo(522.61, 200.49)
    p.lineTo(521.3, 202.35)
    p.lineTo(520.31, 204.41)
    p.lineTo(519.7, 206.6)
    p.lineTo(519.46, 208.87)
    p.lineTo(519.61, 211.15)
    p.lineTo(520.14, 213.37)
    p.lineTo(521.05, 215.46)
    p.lineTo(522.29, 217.37)
    p.lineTo(523.84, 219.04)
    p.lineTo(525.66, 220.43)
    p.lineTo(527.68, 221.49)
    p.lineTo(529.85, 222.19)
    p.lineTo(532.1, 222.51)
    p.lineTo(534.38, 222.45)
    p.lineTo(536.62, 221.99)
    p.close()
    return p
}

private func tbBuildWxBolt() -> DashPath {
    let p = DashPath()
    p.moveTo(513.24, 229.6)
    p.lineTo(523.88, 229.6)
    p.lineTo(517.04, 239.48)
    p.lineTo(525.4, 239.48)
    p.lineTo(509.44, 254.68)
    p.lineTo(513.24, 242.52)
    p.lineTo(505.64, 242.52)
    p.close()
    return p
}

private func tbDrawWxSunRaysMain(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 535.28, y1: 222.0, x2: 544.02, y2: 222.0, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 529.05, y1: 237.05, x2: 535.23, y2: 243.23, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 514.0, y1: 243.28, x2: 514.0, y2: 252.02, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 498.95, y1: 237.05, x2: 492.77, y2: 243.23, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 492.72, y1: 222.0, x2: 483.98, y2: 222.0, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 498.95, y1: 206.95, x2: 492.77, y2: 200.77, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 514.0, y1: 200.72, x2: 514.0, y2: 191.98, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 529.05, y1: 206.95, x2: 535.23, y2: 200.77, color: color, width: 5.47, cap: DashLineCap.round)
}

private func tbDrawWxSunRaysPeek(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 512.82, y1: 199.54, x2: 508.52, y2: 195.24, color: color, width: 4.41, cap: DashLineCap.round)
    canvas.drawLine(x1: 524.64, y1: 194.64, x2: 524.64, y2: 188.56, color: color, width: 4.41, cap: DashLineCap.round)
    canvas.drawLine(x1: 536.46, y1: 199.54, x2: 540.76, y2: 195.24, color: color, width: 4.41, cap: DashLineCap.round)
    canvas.drawLine(x1: 541.36, y1: 211.36, x2: 547.44, y2: 211.36, color: color, width: 4.41, cap: DashLineCap.round)
    canvas.drawLine(x1: 536.46, y1: 223.18, x2: 540.76, y2: 227.48, color: color, width: 4.41, cap: DashLineCap.round)
}

private func tbDrawWxRainLines(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 500.32, y1: 234.92, x2: 495.0, y2: 248.6, color: color, width: 4.94, cap: DashLineCap.round)
    canvas.drawLine(x1: 515.52, y1: 234.92, x2: 510.2, y2: 248.6, color: color, width: 4.94, cap: DashLineCap.round)
    canvas.drawLine(x1: 530.72, y1: 234.92, x2: 525.4, y2: 248.6, color: color, width: 4.94, cap: DashLineCap.round)
}

private func tbDrawWxThunderLines(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 496.52, y1: 234.16, x2: 491.96, y2: 245.56, color: color, width: 4.56, cap: DashLineCap.round)
    canvas.drawLine(x1: 534.52, y1: 234.16, x2: 529.96, y2: 245.56, color: color, width: 4.56, cap: DashLineCap.round)
}

private func tbDrawWxSnowLines(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 490.82, y1: 240.24, x2: 503.74, y2: 240.24, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 494.05, y1: 234.65, x2: 500.51, y2: 245.83, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 500.51, y1: 234.65, x2: 494.05, y2: 245.83, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 507.54, y1: 246.32, x2: 520.46, y2: 246.32, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 510.77, y1: 240.73, x2: 517.23, y2: 251.91, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 517.23, y1: 240.73, x2: 510.77, y2: 251.91, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 524.26, y1: 240.24, x2: 537.18, y2: 240.24, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 527.49, y1: 234.65, x2: 533.95, y2: 245.83, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 533.95, y1: 234.65, x2: 527.49, y2: 245.83, color: color, width: 3.04, cap: DashLineCap.round)
}

private func tbDrawWxFogLines(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 489.68, y1: 234.92, x2: 538.32, y2: 234.92, color: color, width: 5.17, cap: DashLineCap.round)
    canvas.drawLine(x1: 495.76, y1: 246.32, x2: 532.24, y2: 246.32, color: color, width: 5.17, cap: DashLineCap.round)
}

// MARK: - Precomputed Simple Monochrome LCD Navigation Icons (Left Pocket cx=100, cy=202)

private func tbBuildNavFill_0() -> DashPath {
    let p = DashPath()
    p.moveTo(100.0, 175.12)
    p.lineTo(114.72, 193.68)
    p.lineTo(85.28, 193.68)
    p.close()
    return p
}

private func tbBuildNavStrokes_0() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(100.0, 226.32)
    s0.lineTo(100.0, 190.48)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_1() -> DashPath {
    let p = DashPath()
    p.moveTo(74.4, 194.32)
    p.lineTo(92.32, 179.92)
    p.lineTo(92.32, 208.72)
    p.close()
    return p
}

private func tbBuildNavStrokes_1() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(111.52, 226.32)
    s0.lineTo(111.52, 204.56)
    s0.lineTo(111.17, 201.91)
    s0.lineTo(110.15, 199.44)
    s0.lineTo(108.52, 197.32)
    s0.lineTo(106.4, 195.69)
    s0.lineTo(103.93, 194.67)
    s0.lineTo(101.28, 194.32)
    s0.lineTo(89.76, 194.32)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_2() -> DashPath {
    let p = DashPath()
    p.moveTo(107.68, 208.72)
    p.lineTo(107.68, 179.92)
    p.lineTo(125.6, 194.32)
    p.close()
    return p
}

private func tbBuildNavStrokes_2() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(88.48, 226.32)
    s0.lineTo(88.48, 204.56)
    s0.lineTo(88.83, 201.91)
    s0.lineTo(89.85, 199.44)
    s0.lineTo(91.48, 197.32)
    s0.lineTo(93.6, 195.69)
    s0.lineTo(96.07, 194.67)
    s0.lineTo(98.72, 194.32)
    s0.lineTo(110.24, 194.32)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_3() -> DashPath {
    let p = DashPath()
    p.moveTo(78.24, 176.4)
    p.lineTo(100.98, 177.93)
    p.lineTo(82.14, 198.85)
    p.close()
    return p
}

private func tbBuildNavStrokes_3() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(108.96, 226.32)
    s0.lineTo(108.96, 203.28)
    s0.lineTo(88.48, 185.36)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_4() -> DashPath {
    let p = DashPath()
    p.moveTo(117.86, 198.85)
    p.lineTo(99.02, 177.93)
    p.lineTo(121.76, 176.4)
    p.close()
    return p
}

private func tbBuildNavStrokes_4() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(91.04, 226.32)
    s0.lineTo(91.04, 203.28)
    s0.lineTo(111.52, 185.36)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_5() -> DashPath {
    let p = DashPath()
    p.moveTo(76.96, 221.2)
    p.lineTo(79.67, 198.57)
    p.lineTo(99.59, 218.49)
    p.close()
    return p
}

private func tbBuildNavStrokes_5() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(114.08, 226.32)
    s0.lineTo(114.08, 185.36)
    s0.lineTo(87.84, 210.96)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_6() -> DashPath {
    let p = DashPath()
    p.moveTo(100.41, 218.49)
    p.lineTo(120.33, 198.57)
    p.lineTo(123.04, 221.2)
    p.close()
    return p
}

private func tbBuildNavStrokes_6() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(85.92, 226.32)
    s0.lineTo(85.92, 185.36)
    s0.lineTo(112.16, 210.96)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_7() -> DashPath {
    let p = DashPath()
    p.moveTo(87.2, 226.32)
    p.lineTo(73.44, 209.04)
    p.lineTo(100.96, 209.04)
    p.close()
    return p
}

private func tbBuildNavStrokes_7() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(112.8, 226.32)
    s0.lineTo(112.8, 193.04)
    s0.lineTo(112.36, 189.72)
    s0.lineTo(111.08, 186.64)
    s0.lineTo(109.05, 183.99)
    s0.lineTo(106.4, 181.96)
    s0.lineTo(103.32, 180.68)
    s0.lineTo(100.0, 180.24)
    s0.lineTo(96.68, 180.68)
    s0.lineTo(93.6, 181.96)
    s0.lineTo(90.95, 183.99)
    s0.lineTo(88.92, 186.64)
    s0.lineTo(87.64, 189.72)
    s0.lineTo(87.2, 193.04)
    s0.lineTo(87.2, 210.96)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_8() -> DashPath {
    let p = DashPath()
    p.moveTo(124.32, 177.68)
    p.lineTo(122.05, 197.14)
    p.lineTo(104.86, 179.95)
    p.close()
    return p
}

private func tbBuildNavStrokes_8() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(97.44, 227.6)
    s0.lineTo(97.44, 215.44)
    arr.append(s0)
    let s1 = DashPath()
    s1.moveTo(108.32, 204.56)
    s1.lineTo(107.79, 207.92)
    s1.lineTo(106.24, 210.95)
    s1.lineTo(103.83, 213.36)
    s1.lineTo(100.8, 214.91)
    s1.lineTo(97.44, 215.44)
    s1.lineTo(94.08, 214.91)
    s1.lineTo(91.05, 213.36)
    s1.lineTo(88.64, 210.95)
    s1.lineTo(87.09, 207.92)
    s1.lineTo(86.56, 204.56)
    s1.lineTo(87.09, 201.2)
    s1.lineTo(88.64, 198.17)
    s1.lineTo(91.05, 195.76)
    s1.lineTo(94.08, 194.21)
    s1.lineTo(97.44, 193.68)
    s1.lineTo(100.8, 194.21)
    s1.lineTo(103.83, 195.76)
    s1.lineTo(106.24, 198.17)
    s1.lineTo(107.79, 201.2)
    arr.append(s1)
    let s2 = DashPath()
    s2.moveTo(105.12, 196.88)
    s2.lineTo(115.36, 186.64)
    arr.append(s2)
    return arr
}

private func tbBuildNavFill_9() -> DashPath {
    let p = DashPath()
    p.moveTo(108.0, 202.0)
    p.lineTo(107.39, 205.06)
    p.lineTo(105.66, 207.66)
    p.lineTo(103.06, 209.39)
    p.lineTo(100.0, 210.0)
    p.lineTo(96.94, 209.39)
    p.lineTo(94.34, 207.66)
    p.lineTo(92.61, 205.06)
    p.lineTo(92.0, 202.0)
    p.lineTo(92.61, 198.94)
    p.lineTo(94.34, 196.34)
    p.lineTo(96.94, 194.61)
    p.lineTo(100.0, 194.0)
    p.lineTo(103.06, 194.61)
    p.lineTo(105.66, 196.34)
    p.lineTo(107.39, 198.94)
    p.close()
    return p
}

private func tbBuildNavStrokes_9() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(117.92, 202.0)
    s0.lineTo(117.31, 206.64)
    s0.lineTo(115.52, 210.96)
    s0.lineTo(112.67, 214.67)
    s0.lineTo(108.96, 217.52)
    s0.lineTo(104.64, 219.31)
    s0.lineTo(100.0, 219.92)
    s0.lineTo(95.36, 219.31)
    s0.lineTo(91.04, 217.52)
    s0.lineTo(87.33, 214.67)
    s0.lineTo(84.48, 210.96)
    s0.lineTo(82.69, 206.64)
    s0.lineTo(82.08, 202.0)
    s0.lineTo(82.69, 197.36)
    s0.lineTo(84.48, 193.04)
    s0.lineTo(87.33, 189.33)
    s0.lineTo(91.04, 186.48)
    s0.lineTo(95.36, 184.69)
    s0.lineTo(100.0, 184.08)
    s0.lineTo(104.64, 184.69)
    s0.lineTo(108.96, 186.48)
    s0.lineTo(112.67, 189.33)
    s0.lineTo(115.52, 193.04)
    s0.lineTo(117.31, 197.36)
    arr.append(s0)
    let s1 = DashPath()
    s1.moveTo(100.0, 175.12)
    s1.lineTo(100.0, 182.8)
    arr.append(s1)
    let s2 = DashPath()
    s2.moveTo(100.0, 221.2)
    s2.lineTo(100.0, 228.88)
    arr.append(s2)
    let s3 = DashPath()
    s3.moveTo(73.12, 202.0)
    s3.lineTo(80.8, 202.0)
    arr.append(s3)
    let s4 = DashPath()
    s4.moveTo(119.2, 202.0)
    s4.lineTo(126.88, 202.0)
    arr.append(s4)
    return arr
}

private func tbBuildNavStrokeWidths() -> [[Double]] {
    return [
        [9.6],
        [9.28],
        [9.28],
        [9.28],
        [9.28],
        [8.96],
        [8.96],
        [8.96],
        [7.68, 7.36, 7.68],
        [7.36, 5.76, 5.76, 5.76, 5.76]
    ]
}

// MARK: - Module-Init Static Asset & State Caches

private func tbBuildAssets() -> TbAssets {
    let a = TbAssets()
    a.outerBezel = tbBuildOuterBezel()
    a.innerGlass = tbBuildInnerGlass()
    a.batBars = tbBuildBatBars()
    a.pwrFrame = tbBuildPwrFrame()
    a.pwrBlocks = tbBuildPwrBlocks()
    a.triUp = tbBuildTriUp()
    a.triDown = tbBuildTriDown()
    a.divCenter = tbBuildDivCenter()
    a.divRight = tbBuildDivRight()
    a.staticLabels = tbBuildStaticLabels()
    a.tpmsFLabel = tbBuildTpmsFLabel()
    a.tpmsRLabel = tbBuildTpmsRLabel()
    a.tempCLabel = tbBuildTempCLabel()
    a.gearBoxGhost = tbBuildGearBoxGhost()
    a.gearCutouts = tbBuildAllGearCutouts()

    for s in 0..<7 {
        a.mainUnitSegs.append(tbMainSegPath(s, 0.0, 0.0, 117.0, 208.0))
        a.wideUnitSegs.append(tbWideSegPath(s, 0.0, 0.0, 114.0, 100.0))
    }

    // Speed 2-digit (H=228, flush y=334)
    for d in 0..<2 {
        let dx = 164.5 + toDouble(d) * 156.75
        for s in 0..<7 {
            let seg = tbMainSegPath(s, dx, 106.0, 128.25, 228.0)
            a.speed2Segs.append(seg)
            a.ghostSpeed2Fill.addPath(seg)
        }
    }
    // Speed 3-digit (H=164, flush y=334, for >= 100 km/h)
    for d in 0..<3 {
        let dx = 156.62 + toDouble(d) * 104.25
        for s in 0..<7 {
            let seg = tbMainSegPath(s, dx, 170.0, 92.25, 164.0)
            a.speed3Segs.append(seg)
            a.ghostSpeed3Fill.addPath(seg)
        }
    }

    // Right Wing Row 1: 5-Slot Range (018.6, H=54, y=280..334)
    for d in 0..<5 {
        let dx = 635.06 + toDouble(d) * 39.38
        for s in 0..<7 {
            let seg = tbMainSegPath(s, dx, 280.0, 30.38, 54.0)
            a.rangeSegs.append(seg)
            a.ghostMainFill.addPath(seg)
        }
    }

    // Right Wing Row 2: 5-Slot Time (HH:MM, H=54, y=344..398)
    for d in 0..<5 {
        let dx = 635.06 + toDouble(d) * 39.38
        for s in 0..<7 {
            let seg = tbMainSegPath(s, dx, 344.0, 30.38, 54.0)
            a.timeSegs.append(seg)
            a.ghostMainFill.addPath(seg)
        }
    }

    // 48 Power Bar ghost blocks
    for i in 0..<48 {
        a.ghostMainFill.addPath(a.pwrBlocks[i])
    }

    // 4-Slot Wide Power Readout (H=46, y=390..436)
    for d in 0..<4 {
        let dx = 41.26 + toDouble(d) * 59.94
        for s in 0..<7 {
            let seg = tbWideSegPath(s, dx, 390.0, 52.44, 46.0)
            a.pwrDigitSegs.append(seg)
            a.ghostMainFill.addPath(seg)
        }
    }

    // 3-Slot Wide Voltage Readout (XX.X V, H=46, y=390..436)
    var vxCur = 310.92
    for d in 0..<3 {
        for s in 0..<7 {
            let seg = tbWideSegPath(s, vxCur, 390.0, 52.44, 46.0)
            a.voltDigitSegs.append(seg)
            a.ghostMainFill.addPath(seg)
        }
        vxCur += 52.44 + (d == 1 ? 13.0 : 7.5)
    }
    // Voltage decimal ghost square & charge/discharge triangle ghosts
    a.ghostMainFill.addRect(DashRect(x: 426.5, y: 429.4, width: 6.6, height: 6.6))
    a.ghostMainFill.addPath(a.triUp)
    a.ghostMainFill.addPath(a.triDown)

    // Bottom-Right Optional TPMS (F x.x / R x.x)
    for d in 0..<2 {
        let dx = d == 0 ? 628.0 : 661.22
        for s in 0..<7 {
            let sf = tbWideSegPath(s, dx, 409.0, 26.22, 23.0)
            a.tpmsFSegs.append(sf)
            a.ghostTpmsFill.addPath(sf)
            let sr = tbWideSegPath(s, dx, 442.0, 26.22, 23.0)
            a.tpmsRSegs.append(sr)
            a.ghostTpmsFill.addPath(sr)
        }
    }
    a.ghostTpmsFill.addRect(DashRect(x: 655.72, y: 428.0, width: 4.0, height: 4.0))
    a.ghostTpmsFill.addRect(DashRect(x: 655.72, y: 461.0, width: 4.0, height: 4.0))

    // Bottom-Right Optional Ambient Temp (XX °C)
    for d in 0..<2 {
        let dx = 708.5 + toDouble(d) * 49.46
        for s in 0..<7 {
            let st = tbWideSegPath(s, dx, 417.5, 44.46, 39.0)
            a.tempSegs.append(st)
            a.ghostTempFill.addPath(st)
        }
    }

    // Unit glyphs for nav distance ('M', 'K')
    a.unitGlyphs.append(tbBuildNavUnitGlyph_0())
    a.unitGlyphs.append(tbBuildNavUnitGlyph_1())
    a.unitAdvs.append(122.0)
    a.unitAdvs.append(98.0)

    // Weather icons
    a.wxCloudFgDay = tbBuildWxCloudFgDay()
    a.wxCloudHaloDayClip = tbBuildWxCloudHaloDayClip()
    a.wxCloudFgOvercast = tbBuildWxCloudFgOvercast()
    a.wxCloudHaloOvercastClip = tbBuildWxCloudHaloOvercastClip()
    a.wxCloudBackOvercast = tbBuildWxCloudBackOvercast()
    a.wxCloudRain = tbBuildWxCloudRain()
    a.wxCloudThunder = tbBuildWxCloudThunder()
    a.wxCloudSnow = tbBuildWxCloudSnow()
    a.wxCloudFog = tbBuildWxCloudFog()
    a.wxSunCoreMain = tbBuildWxSunCoreMain()
    a.wxSunCorePeek = tbBuildWxSunCorePeek()
    a.wxCrescentNight = tbBuildWxCrescentNight()
    a.wxCrescentCloudy = tbBuildWxCrescentCloudy()
    a.wxBolt = tbBuildWxBolt()

    // 10 Navigation icons
    a.navFills.append(tbBuildNavFill_0())
    a.navFills.append(tbBuildNavFill_1())
    a.navFills.append(tbBuildNavFill_2())
    a.navFills.append(tbBuildNavFill_3())
    a.navFills.append(tbBuildNavFill_4())
    a.navFills.append(tbBuildNavFill_5())
    a.navFills.append(tbBuildNavFill_6())
    a.navFills.append(tbBuildNavFill_7())
    a.navFills.append(tbBuildNavFill_8())
    a.navFills.append(tbBuildNavFill_9())
    a.navStrokeGroups.append(tbBuildNavStrokes_0())
    a.navStrokeGroups.append(tbBuildNavStrokes_1())
    a.navStrokeGroups.append(tbBuildNavStrokes_2())
    a.navStrokeGroups.append(tbBuildNavStrokes_3())
    a.navStrokeGroups.append(tbBuildNavStrokes_4())
    a.navStrokeGroups.append(tbBuildNavStrokes_5())
    a.navStrokeGroups.append(tbBuildNavStrokes_6())
    a.navStrokeGroups.append(tbBuildNavStrokes_7())
    a.navStrokeGroups.append(tbBuildNavStrokes_8())
    a.navStrokeGroups.append(tbBuildNavStrokes_9())
    a.navStrokeWidths = tbBuildNavStrokeWidths()

    return a
}

private func tbBuildState() -> TbRuntimeState {
    let st = TbRuntimeState()
    for _i in 0..<270 {
        st.ch.append(0.0)
    }
    return st
}

private let gTbAssets = tbBuildAssets()
private let gTbState = tbBuildState()

// MARK: - Segment Codecs & Telemetry Parsers

// Bitmask for 7-segment digits: bit 0=A, 1=B, 2=C, 3=D, 4=E, 5=F, 6=G
private func tbSegMask(_ code: Int) -> Int {
    switch code {
    case 0: return 63   // 0: A B C D E F
    case 1: return 6    // 1: B C
    case 2: return 91   // 2: A B D E G
    case 3: return 79   // 3: A B C D G
    case 4: return 102  // 4: B C F G
    case 5: return 109  // 5: A C D F G
    case 6: return 125  // 6: A C D E F G
    case 7: return 7    // 7: A B C
    case 8: return 127  // 8: A B C D E F G
    case 9: return 111  // 9: A B C D F G
    case 10: return 64  // '-': G
    default: return 0   // blank
    }
}

private func tbDigitVal(_ ch: String) -> Int {
    switch ch {
    case "0": return 0
    case "1": return 1
    case "2": return 2
    case "3": return 3
    case "4": return 4
    case "5": return 5
    case "6": return 6
    case "7": return 7
    case "8": return 8
    case "9": return 9
    default: return -1
    }
}

private func tbParseClockHM(_ clockText: String) -> [Int] {
    var hh = 0
    var mm = 0
    var inMin = false
    var hCnt = 0
    var mCnt = 0
    for rawCh in clockText {
        let ch = "\(rawCh)"
        if ch == ":" {
            inMin = true
            continue
        }
        let d = tbDigitVal(ch)
        if d >= 0 {
            if !inMin {
                if hCnt < 2 {
                    hh = hh * 10 + d
                    hCnt += 1
                }
            } else {
                if mCnt < 2 {
                    mm = mm * 10 + d
                    mCnt += 1
                }
            }
        }
    }
    if hCnt == 0 { hh = 12 }
    return [iClamp(hh, 0, 23), iClamp(mm, 0, 59)]
}

private func tbUpperChar(_ ch: String) -> String {
    switch ch {
    case "a": return "A"
    case "c": return "C"
    case "d": return "D"
    case "e": return "E"
    case "f": return "F"
    case "n": return "N"
    case "p": return "P"
    case "r": return "R"
    case "s": return "S"
    case "x": return "X"
    default: return ch
    }
}

// Gear index into gTbAssets.gearCutouts:
// 0=P, 1=A, 2=1, 3=2, 4=3, 5=4, 6=E, 7=D, 8=S, 9=C, 10=F, 11=N, 12=R, 13=-
private func tbResolveGearIndex(_ raw: String, _ lockedPark: Bool) -> Int {
    if lockedPark { return 0 }
    var clean = ""
    for rawCh in raw {
        let c = tbUpperChar("\(rawCh)")
        if c != " " && c != "\t" {
            clean = clean + c
        }
    }
    if strLen(clean) <= 0 { return 13 }
    if clean == "X1" || clean == "1" { return 2 }
    if clean == "X2" || clean == "2" { return 3 }
    if clean == "X3" || clean == "3" { return 4 }
    if clean == "X4" || clean == "4" { return 5 }
    var first = ""
    for rawCh in clean {
        first = "\(rawCh)"
        break
    }
    switch first {
    case "P": return 0
    case "A": return 1
    case "1": return 2
    case "2": return 3
    case "3": return 4
    case "4": return 5
    case "E": return 6
    case "D": return 7
    case "S": return 8
    case "C": return 9
    case "F": return 10
    case "N": return 11
    case "R": return 12
    default: return 13
    }
}

// Weather variant index:
// -1=none, 0=sunny, 1=clear_night, 2=cloudy_day, 3=cloudy_night,
//  4=overcast, 5=rain, 6=thunder, 7=snow, 8=fog
private func tbResolveWeatherIdx(_ w: WeatherReading, _ isNight: Bool) -> Int {
    let txt = w.conditionText
    if strLen(txt) <= 0 { return -1 }
    if txt.contains("雷") { return 6 }
    if txt.contains("雪") || txt.contains("冰雹") { return 7 }
    if txt.contains("雨") { return 5 }
    if txt.contains("雾") || txt.contains("霾") || txt.contains("沙") || txt.contains("尘") { return 8 }
    if txt.contains("阴") { return 4 }
    if txt.contains("云") { return isNight ? 3 : 2 }
    if txt.contains("晴") { return isNight ? 1 : 0 }
    return isNight ? 1 : 0
}

// Navigation maneuver index (0..9)
private func tbResolveNavIdx(_ nav: NavigationHUDState) -> Int {
    if nav.status == NavigationStatus.arrived { return 9 }
    if nav.status == NavigationStatus.rerouting { return 7 }
    let m = nav.maneuver
    if m == NavigationManeuver.left { return 1 }
    if m == NavigationManeuver.right { return 2 }
    if m == NavigationManeuver.slightLeft { return 3 }
    if m == NavigationManeuver.slightRight { return 4 }
    if m == NavigationManeuver.sharpLeft { return 5 }
    if m == NavigationManeuver.sharpRight { return 6 }
    if m == NavigationManeuver.uTurn { return 7 }
    if m == NavigationManeuver.roundabout { return 8 }
    if m == NavigationManeuver.arrive { return 9 }
    return 0
}

// TN Liquid-Crystal 2% (~26ms decay / ~12ms rise) response step
private func tbStepCh(_ st: TbRuntimeState, _ idx: Int, _ target: Double, _ dt: Double, _ snap: Bool) {
    if snap || dt <= 0.0 || dt > 0.4 {
        st.ch[idx] = target
        return
    }
    let prev = st.ch[idx]
    let tau = target > prev ? 0.012056 : 0.02606
    let alpha = 1.0 - dExp(-dt / tau)
    var next = prev + (target - prev) * alpha
    if dAbs(next - target) < 0.004 {
        next = target
    }
    st.ch[idx] = next
}

private func tbStepFlashCh(_ st: TbRuntimeState, _ idx: Int, _ target: Double, _ dt: Double, _ snap: Bool) {
    if snap || dt <= 0.0 || dt > 0.4 {
        st.ch[idx] = target
        return
    }
    let prev = st.ch[idx]
    let alpha = 1.0 - dExp(-dt / 0.00864)
    var next = prev + (target - prev) * alpha
    if dAbs(next - target) < 0.004 {
        next = target
    }
    st.ch[idx] = next
}

private func tbStepDigit7(_ st: TbRuntimeState, _ baseCh: Int, _ code: Int, _ mul: Double, _ dt: Double, _ snap: Bool) {
    let mask = tbSegMask(code)
    for s in 0..<7 {
        let on = ((mask >> s) & 1) != 0
        let tgt = on ? mul : 0.0
        tbStepCh(st, baseCh + s, tgt, dt, snap)
    }
}

// MARK: - Weather & Simple Navigation Renderers

private func tbDrawWeatherVariant(_ canvas: DashCanvas, _ kind: Int, _ color: DashColor) {
    let a = gTbAssets
    if kind == 0 {
        canvas.fillPath(path: a.wxSunCoreMain, color: color)
        tbDrawWxSunRaysMain(canvas, color)
    } else if kind == 1 {
        canvas.fillPath(path: a.wxCrescentNight, color: color)
    } else if kind == 2 {
        canvas.save()
        canvas.clipPath(path: a.wxCloudHaloDayClip, evenOdd: true)
        canvas.fillPath(path: a.wxSunCorePeek, color: color)
        tbDrawWxSunRaysPeek(canvas, color)
        canvas.restore()
        canvas.fillPath(path: a.wxCloudFgDay, color: color)
    } else if kind == 3 {
        canvas.save()
        canvas.clipPath(path: a.wxCloudHaloDayClip, evenOdd: true)
        canvas.fillPath(path: a.wxCrescentCloudy, color: color)
        canvas.restore()
        canvas.fillPath(path: a.wxCloudFgDay, color: color)
    } else if kind == 4 {
        canvas.save()
        canvas.clipPath(path: a.wxCloudHaloOvercastClip, evenOdd: true)
        canvas.fillPath(path: a.wxCloudBackOvercast, color: color)
        canvas.restore()
        canvas.fillPath(path: a.wxCloudFgOvercast, color: color)
    } else if kind == 5 {
        canvas.fillPath(path: a.wxCloudRain, color: color)
        tbDrawWxRainLines(canvas, color)
    } else if kind == 6 {
        canvas.fillPath(path: a.wxCloudThunder, color: color)
        canvas.fillPath(path: a.wxBolt, color: color)
        tbDrawWxThunderLines(canvas, color)
    } else if kind == 7 {
        canvas.fillPath(path: a.wxCloudSnow, color: color)
        tbDrawWxSnowLines(canvas, color)
    } else if kind == 8 {
        canvas.fillPath(path: a.wxCloudFog, color: color)
        tbDrawWxFogLines(canvas, color)
    }
}

private func tbDrawNavIcon(_ canvas: DashCanvas, _ idx: Int, _ color: DashColor) {
    let a = gTbAssets
    let strokes = a.navStrokeGroups[idx]
    let widths = a.navStrokeWidths[idx]
    for i in 0..<strokes.count {
        canvas.strokePath(
            path: strokes[i],
            color: color,
            lineWidth: widths[i],
            cap: DashLineCap.round,
            join: DashLineJoin.round,
            dash: nil
        )
    }
    canvas.fillPath(path: a.navFills[idx], color: color)
}

// Draws compact LCD turn distance centered at (100.0, 258.0) inside left pocket
private func tbDrawNavDistance(
    _ canvas: DashCanvas,
    _ nav: NavigationHUDState,
    _ color: DashColor
) {
    var codes: [Int] = []
    var decAfter = -1
    var unitKind = 0 // 0=none, 1=M, 2=KM

    if nav.status == NavigationStatus.planning || nav.status == NavigationStatus.rerouting {
        codes = [10, 10, 10]
        unitKind = 0
    } else if nav.status == NavigationStatus.arrived {
        codes = [0]
        unitKind = 1
    } else {
        let m = dClamp(nav.nextTurnDistanceMeters, 0.0, 99999.0)
        if m < 1000.0 {
            let r = m < 10.0 ? iMax(0, roundInt(m)) : iMax(5, roundInt(m / 5.0) * 5)
            if r >= 100 {
                codes = [r / 100, (r / 10) % 10, r % 10]
            } else if r >= 10 {
                codes = [r / 10, r % 10]
            } else {
                codes = [r]
            }
            unitKind = 1
        } else if m < 10000.0 {
            let km10 = iClamp(roundInt(m / 100.0), 10, 99)
            codes = [km10 / 10, km10 % 10]
            decAfter = 0
            unitKind = 2
        } else {
            let km = iClamp(roundInt(m / 1000.0), 10, 99)
            codes = [km / 10, km % 10]
            unitKind = 2
        }
    }

    let dH = 21.0
    let dW = 20.0
    let dGap = 3.5
    let decGap = 7.5
    let dotSz = 3.6
    let uCapH = 14.5
    let uSc = uCapH / 100.0
    let uTrack = 1.2
    let a = gTbAssets

    var digitsW = toDouble(codes.count) * dW
    for i in 0..<codes.count {
        if i + 1 < codes.count {
            digitsW += (i == decAfter) ? decGap : dGap
        }
    }

    var unitW = 0.0
    if unitKind == 1 {
        unitW = a.unitAdvs[0] * uSc
    } else if unitKind == 2 {
        unitW = a.unitAdvs[1] * uSc + uTrack + a.unitAdvs[0] * uSc
    }

    let sepGap = unitKind > 0 ? 4.5 : 0.0
    let totalW = digitsW + sepGap + unitW
    var curX = 100.0 - totalW * 0.5
    let topY = 258.0 - dH * 0.5

    for i in 0..<codes.count {
        let mask = tbSegMask(codes[i])
        canvas.save()
        canvas.translate(dx: curX, dy: topY)
        canvas.scale(sx: dW / 114.0, sy: dH / 100.0)
        for s in 0..<7 {
            if ((mask >> s) & 1) != 0 {
                canvas.fillPath(path: a.wideUnitSegs[s], color: color)
            }
        }
        canvas.restore()

        if i == decAfter {
            canvas.fillRect(
                rect: DashRect(x: curX + dW + (decGap - dotSz) * 0.5, y: topY + dH - dotSz, width: dotSz, height: dotSz),
                color: color
            )
            curX += dW + decGap
        } else {
            curX += dW + (i + 1 < codes.count ? dGap : 0.0)
        }
    }

    if unitKind > 0 {
        let ux0 = curX + sepGap
        let uy = topY + dH - uCapH
        if unitKind == 1 {
            canvas.save()
            canvas.translate(dx: ux0, dy: uy)
            canvas.scale(sx: uSc, sy: uSc)
            canvas.fillPath(path: a.unitGlyphs[0], color: color)
            canvas.restore()
        } else {
            canvas.save()
            canvas.translate(dx: ux0, dy: uy)
            canvas.scale(sx: uSc, sy: uSc)
            canvas.fillPath(path: a.unitGlyphs[1], color: color)
            canvas.restore()
            canvas.save()
            canvas.translate(dx: ux0 + a.unitAdvs[1] * uSc + uTrack, dy: uy)
            canvas.scale(sx: uSc, sy: uSc)
            canvas.fillPath(path: a.unitGlyphs[0], color: color)
            canvas.restore()
        }
    }
}

// MARK: - Unified Active / Shadow Segment Pass Renderer

private func tbRenderActivePass(
    _ canvas: DashCanvas,
    _ baseInk: DashColor,
    _ baseAlpha: Double,
    _ is3DigitSpeed: Bool,
    _ gearIdx: Int,
    _ hasTpms: Bool,
    _ hasTemp: Bool,
    _ navActive: Bool,
    _ nav: NavigationHUDState
) {
    let a = gTbAssets
    let ch = gTbState.ch
    let fullColor = withAlpha(baseInk, baseAlpha)

    // 1. Batched single DashPath for all full-brightness (>= 0.995) filled segments & static labels!
    let batch = DashPath()
    batch.addPath(a.staticLabels)
    batch.addPath(a.divCenter)
    batch.addPath(a.gearCutouts[gearIdx])
    if hasTpms {
        batch.addPath(a.tpmsFLabel)
        batch.addPath(a.tpmsRLabel)
    }
    if hasTemp {
        batch.addPath(a.tempCLabel)
    }
    if hasTpms && hasTemp {
        batch.addPath(a.divRight)
    }

    // Helper inline pattern: add to batch if full, else fill individually with faded alpha
    // Speed segments (ch 10..30)
    let spCount = is3DigitSpeed ? 21 : 14
    for i in 0..<spCount {
        let lvl = ch[10 + i]
        if lvl >= 0.995 {
            batch.addPath(is3DigitSpeed ? a.speed3Segs[i] : a.speed2Segs[i])
        } else if lvl > 0.005 {
            canvas.fillPath(path: is3DigitSpeed ? a.speed3Segs[i] : a.speed2Segs[i], color: withAlpha(baseInk, baseAlpha * lvl))
        }
    }

    // Range 5-slot (ch 31..65) + decimal dot (ch 66)
    for i in 0..<35 {
        let lvl = ch[31 + i]
        if lvl >= 0.995 {
            batch.addPath(a.rangeSegs[i])
        } else if lvl > 0.005 {
            canvas.fillPath(path: a.rangeSegs[i], color: withAlpha(baseInk, baseAlpha * lvl))
        }
    }

    // Time 5-slot (ch 67..101)
    for i in 0..<35 {
        let lvl = ch[67 + i]
        if lvl >= 0.995 {
            batch.addPath(a.timeSegs[i])
        } else if lvl > 0.005 {
            canvas.fillPath(path: a.timeSegs[i], color: withAlpha(baseInk, baseAlpha * lvl))
        }
    }

    // 48-Slice Vertical Power Bar (ch 103..150)
    for i in 0..<48 {
        let lvl = ch[103 + i]
        if lvl >= 0.995 {
            batch.addPath(a.pwrBlocks[i])
        } else if lvl > 0.005 {
            canvas.fillPath(path: a.pwrBlocks[i], color: withAlpha(baseInk, baseAlpha * lvl))
        }
    }

    // Charge ▲ (151) & Discharge ▼ (152) triangles
    let chgLvl = ch[151]
    if chgLvl >= 0.995 {
        batch.addPath(a.triUp)
    } else if chgLvl > 0.005 {
        canvas.fillPath(path: a.triUp, color: withAlpha(baseInk, baseAlpha * chgLvl))
    }
    let disLvl = ch[152]
    if disLvl >= 0.995 {
        batch.addPath(a.triDown)
    } else if disLvl > 0.005 {
        canvas.fillPath(path: a.triDown, color: withAlpha(baseInk, baseAlpha * disLvl))
    }

    // Power 4-slot digits (ch 153..180)
    for i in 0..<28 {
        let lvl = ch[153 + i]
        if lvl >= 0.995 {
            batch.addPath(a.pwrDigitSegs[i])
        } else if lvl > 0.005 {
            canvas.fillPath(path: a.pwrDigitSegs[i], color: withAlpha(baseInk, baseAlpha * lvl))
        }
    }

    // Voltage 3-slot digits (ch 181..201) + decimal dot (202)
    for i in 0..<21 {
        let lvl = ch[181 + i]
        if lvl >= 0.995 {
            batch.addPath(a.voltDigitSegs[i])
        } else if lvl > 0.005 {
            canvas.fillPath(path: a.voltDigitSegs[i], color: withAlpha(baseInk, baseAlpha * lvl))
        }
    }
    let vDecLvl = ch[202]
    let vDecRect = DashRect(x: 426.5, y: 429.4, width: 6.6, height: 6.6)
    if vDecLvl >= 0.995 {
        batch.addRect(vDecRect)
    } else if vDecLvl > 0.005 {
        canvas.fillRect(rect: vDecRect, color: withAlpha(baseInk, baseAlpha * vDecLvl))
    }

    // Optional TPMS Front & Rear (ch 203..232)
    if hasTpms {
        for i in 0..<14 {
            let lf = ch[203 + i]
            if lf >= 0.995 {
                batch.addPath(a.tpmsFSegs[i])
            } else if lf > 0.005 {
                canvas.fillPath(path: a.tpmsFSegs[i], color: withAlpha(baseInk, baseAlpha * lf))
            }
            let lr = ch[218 + i]
            if lr >= 0.995 {
                batch.addPath(a.tpmsRSegs[i])
            } else if lr > 0.005 {
                canvas.fillPath(path: a.tpmsRSegs[i], color: withAlpha(baseInk, baseAlpha * lr))
            }
        }
        let fDotR = DashRect(x: 655.72, y: 428.0, width: 4.0, height: 4.0)
        let fDotLvl = ch[217]
        if fDotLvl >= 0.995 {
            batch.addRect(fDotR)
        } else if fDotLvl > 0.005 {
            canvas.fillRect(rect: fDotR, color: withAlpha(baseInk, baseAlpha * fDotLvl))
        }
        let rDotR = DashRect(x: 655.72, y: 461.0, width: 4.0, height: 4.0)
        let rDotLvl = ch[232]
        if rDotLvl >= 0.995 {
            batch.addRect(rDotR)
        } else if rDotLvl > 0.005 {
            canvas.fillRect(rect: rDotR, color: withAlpha(baseInk, baseAlpha * rDotLvl))
        }
    }

    // Optional Ambient Temp (ch 233..246)
    if hasTemp {
        for i in 0..<14 {
            let lt = ch[233 + i]
            if lt >= 0.995 {
                batch.addPath(a.tempSegs[i])
            } else if lt > 0.005 {
                canvas.fillPath(path: a.tempSegs[i], color: withAlpha(baseInk, baseAlpha * lt))
            }
        }
    }

    // Flush ALL full-on segments in ONE single draw call!
    canvas.fillPath(path: batch, color: fullColor)

    // 2. Range decimal dot (between slot 3 & 4) & Blinking Time Colon (3rd slot center)
    let rDecLvl = ch[66]
    if rDecLvl > 0.005 {
        canvas.fillCircle(
            cx: 788.06,
            cy: 330.33,
            radius: 3.46,
            color: withAlpha(baseInk, baseAlpha * rDecLvl)
        )
    }
    let colLvl = ch[102]
    if colLvl > 0.005 {
        let colCol = withAlpha(baseInk, baseAlpha * colLvl)
        let cx3 = 729.0
        let rDot = 3.67
        canvas.fillCircle(cx: cx3, cy: 359.93, radius: rDot, color: colCol)
        canvas.fillCircle(cx: cx3, cy: 382.88, radius: rDot, color: colCol)
    }

    // 3. Arched Power Bar outer frame
    canvas.strokePath(
        path: a.pwrFrame,
        color: withAlpha(baseInk, baseAlpha * 0.72),
        lineWidth: 1.8,
        cap: DashLineCap.round,
        join: DashLineJoin.round,
        dash: nil
    )

    // 4. 10 Curved Battery Bars (ch 0..9)
    for i in 0..<10 {
        let lvl = ch[i]
        if lvl > 0.005 {
            canvas.strokePath(
                path: a.batBars[i],
                color: withAlpha(baseInk, baseAlpha * lvl),
                lineWidth: 18.0,
                cap: DashLineCap.round,
                join: DashLineJoin.round,
                dash: nil
            )
        }
    }

    // 5. Right Pocket Monochrome LCD Weather Icon (ch 247..255)
    for v in 0..<9 {
        let lvl = ch[247 + v]
        if lvl > 0.005 {
            tbDrawWeatherVariant(canvas, v, withAlpha(baseInk, baseAlpha * lvl))
        }
    }

    // 6. Left Pocket Simple Monochrome LCD Navigation (ch 256..266)
    for m in 0..<10 {
        let lvl = ch[256 + m]
        if lvl > 0.005 {
            tbDrawNavIcon(canvas, m, withAlpha(baseInk, baseAlpha * lvl))
        }
    }
    let navDistLvl = ch[266]
    if navDistLvl > 0.005 && navActive {
        tbDrawNavDistance(canvas, nav, withAlpha(baseInk, baseAlpha * navDistLvl))
    }
}

// MARK: - Main Theme Entry Point

public func drawThrowbackLcdTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "throwback_lcd",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let sp = ctx.screen
    let a = gTbAssets
    let st = gTbState

    // 0. Pure black base (keeps native top status bar & upper-right overlay 100% pure black)
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height), color: rgba(0.0, 0.0, 0.0))

    canvas.save()
    canvas.clipOutKeepouts()

    // Uniform scale guard for non-848x480 screens
    let uScale = dMin(sp.width / 848.0, sp.height / 480.0)
    let offX = (sp.width - 848.0 * uScale) * 0.5
    let offY = (sp.height - 480.0 * uScale) * 0.5
    let needsScale = dAbs(uScale - 1.0) > 0.002 || dAbs(offX) > 0.5 || dAbs(offY) > 0.5
    if needsScale {
        canvas.save()
        canvas.translate(dx: offX, dy: offY)
        canvas.scale(sx: uScale, sy: uScale)
    }

    // 1. Resolve Clock, Time-of-Day Optical Mode & Telemetry Channels
    let clockStr = snapshotClockText(s)
    let hm = tbParseClockHM(clockStr)
    let hour = hm[0]
    let minute = hm[1]

    // Schedule: 08:00-16:59 Day | 07:00-07:59 & 17:00-17:59 Dusk | 18:00-06:59 Night
    let isDay = hour >= 8 && hour < 17
    let isDusk = hour == 7 || hour == 17
    let isNight = !isDay && !isDusk
    let opt = isDay ? gTbOptDay : (isDusk ? gTbOptDusk : gTbOptNight)

    let nowSec = ctx.now
    let dt = ctx.fx.dt
    let snap = !st.initialized || ctx.fx.didSnap
    st.initialized = true

    // 1A. Battery 10-segment arch (strictly vehicle battery only; never leaks phone battery)
    let bat = ctx.battery
    var litBars = 0
    var lowBat = false
    if let pct = bat.percent {
        let clampedPct = iClamp(pct, 0, 100)
        litBars = clampedPct <= 0 ? 0 : iMin(10, ceilInt(toDouble(clampedPct) / 10.0))
        lowBat = clampedPct > 0 && clampedPct <= 10
    }
    let lowBatBlink = lowBat ? (dSin(nowSec * DASH_PI * 3.2) > -0.15 ? 1.0 : 0.0) : 1.0
    for i in 0..<10 {
        var tgt = i < litBars ? 1.0 : 0.0
        if i == 0 && lowBat { tgt = lowBatBlink }
        tbStepCh(st, i, tgt, dt, snap)
    }

    // 1B. Giant Speed (00..99 at 228px, auto-fits 3 digits >= 100 at 148px)
    let spdInt = iClamp(roundInt(dMax(0.0, s.speedKmh)), 0, 199)
    let is3DigitSpeed = spdInt >= 100
    if is3DigitSpeed {
        tbStepDigit7(st, 10, spdInt / 100, 1.0, dt, snap)
        tbStepDigit7(st, 17, (spdInt / 10) % 10, 1.0, dt, snap)
        tbStepDigit7(st, 24, spdInt % 10, 1.0, dt, snap)
    } else {
        tbStepDigit7(st, 10, spdInt / 10, 1.0, dt, snap)
        tbStepDigit7(st, 17, spdInt % 10, 1.0, dt, snap)
        tbStepDigit7(st, 24, -1, 1.0, dt, snap)
    }

    // 1C. Right Wing Row 1: Remaining Range in 018.6 format (5-slot right-aligned)
    if let rng = s.vehicleRangeKm {
        let r10 = iClamp(roundInt(dMax(0.0, rng) * 10.0), 0, 99999)
        let d0 = r10 >= 10000 ? (r10 / 10000) % 10 : -1
        let d1 = (r10 / 1000) % 10
        let d2 = (r10 / 100) % 10
        let d3 = (r10 / 10) % 10
        let d4 = r10 % 10
        tbStepDigit7(st, 31, d0, 1.0, dt, snap)
        tbStepDigit7(st, 38, d1, 1.0, dt, snap)
        tbStepDigit7(st, 45, d2, 1.0, dt, snap)
        tbStepDigit7(st, 52, d3, 1.0, dt, snap)
        tbStepDigit7(st, 59, d4, 1.0, dt, snap)
        tbStepCh(st, 66, 1.0, dt, snap)
    } else {
        tbStepDigit7(st, 31, -1, 1.0, dt, snap)
        tbStepDigit7(st, 38, 10, 1.0, dt, snap)
        tbStepDigit7(st, 45, 10, 1.0, dt, snap)
        tbStepDigit7(st, 52, 10, 1.0, dt, snap)
        tbStepDigit7(st, 59, 10, 1.0, dt, snap)
        tbStepCh(st, 66, 0.0, dt, snap)
    }

    // 1D. Right Wing Row 2: 5-Slot Time HH:MM with 1 Hz blinking colon
    tbStepDigit7(st, 67, hour / 10, 1.0, dt, snap)
    tbStepDigit7(st, 74, hour % 10, 1.0, dt, snap)
    tbStepDigit7(st, 81, -1, 1.0, dt, snap)
    tbStepDigit7(st, 88, minute / 10, 1.0, dt, snap)
    tbStepDigit7(st, 95, minute % 10, 1.0, dt, snap)
    let halfSecIdx = floorInt(dAbs(nowSec) * 2.0)
    let colonOn = (halfSecIdx % 2) == 0
    tbStepCh(st, 102, colonOn ? 1.0 : 0.0, dt, snap)

    // 1E. 48-Slice Vertical Arched Power Bar (0..1500 W unidirectional; >=1500 W 6Hz whole-bar flash)
    var hasPower = false
    var pwrW = 0.0
    if let vw = s.vehiclePowerWatts {
        hasPower = true
        pwrW = dClamp(vw, -999.0, 9999.0)
    } else if let pw = ctx.power.watts {
        hasPower = true
        pwrW = dClamp(pw, -999.0, 9999.0)
    }
    let isRedline = hasPower && pwrW >= 1500.0
    let redlineOn = (floorInt(dAbs(nowSec) * 6.0) % 2) == 0
    let litTicks = (!hasPower || pwrW <= 15.0)
        ? 0
        : (isRedline ? 48 : iMin(48, ceilInt((pwrW / 1500.0) * 48.0)))
    for i in 0..<48 {
        if isRedline {
            tbStepFlashCh(st, 103 + i, redlineOn ? 1.0 : 0.0, dt, snap)
        } else {
            tbStepCh(st, 103 + i, i < litTicks ? 1.0 : 0.0, dt, snap)
        }
    }
    // Horizontal charge ▲ / discharge ▼ triangles
    tbStepCh(st, 151, (hasPower && pwrW < -15.0) ? 1.0 : 0.0, dt, snap)
    tbStepCh(st, 152, (hasPower && pwrW > 15.0) ? 1.0 : 0.0, dt, snap)

    // 4-Slot Wide Integer Watts Readout
    if hasPower {
        let wInt = roundInt(dClamp(pwrW, -999.0, 9999.0))
        let neg = wInt < 0
        let aw = neg ? -wInt : wInt
        var p0 = -1
        var p1 = -1
        var p2 = -1
        let p3 = aw % 10
        if aw >= 1000 {
            p0 = (aw / 1000) % 10
            p1 = (aw / 100) % 10
            p2 = (aw / 10) % 10
        } else if aw >= 100 {
            p0 = neg ? 10 : -1
            p1 = (aw / 100) % 10
            p2 = (aw / 10) % 10
        } else if aw >= 10 {
            p1 = neg ? 10 : -1
            p2 = (aw / 10) % 10
        } else {
            p2 = neg ? 10 : -1
        }
        tbStepDigit7(st, 153, p0, 1.0, dt, snap)
        tbStepDigit7(st, 160, p1, 1.0, dt, snap)
        tbStepDigit7(st, 167, p2, 1.0, dt, snap)
        tbStepDigit7(st, 174, p3, 1.0, dt, snap)
    } else {
        tbStepDigit7(st, 153, 10, 1.0, dt, snap)
        tbStepDigit7(st, 160, 10, 1.0, dt, snap)
        tbStepDigit7(st, 167, 10, 1.0, dt, snap)
        tbStepDigit7(st, 174, 10, 1.0, dt, snap)
    }

    // 1F. 3-Slot Wide Voltage Readout (XX.X V)
    if let volt = bat.voltageVolts {
        let v10 = iClamp(roundInt(dClamp(volt, 0.0, 99.9) * 10.0), 0, 999)
        let v0 = v10 >= 100 ? (v10 / 100) % 10 : -1
        let v1 = (v10 / 10) % 10
        let v2 = v10 % 10
        tbStepDigit7(st, 181, v0, 1.0, dt, snap)
        tbStepDigit7(st, 188, v1, 1.0, dt, snap)
        tbStepDigit7(st, 195, v2, 1.0, dt, snap)
        tbStepCh(st, 202, 1.0, dt, snap)
    } else {
        tbStepDigit7(st, 181, 10, 1.0, dt, snap)
        tbStepDigit7(st, 188, 10, 1.0, dt, snap)
        tbStepDigit7(st, 195, 10, 1.0, dt, snap)
        tbStepCh(st, 202, 0.0, dt, snap)
    }

    // 1G. Inverted Gear Box
    let isLockedPark = s.vehicleMainPowerOn == false && s.speedKmh < 0.5
    let rawGear = strLen(ctx.fx.activeGearLabel) > 0
        ? ctx.fx.activeGearLabel
        : (ctx.effectiveGear.hasData ? ctx.effectiveGear.label : "")
    let gearIdx = tbResolveGearIndex(rawGear, isLockedPark)

    // 1H. Bottom-Right TPMS & Ambient Temp
    let tp = ctx.effectiveTires
    let hasTpms = tp.hasSamples
    let tpBlink = dSin(nowSec * DASH_PI * 3.0) > -0.2 ? 1.0 : 0.0
    if hasTpms {
        if let fp = tp.frontPressureBar {
            let b10 = iClamp(roundInt(dClamp(fp, 0.0, 9.9) * 10.0), 0, 99)
            let mul = ((fp > 0.05 && fp < 1.8) || fp > 3.2) ? tpBlink : 1.0
            tbStepDigit7(st, 203, b10 / 10, mul, dt, snap)
            tbStepDigit7(st, 210, b10 % 10, mul, dt, snap)
            tbStepCh(st, 217, mul, dt, snap)
        } else {
            tbStepDigit7(st, 203, 10, 1.0, dt, snap)
            tbStepDigit7(st, 210, 10, 1.0, dt, snap)
            tbStepCh(st, 217, 0.0, dt, snap)
        }
        if let rp = tp.rearPressureBar {
            let b10 = iClamp(roundInt(dClamp(rp, 0.0, 9.9) * 10.0), 0, 99)
            let mul = ((rp > 0.05 && rp < 1.8) || rp > 3.2) ? tpBlink : 1.0
            tbStepDigit7(st, 218, b10 / 10, mul, dt, snap)
            tbStepDigit7(st, 225, b10 % 10, mul, dt, snap)
            tbStepCh(st, 232, mul, dt, snap)
        } else {
            tbStepDigit7(st, 218, 10, 1.0, dt, snap)
            tbStepDigit7(st, 225, 10, 1.0, dt, snap)
            tbStepCh(st, 232, 0.0, dt, snap)
        }
    }

    var hasTemp = false
    if let tc = s.weather.temperatureC {
        hasTemp = true
        let tInt = iClamp(roundInt(tc), -9, 99)
        if tInt < 0 {
            tbStepDigit7(st, 233, 10, 1.0, dt, snap)
            tbStepDigit7(st, 240, -tInt, 1.0, dt, snap)
        } else if tInt < 10 {
            tbStepDigit7(st, 233, -1, 1.0, dt, snap)
            tbStepDigit7(st, 240, tInt, 1.0, dt, snap)
        } else {
            tbStepDigit7(st, 233, (tInt / 10) % 10, 1.0, dt, snap)
            tbStepDigit7(st, 240, tInt % 10, 1.0, dt, snap)
        }
    }

    // 1I. Monochrome Weather Icon (automatic night crescent moon 18:00..06:59, zero rain flicker)
    let wxIdx = tbResolveWeatherIdx(s.weather, isNight)
    for v in 0..<9 {
        tbStepCh(st, 247 + v, wxIdx == v ? 1.0 : 0.0, dt, snap)
    }

    // 1J. Simple Monochrome Navigation (left pocket beside Speed)
    let navActive = ctx.signals.isNavActive
    let nav = ctx.effectiveNav
    let navIdx = navActive ? tbResolveNavIdx(nav) : -1
    for m in 0..<10 {
        tbStepCh(st, 256 + m, navIdx == m ? 1.0 : 0.0, dt, snap)
    }
    tbStepCh(st, 266, navActive ? 1.0 : 0.0, dt, snap)

    // =========================================================================
    // 2. 8-LAYER PHYSICAL MONOCHROME BACKLIT LCD RENDERING PIPELINE
    // =========================================================================

    // Outer Slim 4px Concentric Bezel (2..846 x 50..478)
    canvas.save()
    canvas.clipPath(path: a.outerBezel, evenOdd: false)
    canvas.fillLinearGradient(
        rect: DashRect(x: 2.0, y: 50.0, width: 844.0, height: 428.0),
        x1: 2.0, y1: 50.0, x2: 2.0, y2: 478.0,
        colors: [rgba(40.0, 45.0, 52.0), rgba(21.0, 24.0, 29.0), rgba(13.0, 15.0, 19.0)],
        locations: [0.0, 0.48, 1.0]
    )
    canvas.restore()
    canvas.strokePath(
        path: a.outerBezel,
        color: rgba(255.0, 255.0, 255.0, 0.10),
        lineWidth: 1.5,
        cap: DashLineCap.round,
        join: DashLineJoin.round,
        dash: nil
    )

    // Layer 8A: Night/Dusk LED Backlight Rim Spill onto Outer Bezel
    if opt.spillStrength > 0.03 {
        canvas.setShadow(
            blur: 16.2 * (0.6 + 0.5 * opt.spillStrength),
            color: withAlpha(opt.spillColor, 0.42 * opt.spillStrength)
        )
        canvas.strokePath(
            path: a.innerGlass,
            color: withAlpha(opt.spillColor, 0.32 * opt.spillStrength),
            lineWidth: 2.88,
            cap: DashLineCap.round,
            join: DashLineJoin.round,
            dash: nil
        )
        canvas.setShadow(blur: 5.4, color: withAlpha(opt.spillColor, 0.36 * opt.spillStrength))
        canvas.strokePath(
            path: a.innerGlass,
            color: withAlpha(opt.spillColor, 0.28 * opt.spillStrength),
            lineWidth: 1.4,
            cap: DashLineCap.round,
            join: DashLineJoin.round,
            dash: nil
        )
        canvas.clearShadow()
    }

    // Clip to Inner Full-Height L-Shaped LCD Glass Aperture (6..842 x 54..474)
    canvas.save()
    canvas.clipPath(path: a.innerGlass, evenOdd: false)

    // Layer 1: Side/Bottom-Lit LGP Diffuser Substrate
    let panelRect = DashRect(x: 2.0, y: 50.0, width: 844.0, height: 428.0)
    canvas.fillLinearGradient(
        rect: panelRect,
        x1: 6.0, y1: 54.0, x2: 6.0, y2: 474.0,
        colors: [opt.bgEdge, opt.bgMid, opt.bgCenter, opt.bgMid, opt.bgEdge],
        locations: [0.0, 0.18, 0.55, 0.88, 1.0]
    )

    let hotspotBoost = 0.24 * opt.bl + 0.10 * opt.amb
    canvas.drawRadialGradient(
        cx: 424.0 - 836.0 * 0.04,
        cy: 264.0 + 420.0 * 0.06,
        radius: 836.0 * 0.66,
        colors: [
            rgba(255.0, 255.0, 255.0, hotspotBoost),
            rgba(245.0, 250.0, 255.0, hotspotBoost * 0.32),
            rgba(20.0, 35.0, 52.0, 0.12 + 0.08 * (1.0 - opt.bl))
        ],
        locations: [0.0, 0.55, 1.0]
    )

    if opt.bl > 0.2 {
        canvas.fillLinearGradient(
            rect: DashRect(x: 6.0, y: 373.0, width: 836.0, height: 101.0),
            x1: 6.0, y1: 474.0, x2: 6.0, y2: 373.0,
            colors: [withAlpha(opt.spillColor, 0.22 * opt.bl), withAlpha(opt.spillColor, 0.0)],
            locations: [0.0, 1.0]
        )
    }

    // Matte LGP Diffuser Micro-Grain Texture (bundled PNG asset)
    canvas.drawImage(
        name: "lgp_grain",
        cx: 424.0,
        cy: 264.0,
        width: 840.0,
        height: 424.0,
        anchorX: 0.5,
        anchorY: 0.5,
        rotationDeg: 0.0,
        scaleX: 1.0,
        scaleY: 1.0,
        alpha: dLerp(0.055, 0.078, opt.amb),
        additive: false
    )

    // Layer 2: Recessed Faceplate Mask Inner Shadow
    canvas.save()
    canvas.translate(dx: 0.9, dy: 1.8)
    canvas.setShadow(blur: 6.75, color: rgba(12.0, 18.0, 26.0, 0.38 + 0.22 * opt.amb))
    canvas.strokePath(
        path: a.innerGlass,
        color: rgba(12.0, 18.0, 26.0, 0.30 + 0.16 * opt.amb),
        lineWidth: 3.4,
        cap: DashLineCap.round,
        join: DashLineJoin.round,
        dash: nil
    )
    canvas.clearShadow()
    canvas.restore()

    canvas.save()
    canvas.translate(dx: 0.0, dy: 0.8)
    canvas.setShadow(blur: 2.35, color: rgba(10.0, 15.0, 22.0, 0.28 + 0.14 * opt.amb))
    canvas.strokePath(
        path: a.innerGlass,
        color: rgba(10.0, 15.0, 22.0, 0.24 + 0.12 * opt.amb),
        lineWidth: 1.6,
        cap: DashLineCap.round,
        join: DashLineJoin.round,
        dash: nil
    )
    canvas.clearShadow()
    canvas.restore()

    // Layer 3: Unlit Ghost ITO Electrodes (Single batched fill + 10 bat bars + gear box outline)
    let ghostCol = withAlpha(opt.ghostInk, opt.ghostAlpha)
    canvas.fillPath(path: a.ghostMainFill, color: ghostCol)
    canvas.fillPath(path: is3DigitSpeed ? a.ghostSpeed3Fill : a.ghostSpeed2Fill, color: ghostCol)
    if hasTpms {
        canvas.fillPath(path: a.ghostTpmsFill, color: ghostCol)
    }
    if hasTemp {
        canvas.fillPath(path: a.ghostTempFill, color: ghostCol)
    }
    let ghostDotCol = withAlpha(opt.ghostInk, opt.ghostAlpha * 0.65)
    let ghostCx3 = 729.0
    let ghostRDot = 3.67
    canvas.fillCircle(cx: ghostCx3, cy: 295.93, radius: ghostRDot, color: ghostDotCol)
    canvas.fillCircle(cx: ghostCx3, cy: 318.88, radius: ghostRDot, color: ghostDotCol)
    canvas.fillCircle(cx: ghostCx3, cy: 359.93, radius: ghostRDot, color: ghostDotCol)
    canvas.fillCircle(cx: ghostCx3, cy: 382.88, radius: ghostRDot, color: ghostDotCol)
    for i in 0..<10 {
        canvas.strokePath(
            path: a.batBars[i],
            color: ghostCol,
            lineWidth: 18.0,
            cap: DashLineCap.round,
            join: DashLineJoin.round,
            dash: nil
        )
    }
    canvas.strokePath(
        path: a.gearBoxGhost,
        color: withAlpha(opt.ghostInk, opt.ghostAlpha * 0.75),
        lineWidth: 1.6,
        cap: DashLineCap.round,
        join: DashLineJoin.round,
        dash: nil
    )

    // Layer 4: Physical Glass-Thickness Parallax Drop Shadow (~0.7mm Rear Glass)
    if opt.shadowAlpha > 0.01 {
        let dx = 1.75 * 0.90 * (0.65 + 0.55 * opt.parallax)
        let dy = 2.55 * 0.90 * (0.65 + 0.55 * opt.parallax)
        canvas.save()
        canvas.translate(dx: dx, dy: dy)
        canvas.setShadow(blur: 2.16, color: withAlpha(opt.shadowInk, opt.shadowAlpha * 0.85))
        tbRenderActivePass(canvas, opt.shadowInk, opt.shadowAlpha, is3DigitSpeed, gearIdx, hasTpms, hasTemp, navActive, nav)
        canvas.clearShadow()
        canvas.restore()
    }

    // Layer 5: Active Twisted-Nematic Liquid Crystal Segments
    canvas.setShadow(blur: 0.68, color: withAlpha(opt.activeInk, 0.22))
    tbRenderActivePass(canvas, opt.activeInk, opt.activeAlpha, is3DigitSpeed, gearIdx, hasTpms, hasTemp, navActive, nav)
    canvas.clearShadow()

    // Layer 6: Polarizer Viewing-Angle Tonal Sheen
    canvas.fillLinearGradient(
        rect: DashRect(x: 6.0, y: 54.0, width: 836.0, height: 420.0),
        x1: 6.0, y1: 54.0, x2: 716.6, y2: 474.0,
        colors: [
            rgba(255.0, 255.0, 255.0, 0.04 + 0.05 * opt.amb),
            rgba(255.0, 255.0, 255.0, 0.0),
            rgba(18.0, 36.0, 56.0, 0.05 + 0.04 * opt.tint)
        ],
        locations: [0.0, 0.45, 1.0]
    )

    // Layer 7: Outer Acrylic Cover Glass Specular Reflection
    let glareA = dLerp(0.075, 0.165, opt.amb)
    canvas.fillLinearGradient(
        rect: DashRect(x: 6.0, y: 54.0, width: 836.0, height: 420.0),
        x1: 47.8, y1: -9.0, x2: 465.8, y2: 453.0,
        colors: [
            rgba(255.0, 255.0, 255.0, glareA * 1.15),
            rgba(255.0, 255.0, 255.0, glareA * 0.35),
            rgba(255.0, 255.0, 255.0, 0.0),
            rgba(255.0, 255.0, 255.0, 0.0),
            rgba(230.0, 244.0, 255.0, glareA * 0.28)
        ],
        locations: [0.0, 0.32, 0.37, 0.75, 1.0]
    )

    canvas.restore()

    // Subtle Crisp Silkscreen Inner Glass Bevel
    let edgeCol = opt.spillStrength > 0.1
        ? withAlpha(opt.spillColor, 0.22 * opt.spillStrength)
        : rgba(15.0, 18.0, 24.0, 0.65)
    canvas.strokePath(
        path: a.innerGlass,
        color: edgeCol,
        lineWidth: 1.3,
        cap: DashLineCap.round,
        join: DashLineJoin.round,
        dash: nil
    )

    if needsScale {
        canvas.restore()
    }
    canvas.restore()
}
