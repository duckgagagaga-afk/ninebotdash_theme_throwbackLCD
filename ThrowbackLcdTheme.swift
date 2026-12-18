// Copyright (c) 2026 @duckgagagaga-afk
// SPDX-License-Identifier: GPL-3.0-only
// Self-contained monochrome backlit segment-LCD theme for NinebotDash v1.7+

import Foundation

// @ninebot-theme
// id: throwback_lcd
// version: 1.0.1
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
    p.lineTo(2.0, 170.69)
    p.lineTo(2.32, 162.51)
    p.lineTo(3.29, 154.39)
    p.lineTo(4.88, 146.36)
    p.lineTo(7.11, 138.49)
    p.lineTo(9.94, 130.82)
    p.lineTo(13.38, 123.39)
    p.lineTo(17.38, 116.26)
    p.lineTo(21.93, 109.46)
    p.lineTo(27.0, 103.04)
    p.lineTo(32.56, 97.04)
    p.lineTo(38.58, 91.5)
    p.lineTo(45.01, 86.44)
    p.lineTo(51.82, 81.91)
    p.lineTo(58.97, 77.93)
    p.lineTo(66.4, 74.52)
    p.lineTo(74.09, 71.7)
    p.lineTo(81.96, 69.5)
    p.lineTo(89.99, 67.92)
    p.lineTo(106.41, 65.46)
    p.lineTo(122.85, 63.18)
    p.lineTo(139.32, 61.07)
    p.lineTo(155.81, 59.15)
    p.lineTo(172.32, 57.42)
    p.lineTo(188.85, 55.86)
    p.lineTo(205.4, 54.49)
    p.lineTo(221.96, 53.3)
    p.lineTo(238.53, 52.29)
    p.lineTo(255.11, 51.47)
    p.lineTo(271.7, 50.82)
    p.lineTo(288.3, 50.37)
    p.lineTo(304.9, 50.09)
    p.lineTo(321.5, 50.0)
    p.lineTo(338.1, 50.09)
    p.lineTo(354.7, 50.37)
    p.lineTo(371.3, 50.82)
    p.lineTo(387.89, 51.47)
    p.lineTo(404.47, 52.29)
    p.lineTo(421.04, 53.3)
    p.lineTo(437.6, 54.49)
    p.lineTo(454.15, 55.86)
    p.lineTo(470.68, 57.42)
    p.lineTo(487.19, 59.15)
    p.lineTo(503.68, 61.07)
    p.lineTo(520.15, 63.18)
    p.lineTo(536.59, 65.46)
    p.lineTo(553.01, 67.92)
    p.lineTo(561.04, 69.5)
    p.lineTo(568.91, 71.7)
    p.lineTo(576.6, 74.52)
    p.lineTo(584.03, 77.93)
    p.lineTo(591.18, 81.91)
    p.lineTo(597.99, 86.44)
    p.lineTo(604.42, 91.5)
    p.lineTo(610.44, 97.04)
    p.lineTo(616.0, 103.04)
    p.lineTo(621.07, 109.46)
    p.lineTo(625.62, 116.26)
    p.lineTo(629.62, 123.39)
    p.lineTo(633.06, 130.82)
    p.lineTo(635.89, 138.49)
    p.lineTo(638.12, 146.36)
    p.lineTo(639.71, 154.39)
    p.lineTo(640.68, 162.51)
    p.lineTo(641.0, 170.69)
    p.lineTo(641.0, 260.0)
    p.lineTo(641.12, 261.56)
    p.lineTo(641.49, 263.09)
    p.lineTo(642.09, 264.54)
    p.lineTo(642.91, 265.88)
    p.lineTo(643.93, 267.07)
    p.lineTo(645.12, 268.09)
    p.lineTo(646.46, 268.91)
    p.lineTo(647.91, 269.51)
    p.lineTo(649.44, 269.88)
    p.lineTo(651.0, 270.0)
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
    p.lineTo(6.0, 170.69)
    p.lineTo(6.31, 162.83)
    p.lineTo(7.24, 155.01)
    p.lineTo(8.77, 147.3)
    p.lineTo(10.91, 139.73)
    p.lineTo(13.64, 132.35)
    p.lineTo(16.94, 125.21)
    p.lineTo(20.79, 118.35)
    p.lineTo(25.16, 111.82)
    p.lineTo(30.04, 105.64)
    p.lineTo(35.39, 99.87)
    p.lineTo(41.17, 94.54)
    p.lineTo(47.36, 89.68)
    p.lineTo(53.91, 85.33)
    p.lineTo(60.78, 81.5)
    p.lineTo(67.93, 78.22)
    p.lineTo(75.31, 75.51)
    p.lineTo(82.89, 73.39)
    p.lineTo(90.61, 71.88)
    p.lineTo(106.98, 69.42)
    p.lineTo(123.38, 67.14)
    p.lineTo(139.81, 65.04)
    p.lineTo(156.25, 63.13)
    p.lineTo(172.72, 61.4)
    p.lineTo(189.21, 59.85)
    p.lineTo(205.71, 58.48)
    p.lineTo(222.22, 57.29)
    p.lineTo(238.75, 56.28)
    p.lineTo(255.29, 55.46)
    p.lineTo(271.83, 54.82)
    p.lineTo(288.39, 54.37)
    p.lineTo(304.94, 54.09)
    p.lineTo(321.5, 54.0)
    p.lineTo(338.06, 54.09)
    p.lineTo(354.61, 54.37)
    p.lineTo(371.17, 54.82)
    p.lineTo(387.71, 55.46)
    p.lineTo(404.25, 56.28)
    p.lineTo(420.78, 57.29)
    p.lineTo(437.29, 58.48)
    p.lineTo(453.79, 59.85)
    p.lineTo(470.28, 61.4)
    p.lineTo(486.75, 63.13)
    p.lineTo(503.19, 65.04)
    p.lineTo(519.62, 67.14)
    p.lineTo(536.02, 69.42)
    p.lineTo(552.39, 71.88)
    p.lineTo(560.11, 73.39)
    p.lineTo(567.69, 75.51)
    p.lineTo(575.07, 78.22)
    p.lineTo(582.22, 81.5)
    p.lineTo(589.09, 85.33)
    p.lineTo(595.64, 89.68)
    p.lineTo(601.83, 94.54)
    p.lineTo(607.61, 99.87)
    p.lineTo(612.96, 105.64)
    p.lineTo(617.84, 111.82)
    p.lineTo(622.21, 118.35)
    p.lineTo(626.06, 125.21)
    p.lineTo(629.36, 132.35)
    p.lineTo(632.09, 139.73)
    p.lineTo(634.23, 147.3)
    p.lineTo(635.76, 155.01)
    p.lineTo(636.69, 162.83)
    p.lineTo(637.0, 170.69)
    p.lineTo(637.0, 260.0)
    p.lineTo(637.17, 262.19)
    p.lineTo(637.69, 264.33)
    p.lineTo(638.53, 266.36)
    p.lineTo(639.67, 268.23)
    p.lineTo(641.1, 269.9)
    p.lineTo(642.77, 271.33)
    p.lineTo(644.64, 272.47)
    p.lineTo(646.67, 273.31)
    p.lineTo(648.81, 273.83)
    p.lineTo(651.0, 274.0)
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
    b0.moveTo(26.0, 271.0)
    b0.lineTo(26.0, 264.63)
    b0.lineTo(26.0, 258.26)
    b0.lineTo(26.0, 251.89)
    b0.lineTo(26.0, 245.52)
    b0.lineTo(26.0, 239.14)
    b0.lineTo(26.0, 232.77)
    b0.lineTo(26.0, 226.4)
    b0.lineTo(26.0, 220.03)
    b0.lineTo(26.0, 213.66)
    b0.lineTo(26.0, 207.29)
    bars.append(b0)
    let b1 = DashPath()
    b1.moveTo(26.0, 179.79)
    b1.lineTo(26.0, 173.42)
    b1.lineTo(26.14, 167.05)
    b1.lineTo(26.69, 160.71)
    b1.lineTo(27.73, 154.43)
    b1.lineTo(29.27, 148.25)
    b1.lineTo(31.3, 142.21)
    b1.lineTo(33.8, 136.36)
    b1.lineTo(36.76, 130.72)
    b1.lineTo(40.16, 125.34)
    b1.lineTo(43.98, 120.24)
    bars.append(b1)
    let b2 = DashPath()
    b2.moveTo(64.59, 102.25)
    b2.lineTo(70.17, 99.17)
    b2.lineTo(75.97, 96.55)
    b2.lineTo(81.97, 94.4)
    b2.lineTo(88.11, 92.73)
    b2.lineTo(94.37, 91.54)
    b2.lineTo(100.67, 90.59)
    b2.lineTo(106.97, 89.64)
    b2.lineTo(113.28, 88.74)
    b2.lineTo(119.59, 87.86)
    b2.lineTo(125.9, 86.98)
    bars.append(b2)
    let b3 = DashPath()
    b3.moveTo(153.19, 83.62)
    b3.lineTo(159.52, 82.9)
    b3.lineTo(165.86, 82.23)
    b3.lineTo(172.2, 81.56)
    b3.lineTo(178.54, 80.94)
    b3.lineTo(184.88, 80.34)
    b3.lineTo(191.22, 79.75)
    b3.lineTo(197.57, 79.22)
    b3.lineTo(203.92, 78.69)
    b3.lineTo(210.27, 78.2)
    b3.lineTo(216.63, 77.74)
    bars.append(b3)
    let b4 = DashPath()
    b4.moveTo(244.07, 76.04)
    b4.lineTo(250.44, 75.73)
    b4.lineTo(256.8, 75.42)
    b4.lineTo(263.17, 75.17)
    b4.lineTo(269.53, 74.93)
    b4.lineTo(275.9, 74.72)
    b4.lineTo(282.27, 74.54)
    b4.lineTo(288.64, 74.37)
    b4.lineTo(295.01, 74.26)
    b4.lineTo(301.38, 74.15)
    b4.lineTo(307.75, 74.08)
    bars.append(b4)
    let b5 = DashPath()
    b5.moveTo(335.25, 74.08)
    b5.lineTo(341.62, 74.15)
    b5.lineTo(347.99, 74.26)
    b5.lineTo(354.36, 74.37)
    b5.lineTo(360.73, 74.54)
    b5.lineTo(367.1, 74.72)
    b5.lineTo(373.47, 74.93)
    b5.lineTo(379.83, 75.17)
    b5.lineTo(386.2, 75.42)
    b5.lineTo(392.56, 75.73)
    b5.lineTo(398.93, 76.04)
    bars.append(b5)
    let b6 = DashPath()
    b6.moveTo(426.37, 77.74)
    b6.lineTo(432.73, 78.2)
    b6.lineTo(439.08, 78.69)
    b6.lineTo(445.43, 79.22)
    b6.lineTo(451.78, 79.75)
    b6.lineTo(458.12, 80.34)
    b6.lineTo(464.46, 80.94)
    b6.lineTo(470.8, 81.56)
    b6.lineTo(477.14, 82.23)
    b6.lineTo(483.48, 82.9)
    b6.lineTo(489.81, 83.62)
    bars.append(b6)
    let b7 = DashPath()
    b7.moveTo(517.1, 86.98)
    b7.lineTo(523.41, 87.86)
    b7.lineTo(529.72, 88.74)
    b7.lineTo(536.03, 89.64)
    b7.lineTo(542.33, 90.59)
    b7.lineTo(548.63, 91.54)
    b7.lineTo(554.89, 92.73)
    b7.lineTo(561.03, 94.4)
    b7.lineTo(567.03, 96.55)
    b7.lineTo(572.83, 99.17)
    b7.lineTo(578.41, 102.25)
    bars.append(b7)
    let b8 = DashPath()
    b8.moveTo(599.02, 120.24)
    b8.lineTo(602.84, 125.34)
    b8.lineTo(606.24, 130.72)
    b8.lineTo(609.2, 136.36)
    b8.lineTo(611.7, 142.21)
    b8.lineTo(613.73, 148.25)
    b8.lineTo(615.27, 154.43)
    b8.lineTo(616.31, 160.71)
    b8.lineTo(616.86, 167.05)
    b8.lineTo(617.0, 173.42)
    b8.lineTo(617.0, 179.79)
    bars.append(b8)
    let b9 = DashPath()
    b9.moveTo(617.0, 207.29)
    b9.lineTo(617.0, 213.66)
    b9.lineTo(617.0, 220.03)
    b9.lineTo(617.0, 226.4)
    b9.lineTo(617.0, 232.77)
    b9.lineTo(617.0, 239.14)
    b9.lineTo(617.0, 245.52)
    b9.lineTo(617.0, 251.89)
    b9.lineTo(617.0, 258.26)
    b9.lineTo(617.0, 264.63)
    b9.lineTo(617.0, 271.0)
    bars.append(b9)
    return bars
}

private func tbBuildPwrFrame() -> DashPath {
    let p = DashPath()
    p.moveTo(22.0, 356.6)
    p.lineTo(40.72, 355.14)
    p.lineTo(59.44, 353.78)
    p.lineTo(78.16, 352.52)
    p.lineTo(96.88, 351.35)
    p.lineTo(115.59, 350.27)
    p.lineTo(134.31, 349.28)
    p.lineTo(153.03, 348.39)
    p.lineTo(171.75, 347.6)
    p.lineTo(190.47, 346.89)
    p.lineTo(209.19, 346.29)
    p.lineTo(227.91, 345.77)
    p.lineTo(246.62, 345.35)
    p.lineTo(265.34, 345.02)
    p.lineTo(284.06, 344.79)
    p.lineTo(302.78, 344.65)
    p.lineTo(321.5, 344.6)
    p.lineTo(340.22, 344.65)
    p.lineTo(358.94, 344.79)
    p.lineTo(377.66, 345.02)
    p.lineTo(396.38, 345.35)
    p.lineTo(415.09, 345.77)
    p.lineTo(433.81, 346.29)
    p.lineTo(452.53, 346.89)
    p.lineTo(471.25, 347.6)
    p.lineTo(489.97, 348.39)
    p.lineTo(508.69, 349.28)
    p.lineTo(527.41, 350.27)
    p.lineTo(546.12, 351.35)
    p.lineTo(564.84, 352.52)
    p.lineTo(583.56, 353.78)
    p.lineTo(602.28, 355.14)
    p.lineTo(621.0, 356.6)
    p.lineTo(621.0, 385.9)
    p.lineTo(602.28, 384.44)
    p.lineTo(583.56, 383.08)
    p.lineTo(564.84, 381.82)
    p.lineTo(546.12, 380.65)
    p.lineTo(527.41, 379.57)
    p.lineTo(508.69, 378.58)
    p.lineTo(489.97, 377.69)
    p.lineTo(471.25, 376.9)
    p.lineTo(452.53, 376.19)
    p.lineTo(433.81, 375.59)
    p.lineTo(415.09, 375.07)
    p.lineTo(396.38, 374.65)
    p.lineTo(377.66, 374.32)
    p.lineTo(358.94, 374.09)
    p.lineTo(340.22, 373.95)
    p.lineTo(321.5, 373.9)
    p.lineTo(302.78, 373.95)
    p.lineTo(284.06, 374.09)
    p.lineTo(265.34, 374.32)
    p.lineTo(246.62, 374.65)
    p.lineTo(227.91, 375.07)
    p.lineTo(209.19, 375.59)
    p.lineTo(190.47, 376.19)
    p.lineTo(171.75, 376.9)
    p.lineTo(153.03, 377.69)
    p.lineTo(134.31, 378.58)
    p.lineTo(115.59, 379.57)
    p.lineTo(96.88, 380.65)
    p.lineTo(78.16, 381.82)
    p.lineTo(59.44, 383.08)
    p.lineTo(40.72, 384.44)
    p.lineTo(22.0, 385.9)
    p.close()
    return p
}

private func tbBuildPwrBlocks() -> [DashPath] {
    var arr: [DashPath] = []
    let k0 = DashPath()
    k0.moveTo(24.6, 358.79)
    k0.lineTo(29.51, 358.4)
    k0.lineTo(34.42, 358.02)
    k0.lineTo(34.42, 382.52)
    k0.lineTo(29.51, 382.9)
    k0.lineTo(24.6, 383.29)
    k0.close()
    arr.append(k0)
    let k1 = DashPath()
    k1.moveTo(37.02, 357.82)
    k1.lineTo(41.94, 357.45)
    k1.lineTo(46.85, 357.09)
    k1.lineTo(46.85, 381.59)
    k1.lineTo(41.94, 381.95)
    k1.lineTo(37.02, 382.32)
    k1.close()
    arr.append(k1)
    let k2 = DashPath()
    k2.moveTo(49.45, 356.9)
    k2.lineTo(54.36, 356.54)
    k2.lineTo(59.28, 356.2)
    k2.lineTo(59.28, 380.7)
    k2.lineTo(54.36, 381.04)
    k2.lineTo(49.45, 381.4)
    k2.close()
    arr.append(k2)
    let k3 = DashPath()
    k3.moveTo(61.88, 356.01)
    k3.lineTo(66.79, 355.68)
    k3.lineTo(71.7, 355.34)
    k3.lineTo(71.7, 379.84)
    k3.lineTo(66.79, 380.18)
    k3.lineTo(61.88, 380.51)
    k3.close()
    arr.append(k3)
    let k4 = DashPath()
    k4.moveTo(74.3, 355.17)
    k4.lineTo(79.21, 354.85)
    k4.lineTo(84.12, 354.53)
    k4.lineTo(84.12, 379.03)
    k4.lineTo(79.21, 379.35)
    k4.lineTo(74.3, 379.67)
    k4.close()
    arr.append(k4)
    let k5 = DashPath()
    k5.moveTo(86.72, 354.37)
    k5.lineTo(91.64, 354.06)
    k5.lineTo(96.55, 353.76)
    k5.lineTo(96.55, 378.26)
    k5.lineTo(91.64, 378.56)
    k5.lineTo(86.72, 378.87)
    k5.close()
    arr.append(k5)
    let k6 = DashPath()
    k6.moveTo(99.15, 353.61)
    k6.lineTo(104.06, 353.32)
    k6.lineTo(108.98, 353.04)
    k6.lineTo(108.98, 377.54)
    k6.lineTo(104.06, 377.82)
    k6.lineTo(99.15, 378.11)
    k6.close()
    arr.append(k6)
    let k7 = DashPath()
    k7.moveTo(111.57, 352.89)
    k7.lineTo(116.49, 352.62)
    k7.lineTo(121.4, 352.35)
    k7.lineTo(121.4, 376.85)
    k7.lineTo(116.49, 377.12)
    k7.lineTo(111.57, 377.39)
    k7.close()
    arr.append(k7)
    let k8 = DashPath()
    k8.moveTo(124.0, 352.21)
    k8.lineTo(128.91, 351.96)
    k8.lineTo(133.82, 351.71)
    k8.lineTo(133.82, 376.21)
    k8.lineTo(128.91, 376.46)
    k8.lineTo(124.0, 376.71)
    k8.close()
    arr.append(k8)
    let k9 = DashPath()
    k9.moveTo(136.42, 351.58)
    k9.lineTo(141.34, 351.34)
    k9.lineTo(146.25, 351.1)
    k9.lineTo(146.25, 375.6)
    k9.lineTo(141.34, 375.84)
    k9.lineTo(136.42, 376.08)
    k9.close()
    arr.append(k9)
    let k10 = DashPath()
    k10.moveTo(148.85, 350.98)
    k10.lineTo(153.76, 350.76)
    k10.lineTo(158.67, 350.54)
    k10.lineTo(158.67, 375.04)
    k10.lineTo(153.76, 375.26)
    k10.lineTo(148.85, 375.48)
    k10.close()
    arr.append(k10)
    let k11 = DashPath()
    k11.moveTo(161.27, 350.43)
    k11.lineTo(166.19, 350.22)
    k11.lineTo(171.1, 350.02)
    k11.lineTo(171.1, 374.52)
    k11.lineTo(166.19, 374.72)
    k11.lineTo(161.27, 374.93)
    k11.close()
    arr.append(k11)
    let k12 = DashPath()
    k12.moveTo(173.7, 349.92)
    k12.lineTo(178.61, 349.73)
    k12.lineTo(183.52, 349.54)
    k12.lineTo(183.52, 374.04)
    k12.lineTo(178.61, 374.23)
    k12.lineTo(173.7, 374.42)
    k12.close()
    arr.append(k12)
    let k13 = DashPath()
    k13.moveTo(186.12, 349.45)
    k13.lineTo(191.04, 349.27)
    k13.lineTo(195.95, 349.11)
    k13.lineTo(195.95, 373.61)
    k13.lineTo(191.04, 373.77)
    k13.lineTo(186.12, 373.95)
    k13.close()
    arr.append(k13)
    let k14 = DashPath()
    k14.moveTo(198.55, 349.02)
    k14.lineTo(203.46, 348.86)
    k14.lineTo(208.37, 348.71)
    k14.lineTo(208.37, 373.21)
    k14.lineTo(203.46, 373.36)
    k14.lineTo(198.55, 373.52)
    k14.close()
    arr.append(k14)
    let k15 = DashPath()
    k15.moveTo(210.97, 348.63)
    k15.lineTo(215.89, 348.49)
    k15.lineTo(220.8, 348.35)
    k15.lineTo(220.8, 372.85)
    k15.lineTo(215.89, 372.99)
    k15.lineTo(210.97, 373.13)
    k15.close()
    arr.append(k15)
    let k16 = DashPath()
    k16.moveTo(223.4, 348.29)
    k16.lineTo(228.31, 348.16)
    k16.lineTo(233.22, 348.04)
    k16.lineTo(233.22, 372.54)
    k16.lineTo(228.31, 372.66)
    k16.lineTo(223.4, 372.79)
    k16.close()
    arr.append(k16)
    let k17 = DashPath()
    k17.moveTo(235.82, 347.98)
    k17.lineTo(240.74, 347.87)
    k17.lineTo(245.65, 347.77)
    k17.lineTo(245.65, 372.27)
    k17.lineTo(240.74, 372.37)
    k17.lineTo(235.82, 372.48)
    k17.close()
    arr.append(k17)
    let k18 = DashPath()
    k18.moveTo(248.25, 347.72)
    k18.lineTo(253.16, 347.62)
    k18.lineTo(258.07, 347.54)
    k18.lineTo(258.07, 372.04)
    k18.lineTo(253.16, 372.12)
    k18.lineTo(248.25, 372.22)
    k18.close()
    arr.append(k18)
    let k19 = DashPath()
    k19.moveTo(260.68, 347.49)
    k19.lineTo(265.59, 347.42)
    k19.lineTo(270.5, 347.35)
    k19.lineTo(270.5, 371.85)
    k19.lineTo(265.59, 371.92)
    k19.lineTo(260.68, 371.99)
    k19.close()
    arr.append(k19)
    let k20 = DashPath()
    k20.moveTo(273.1, 347.31)
    k20.lineTo(278.01, 347.25)
    k20.lineTo(282.92, 347.2)
    k20.lineTo(282.92, 371.7)
    k20.lineTo(278.01, 371.75)
    k20.lineTo(273.1, 371.81)
    k20.close()
    arr.append(k20)
    let k21 = DashPath()
    k21.moveTo(285.52, 347.17)
    k21.lineTo(290.44, 347.13)
    k21.lineTo(295.35, 347.09)
    k21.lineTo(295.35, 371.59)
    k21.lineTo(290.44, 371.63)
    k21.lineTo(285.52, 371.67)
    k21.close()
    arr.append(k21)
    let k22 = DashPath()
    k22.moveTo(297.95, 347.07)
    k22.lineTo(302.86, 347.05)
    k22.lineTo(307.77, 347.03)
    k22.lineTo(307.77, 371.53)
    k22.lineTo(302.86, 371.55)
    k22.lineTo(297.95, 371.57)
    k22.close()
    arr.append(k22)
    let k23 = DashPath()
    k23.moveTo(310.38, 347.02)
    k23.lineTo(315.29, 347.01)
    k23.lineTo(320.2, 347.0)
    k23.lineTo(320.2, 371.5)
    k23.lineTo(315.29, 371.51)
    k23.lineTo(310.38, 371.52)
    k23.close()
    arr.append(k23)
    let k24 = DashPath()
    k24.moveTo(322.8, 347.0)
    k24.lineTo(327.71, 347.01)
    k24.lineTo(332.62, 347.02)
    k24.lineTo(332.62, 371.52)
    k24.lineTo(327.71, 371.51)
    k24.lineTo(322.8, 371.5)
    k24.close()
    arr.append(k24)
    let k25 = DashPath()
    k25.moveTo(335.23, 347.03)
    k25.lineTo(340.14, 347.05)
    k25.lineTo(345.05, 347.07)
    k25.lineTo(345.05, 371.57)
    k25.lineTo(340.14, 371.55)
    k25.lineTo(335.23, 371.53)
    k25.close()
    arr.append(k25)
    let k26 = DashPath()
    k26.moveTo(347.65, 347.09)
    k26.lineTo(352.56, 347.13)
    k26.lineTo(357.47, 347.17)
    k26.lineTo(357.47, 371.67)
    k26.lineTo(352.56, 371.63)
    k26.lineTo(347.65, 371.59)
    k26.close()
    arr.append(k26)
    let k27 = DashPath()
    k27.moveTo(360.07, 347.2)
    k27.lineTo(364.99, 347.25)
    k27.lineTo(369.9, 347.31)
    k27.lineTo(369.9, 371.81)
    k27.lineTo(364.99, 371.75)
    k27.lineTo(360.07, 371.7)
    k27.close()
    arr.append(k27)
    let k28 = DashPath()
    k28.moveTo(372.5, 347.35)
    k28.lineTo(377.41, 347.42)
    k28.lineTo(382.32, 347.49)
    k28.lineTo(382.32, 371.99)
    k28.lineTo(377.41, 371.92)
    k28.lineTo(372.5, 371.85)
    k28.close()
    arr.append(k28)
    let k29 = DashPath()
    k29.moveTo(384.93, 347.54)
    k29.lineTo(389.84, 347.62)
    k29.lineTo(394.75, 347.72)
    k29.lineTo(394.75, 372.22)
    k29.lineTo(389.84, 372.12)
    k29.lineTo(384.93, 372.04)
    k29.close()
    arr.append(k29)
    let k30 = DashPath()
    k30.moveTo(397.35, 347.77)
    k30.lineTo(402.26, 347.87)
    k30.lineTo(407.17, 347.98)
    k30.lineTo(407.17, 372.48)
    k30.lineTo(402.26, 372.37)
    k30.lineTo(397.35, 372.27)
    k30.close()
    arr.append(k30)
    let k31 = DashPath()
    k31.moveTo(409.77, 348.04)
    k31.lineTo(414.69, 348.16)
    k31.lineTo(419.6, 348.29)
    k31.lineTo(419.6, 372.79)
    k31.lineTo(414.69, 372.66)
    k31.lineTo(409.77, 372.54)
    k31.close()
    arr.append(k31)
    let k32 = DashPath()
    k32.moveTo(422.2, 348.35)
    k32.lineTo(427.11, 348.49)
    k32.lineTo(432.02, 348.63)
    k32.lineTo(432.02, 373.13)
    k32.lineTo(427.11, 372.99)
    k32.lineTo(422.2, 372.85)
    k32.close()
    arr.append(k32)
    let k33 = DashPath()
    k33.moveTo(434.62, 348.71)
    k33.lineTo(439.54, 348.86)
    k33.lineTo(444.45, 349.02)
    k33.lineTo(444.45, 373.52)
    k33.lineTo(439.54, 373.36)
    k33.lineTo(434.62, 373.21)
    k33.close()
    arr.append(k33)
    let k34 = DashPath()
    k34.moveTo(447.05, 349.11)
    k34.lineTo(451.96, 349.27)
    k34.lineTo(456.88, 349.45)
    k34.lineTo(456.88, 373.95)
    k34.lineTo(451.96, 373.77)
    k34.lineTo(447.05, 373.61)
    k34.close()
    arr.append(k34)
    let k35 = DashPath()
    k35.moveTo(459.47, 349.54)
    k35.lineTo(464.39, 349.73)
    k35.lineTo(469.3, 349.92)
    k35.lineTo(469.3, 374.42)
    k35.lineTo(464.39, 374.23)
    k35.lineTo(459.47, 374.04)
    k35.close()
    arr.append(k35)
    let k36 = DashPath()
    k36.moveTo(471.9, 350.02)
    k36.lineTo(476.81, 350.22)
    k36.lineTo(481.72, 350.43)
    k36.lineTo(481.72, 374.93)
    k36.lineTo(476.81, 374.72)
    k36.lineTo(471.9, 374.52)
    k36.close()
    arr.append(k36)
    let k37 = DashPath()
    k37.moveTo(484.32, 350.54)
    k37.lineTo(489.24, 350.76)
    k37.lineTo(494.15, 350.98)
    k37.lineTo(494.15, 375.48)
    k37.lineTo(489.24, 375.26)
    k37.lineTo(484.32, 375.04)
    k37.close()
    arr.append(k37)
    let k38 = DashPath()
    k38.moveTo(496.75, 351.1)
    k38.lineTo(501.66, 351.34)
    k38.lineTo(506.57, 351.58)
    k38.lineTo(506.57, 376.08)
    k38.lineTo(501.66, 375.84)
    k38.lineTo(496.75, 375.6)
    k38.close()
    arr.append(k38)
    let k39 = DashPath()
    k39.moveTo(509.17, 351.71)
    k39.lineTo(514.09, 351.96)
    k39.lineTo(519.0, 352.21)
    k39.lineTo(519.0, 376.71)
    k39.lineTo(514.09, 376.46)
    k39.lineTo(509.17, 376.21)
    k39.close()
    arr.append(k39)
    let k40 = DashPath()
    k40.moveTo(521.6, 352.35)
    k40.lineTo(526.51, 352.62)
    k40.lineTo(531.42, 352.89)
    k40.lineTo(531.42, 377.39)
    k40.lineTo(526.51, 377.12)
    k40.lineTo(521.6, 376.85)
    k40.close()
    arr.append(k40)
    let k41 = DashPath()
    k41.moveTo(534.02, 353.04)
    k41.lineTo(538.94, 353.32)
    k41.lineTo(543.85, 353.61)
    k41.lineTo(543.85, 378.11)
    k41.lineTo(538.94, 377.82)
    k41.lineTo(534.02, 377.54)
    k41.close()
    arr.append(k41)
    let k42 = DashPath()
    k42.moveTo(546.45, 353.76)
    k42.lineTo(551.36, 354.06)
    k42.lineTo(556.27, 354.37)
    k42.lineTo(556.27, 378.87)
    k42.lineTo(551.36, 378.56)
    k42.lineTo(546.45, 378.26)
    k42.close()
    arr.append(k42)
    let k43 = DashPath()
    k43.moveTo(558.88, 354.53)
    k43.lineTo(563.79, 354.85)
    k43.lineTo(568.7, 355.17)
    k43.lineTo(568.7, 379.67)
    k43.lineTo(563.79, 379.35)
    k43.lineTo(558.88, 379.03)
    k43.close()
    arr.append(k43)
    let k44 = DashPath()
    k44.moveTo(571.3, 355.34)
    k44.lineTo(576.21, 355.68)
    k44.lineTo(581.12, 356.01)
    k44.lineTo(581.12, 380.51)
    k44.lineTo(576.21, 380.18)
    k44.lineTo(571.3, 379.84)
    k44.close()
    arr.append(k44)
    let k45 = DashPath()
    k45.moveTo(583.73, 356.2)
    k45.lineTo(588.64, 356.54)
    k45.lineTo(593.55, 356.9)
    k45.lineTo(593.55, 381.4)
    k45.lineTo(588.64, 381.04)
    k45.lineTo(583.73, 380.7)
    k45.close()
    arr.append(k45)
    let k46 = DashPath()
    k46.moveTo(596.15, 357.09)
    k46.lineTo(601.06, 357.45)
    k46.lineTo(605.98, 357.82)
    k46.lineTo(605.98, 382.32)
    k46.lineTo(601.06, 381.95)
    k46.lineTo(596.15, 381.59)
    k46.close()
    arr.append(k46)
    let k47 = DashPath()
    k47.moveTo(608.57, 358.02)
    k47.lineTo(613.49, 358.4)
    k47.lineTo(618.4, 358.79)
    k47.lineTo(618.4, 383.29)
    k47.lineTo(613.49, 382.9)
    k47.lineTo(608.57, 382.52)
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
    p.moveTo(46.0, 250.0)
    p.lineTo(66.0, 250.0)
    p.lineTo(66.0, 255.55)
    p.lineTo(51.55, 255.55)
    p.lineTo(51.55, 262.23)
    p.lineTo(63.2, 262.23)
    p.lineTo(63.2, 267.77)
    p.lineTo(51.55, 267.77)
    p.lineTo(51.55, 274.45)
    p.lineTo(66.0, 274.45)
    p.lineTo(66.0, 280.0)
    p.lineTo(46.0, 280.0)
    p.close()
    p.moveTo(577.0, 250.0)
    p.lineTo(597.0, 250.0)
    p.lineTo(597.0, 255.55)
    p.lineTo(582.55, 255.55)
    p.lineTo(582.55, 262.23)
    p.lineTo(594.0, 262.23)
    p.lineTo(594.0, 267.77)
    p.lineTo(582.55, 267.77)
    p.lineTo(582.55, 280.0)
    p.lineTo(577.0, 280.0)
    p.close()
    p.moveTo(263.37, 448.3)
    p.lineTo(266.65, 448.3)
    p.lineTo(269.28, 460.11)
    p.lineTo(272.23, 448.3)
    p.lineTo(275.84, 448.3)
    p.lineTo(278.79, 460.11)
    p.lineTo(281.41, 448.3)
    p.lineTo(284.69, 448.3)
    p.lineTo(280.59, 464.7)
    p.lineTo(276.98, 464.7)
    p.lineTo(274.03, 453.06)
    p.lineTo(271.08, 464.7)
    p.lineTo(267.47, 464.7)
    p.close()
    p.moveTo(489.17, 448.3)
    p.lineTo(492.78, 448.3)
    p.lineTo(497.04, 460.44)
    p.lineTo(501.3, 448.3)
    p.lineTo(504.91, 448.3)
    p.lineTo(498.84, 464.7)
    p.lineTo(495.24, 464.7)
    p.close()
    p.moveTo(540.28, 448.3)
    p.lineTo(544.71, 448.3)
    p.lineTo(549.63, 459.45)
    p.lineTo(554.55, 448.3)
    p.lineTo(558.98, 448.3)
    p.lineTo(558.98, 464.7)
    p.lineTo(555.7, 464.7)
    p.lineTo(555.7, 453.22)
    p.lineTo(550.94, 464.04)
    p.lineTo(548.32, 464.04)
    p.lineTo(543.56, 453.22)
    p.lineTo(543.56, 464.7)
    p.lineTo(540.28, 464.7)
    p.close()
    p.moveTo(561.76, 448.3)
    p.lineTo(576.52, 448.3)
    p.lineTo(576.52, 451.25)
    p.lineTo(570.78, 451.25)
    p.lineTo(570.78, 464.7)
    p.lineTo(567.5, 464.7)
    p.lineTo(567.5, 451.25)
    p.lineTo(561.76, 451.25)
    p.close()
    return p
}

private func tbBuildTpmsFLabel() -> DashPath {
    let p = DashPath()
    p.moveTo(613.66, 413.22)
    p.lineTo(626.78, 413.22)
    p.lineTo(626.78, 416.17)
    p.lineTo(616.94, 416.17)
    p.lineTo(616.94, 420.11)
    p.lineTo(625.46, 420.11)
    p.lineTo(625.46, 423.06)
    p.lineTo(616.94, 423.06)
    p.lineTo(616.94, 429.62)
    p.lineTo(613.66, 429.62)
    p.close()
    return p
}

private func tbBuildTpmsRLabel() -> DashPath {
    let p = DashPath()
    p.moveTo(613.66, 446.22)
    p.lineTo(623.82, 446.22)
    p.lineTo(624.76, 446.34)
    p.lineTo(625.63, 446.7)
    p.lineTo(626.38, 447.28)
    p.lineTo(626.95, 448.02)
    p.lineTo(627.31, 448.89)
    p.lineTo(627.43, 449.83)
    p.lineTo(627.43, 452.29)
    p.lineTo(627.32, 453.19)
    p.lineTo(626.99, 454.03)
    p.lineTo(626.45, 454.76)
    p.lineTo(625.76, 455.34)
    p.lineTo(624.94, 455.72)
    p.lineTo(628.74, 462.62)
    p.lineTo(625.14, 462.62)
    p.lineTo(621.69, 456.06)
    p.lineTo(616.94, 456.06)
    p.lineTo(616.94, 462.62)
    p.lineTo(613.66, 462.62)
    p.close()
    p.moveTo(616.94, 453.27)
    p.lineTo(623.0, 453.27)
    p.lineTo(623.51, 453.17)
    p.lineTo(623.93, 452.89)
    p.lineTo(624.22, 452.46)
    p.lineTo(624.32, 451.96)
    p.lineTo(624.32, 450.48)
    p.lineTo(624.22, 449.98)
    p.lineTo(623.93, 449.56)
    p.lineTo(623.51, 449.27)
    p.lineTo(623.0, 449.17)
    p.lineTo(616.94, 449.17)
    p.close()
    return p
}

private func tbBuildTempCLabel() -> DashPath {
    let p = DashPath()
    p.moveTo(831.93, 442.88)
    p.lineTo(831.93, 442.39)
    p.lineTo(831.85, 441.89)
    p.lineTo(831.61, 441.43)
    p.lineTo(831.25, 441.07)
    p.lineTo(830.79, 440.83)
    p.lineTo(830.29, 440.75)
    p.lineTo(824.71, 440.75)
    p.lineTo(824.21, 440.83)
    p.lineTo(823.75, 441.07)
    p.lineTo(823.39, 441.43)
    p.lineTo(823.15, 441.89)
    p.lineTo(823.07, 442.39)
    p.lineTo(823.07, 449.61)
    p.lineTo(823.15, 450.11)
    p.lineTo(823.39, 450.57)
    p.lineTo(823.75, 450.93)
    p.lineTo(824.21, 451.17)
    p.lineTo(824.71, 451.25)
    p.lineTo(830.29, 451.25)
    p.lineTo(830.79, 451.17)
    p.lineTo(831.25, 450.93)
    p.lineTo(831.61, 450.57)
    p.lineTo(831.85, 450.11)
    p.lineTo(831.93, 449.61)
    p.lineTo(831.93, 449.12)
    p.lineTo(835.21, 449.12)
    p.lineTo(835.21, 450.1)
    p.lineTo(835.07, 451.16)
    p.lineTo(834.66, 452.15)
    p.lineTo(834.01, 453.0)
    p.lineTo(833.16, 453.65)
    p.lineTo(832.17, 454.06)
    p.lineTo(831.11, 454.2)
    p.lineTo(823.89, 454.2)
    p.lineTo(822.83, 454.06)
    p.lineTo(821.84, 453.65)
    p.lineTo(820.99, 453.0)
    p.lineTo(820.34, 452.15)
    p.lineTo(819.93, 451.16)
    p.lineTo(819.79, 450.1)
    p.lineTo(819.79, 441.9)
    p.lineTo(819.93, 440.84)
    p.lineTo(820.34, 439.85)
    p.lineTo(820.99, 439.0)
    p.lineTo(821.84, 438.35)
    p.lineTo(822.83, 437.94)
    p.lineTo(823.89, 437.8)
    p.lineTo(831.11, 437.8)
    p.lineTo(832.17, 437.94)
    p.lineTo(833.16, 438.35)
    p.lineTo(834.01, 439.0)
    p.lineTo(834.66, 439.85)
    p.lineTo(835.07, 440.84)
    p.lineTo(835.21, 441.9)
    p.lineTo(835.21, 442.88)
    p.close()
    p.moveTo(818.3, 424.5)
    p.lineTo(817.91, 426.45)
    p.lineTo(816.81, 428.11)
    p.lineTo(815.15, 429.21)
    p.lineTo(813.2, 429.6)
    p.lineTo(811.25, 429.21)
    p.lineTo(809.59, 428.11)
    p.lineTo(808.49, 426.45)
    p.lineTo(808.1, 424.5)
    p.lineTo(808.49, 422.55)
    p.lineTo(809.59, 420.89)
    p.lineTo(811.25, 419.79)
    p.lineTo(813.2, 419.4)
    p.lineTo(815.15, 419.79)
    p.lineTo(816.81, 420.89)
    p.lineTo(817.91, 422.55)
    p.close()
    p.moveTo(815.7, 424.5)
    p.lineTo(815.45, 423.42)
    p.lineTo(814.76, 422.55)
    p.lineTo(813.76, 422.06)
    p.lineTo(812.64, 422.06)
    p.lineTo(811.64, 422.55)
    p.lineTo(810.95, 423.42)
    p.lineTo(810.7, 424.5)
    p.lineTo(810.95, 425.58)
    p.lineTo(811.64, 426.45)
    p.lineTo(812.64, 426.94)
    p.lineTo(813.76, 426.94)
    p.lineTo(814.76, 426.45)
    p.lineTo(815.45, 425.58)
    p.close()
    return p
}

private func tbBuildTriUp() -> DashPath {
    let p = DashPath()
    p.moveTo(65.76, 447.0)
    p.lineTo(76.76, 465.0)
    p.lineTo(54.76, 465.0)
    p.close()
    return p
}

private func tbBuildTriDown() -> DashPath {
    let p = DashPath()
    p.moveTo(87.76, 447.0)
    p.lineTo(109.76, 447.0)
    p.lineTo(98.76, 465.0)
    p.close()
    return p
}

private func tbBuildDivCenter() -> DashPath {
    let p = DashPath()
    p.moveTo(306.82, 388.0)
    p.lineTo(307.43, 388.12)
    p.lineTo(307.95, 388.47)
    p.lineTo(308.3, 388.99)
    p.lineTo(308.42, 389.6)
    p.lineTo(308.42, 465.4)
    p.lineTo(308.3, 466.01)
    p.lineTo(307.95, 466.53)
    p.lineTo(307.43, 466.88)
    p.lineTo(306.82, 467.0)
    p.lineTo(306.62, 467.0)
    p.lineTo(306.01, 466.88)
    p.lineTo(305.49, 466.53)
    p.lineTo(305.14, 466.01)
    p.lineTo(305.02, 465.4)
    p.lineTo(305.02, 389.6)
    p.lineTo(305.14, 388.99)
    p.lineTo(305.49, 388.47)
    p.lineTo(306.01, 388.12)
    p.lineTo(306.62, 388.0)
    p.close()
    return p
}

private func tbBuildDivRight() -> DashPath {
    let p = DashPath()
    p.moveTo(703.4, 408.0)
    p.lineTo(703.94, 408.11)
    p.lineTo(704.39, 408.41)
    p.lineTo(704.69, 408.86)
    p.lineTo(704.8, 409.4)
    p.lineTo(704.8, 464.6)
    p.lineTo(704.69, 465.14)
    p.lineTo(704.39, 465.59)
    p.lineTo(703.94, 465.89)
    p.lineTo(703.4, 466.0)
    p.lineTo(703.4, 466.0)
    p.lineTo(702.86, 465.89)
    p.lineTo(702.41, 465.59)
    p.lineTo(702.11, 465.14)
    p.lineTo(702.0, 464.6)
    p.lineTo(702.0, 409.4)
    p.lineTo(702.11, 408.86)
    p.lineTo(702.41, 408.41)
    p.lineTo(702.86, 408.11)
    p.lineTo(703.4, 408.0)
    p.close()
    return p
}

private func tbBuildGearBoxGhost() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    return p
}

private func tbBuildGearCutout_0() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(541.24, 430.0)
    p.lineTo(547.7, 430.0)
    p.lineTo(547.7, 417.08)
    p.lineTo(568.44, 417.08)
    p.lineTo(570.2, 416.85)
    p.lineTo(571.84, 416.17)
    p.lineTo(573.25, 415.09)
    p.lineTo(574.33, 413.68)
    p.lineTo(575.01, 412.04)
    p.lineTo(575.24, 410.28)
    p.lineTo(575.24, 402.8)
    p.lineTo(575.01, 401.04)
    p.lineTo(574.33, 399.4)
    p.lineTo(573.25, 397.99)
    p.lineTo(571.84, 396.91)
    p.lineTo(570.2, 396.23)
    p.lineTo(568.44, 396.0)
    p.lineTo(541.24, 396.0)
    p.close()
    p.moveTo(547.7, 401.78)
    p.lineTo(566.06, 401.78)
    p.lineTo(567.1, 401.99)
    p.lineTo(567.98, 402.58)
    p.lineTo(568.57, 403.46)
    p.lineTo(568.78, 404.5)
    p.lineTo(568.78, 408.58)
    p.lineTo(568.57, 409.62)
    p.lineTo(567.98, 410.5)
    p.lineTo(567.1, 411.09)
    p.lineTo(566.06, 411.3)
    p.lineTo(547.7, 411.3)
    p.close()
    return p
}

private func tbBuildGearCutout_1() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(539.2, 430.0)
    p.lineTo(546.68, 430.0)
    p.lineTo(549.57, 422.52)
    p.lineTo(566.91, 422.52)
    p.lineTo(569.8, 430.0)
    p.lineTo(577.28, 430.0)
    p.lineTo(563.68, 396.0)
    p.lineTo(552.8, 396.0)
    p.close()
    p.moveTo(556.2, 401.78)
    p.lineTo(560.28, 401.78)
    p.lineTo(564.7, 416.74)
    p.lineTo(551.78, 416.74)
    p.close()
    return p
}

private func tbBuildGearCutout_2() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(550.08, 402.12)
    p.lineTo(557.56, 402.12)
    p.lineTo(557.56, 430.0)
    p.lineTo(564.36, 430.0)
    p.lineTo(564.36, 396.0)
    p.lineTo(550.08, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_3() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(547.02, 406.88)
    p.lineTo(547.02, 403.82)
    p.lineTo(547.18, 403.04)
    p.lineTo(547.62, 402.38)
    p.lineTo(548.28, 401.94)
    p.lineTo(549.06, 401.78)
    p.lineTo(567.42, 401.78)
    p.lineTo(568.2, 401.94)
    p.lineTo(568.86, 402.38)
    p.lineTo(569.3, 403.04)
    p.lineTo(569.46, 403.82)
    p.lineTo(569.46, 407.9)
    p.lineTo(569.3, 408.68)
    p.lineTo(568.86, 409.34)
    p.lineTo(568.2, 409.78)
    p.lineTo(567.42, 409.94)
    p.lineTo(547.02, 409.94)
    p.lineTo(545.26, 410.17)
    p.lineTo(543.62, 410.85)
    p.lineTo(542.21, 411.93)
    p.lineTo(541.13, 413.34)
    p.lineTo(540.45, 414.98)
    p.lineTo(540.22, 416.74)
    p.lineTo(540.22, 430.0)
    p.lineTo(576.26, 430.0)
    p.lineTo(576.26, 424.22)
    p.lineTo(547.02, 424.22)
    p.lineTo(547.02, 417.76)
    p.lineTo(547.18, 416.98)
    p.lineTo(547.62, 416.32)
    p.lineTo(548.28, 415.88)
    p.lineTo(549.06, 415.72)
    p.lineTo(569.12, 415.72)
    p.lineTo(570.88, 415.49)
    p.lineTo(572.52, 414.81)
    p.lineTo(573.93, 413.73)
    p.lineTo(575.01, 412.32)
    p.lineTo(575.69, 410.68)
    p.lineTo(575.92, 408.92)
    p.lineTo(575.92, 402.8)
    p.lineTo(575.69, 401.04)
    p.lineTo(575.01, 399.4)
    p.lineTo(573.93, 397.99)
    p.lineTo(572.52, 396.91)
    p.lineTo(570.88, 396.23)
    p.lineTo(569.12, 396.0)
    p.lineTo(547.36, 396.0)
    p.lineTo(545.6, 396.23)
    p.lineTo(543.96, 396.91)
    p.lineTo(542.55, 397.99)
    p.lineTo(541.47, 399.4)
    p.lineTo(540.79, 401.04)
    p.lineTo(540.56, 402.8)
    p.lineTo(540.56, 406.88)
    p.close()
    return p
}

private func tbBuildGearCutout_4() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(540.9, 401.78)
    p.lineTo(567.08, 401.78)
    p.lineTo(567.86, 401.94)
    p.lineTo(568.52, 402.38)
    p.lineTo(568.96, 403.04)
    p.lineTo(569.12, 403.82)
    p.lineTo(569.12, 407.9)
    p.lineTo(568.96, 408.68)
    p.lineTo(568.52, 409.34)
    p.lineTo(567.86, 409.78)
    p.lineTo(567.08, 409.94)
    p.lineTo(550.08, 409.94)
    p.lineTo(550.08, 415.72)
    p.lineTo(567.42, 415.72)
    p.lineTo(568.33, 415.9)
    p.lineTo(569.1, 416.42)
    p.lineTo(569.62, 417.19)
    p.lineTo(569.8, 418.1)
    p.lineTo(569.8, 421.84)
    p.lineTo(569.62, 422.75)
    p.lineTo(569.1, 423.52)
    p.lineTo(568.33, 424.04)
    p.lineTo(567.42, 424.22)
    p.lineTo(549.06, 424.22)
    p.lineTo(548.28, 424.06)
    p.lineTo(547.62, 423.62)
    p.lineTo(547.18, 422.96)
    p.lineTo(547.02, 422.18)
    p.lineTo(547.02, 419.46)
    p.lineTo(540.56, 419.46)
    p.lineTo(540.56, 423.2)
    p.lineTo(540.79, 424.96)
    p.lineTo(541.47, 426.6)
    p.lineTo(542.55, 428.01)
    p.lineTo(543.96, 429.09)
    p.lineTo(545.6, 429.77)
    p.lineTo(547.36, 430.0)
    p.lineTo(569.46, 430.0)
    p.lineTo(571.22, 429.77)
    p.lineTo(572.86, 429.09)
    p.lineTo(574.27, 428.01)
    p.lineTo(575.35, 426.6)
    p.lineTo(576.03, 424.96)
    p.lineTo(576.26, 423.2)
    p.lineTo(576.26, 419.12)
    p.lineTo(575.95, 417.26)
    p.lineTo(575.07, 415.6)
    p.lineTo(573.69, 414.32)
    p.lineTo(571.98, 413.54)
    p.lineTo(572.86, 413.0)
    p.lineTo(571.55, 412.47)
    p.lineTo(573.16, 411.74)
    p.lineTo(574.45, 410.53)
    p.lineTo(575.29, 408.97)
    p.lineTo(575.58, 407.22)
    p.lineTo(575.58, 402.46)
    p.lineTo(575.36, 400.79)
    p.lineTo(574.71, 399.23)
    p.lineTo(573.69, 397.89)
    p.lineTo(572.35, 396.87)
    p.lineTo(570.79, 396.22)
    p.lineTo(569.12, 396.0)
    p.lineTo(540.9, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_5() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(539.88, 416.4)
    p.lineTo(539.88, 422.52)
    p.lineTo(563.68, 422.52)
    p.lineTo(563.68, 430.0)
    p.lineTo(570.48, 430.0)
    p.lineTo(570.48, 422.52)
    p.lineTo(576.6, 422.52)
    p.lineTo(576.6, 416.74)
    p.lineTo(570.48, 416.74)
    p.lineTo(570.48, 396.0)
    p.lineTo(560.96, 396.0)
    p.close()
    p.moveTo(563.68, 401.78)
    p.lineTo(563.68, 416.74)
    p.lineTo(547.36, 416.74)
    p.close()
    return p
}

private func tbBuildGearCutout_6() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(540.56, 430.0)
    p.lineTo(575.92, 430.0)
    p.lineTo(575.92, 424.22)
    p.lineTo(547.02, 424.22)
    p.lineTo(547.02, 415.89)
    p.lineTo(571.84, 415.89)
    p.lineTo(571.84, 410.11)
    p.lineTo(547.02, 410.11)
    p.lineTo(547.02, 401.78)
    p.lineTo(575.24, 401.78)
    p.lineTo(575.24, 396.0)
    p.lineTo(540.56, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_7() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(540.56, 430.0)
    p.lineTo(567.08, 430.0)
    p.lineTo(569.37, 429.7)
    p.lineTo(571.5, 428.82)
    p.lineTo(573.33, 427.41)
    p.lineTo(574.74, 425.58)
    p.lineTo(575.62, 423.45)
    p.lineTo(575.92, 421.16)
    p.lineTo(575.92, 404.84)
    p.lineTo(575.62, 402.55)
    p.lineTo(574.74, 400.42)
    p.lineTo(573.33, 398.59)
    p.lineTo(571.5, 397.18)
    p.lineTo(569.37, 396.3)
    p.lineTo(567.08, 396.0)
    p.lineTo(540.56, 396.0)
    p.close()
    p.moveTo(547.02, 401.78)
    p.lineTo(565.72, 401.78)
    p.lineTo(566.88, 401.96)
    p.lineTo(567.92, 402.49)
    p.lineTo(568.75, 403.32)
    p.lineTo(569.28, 404.36)
    p.lineTo(569.46, 405.52)
    p.lineTo(569.46, 420.48)
    p.lineTo(569.28, 421.64)
    p.lineTo(568.75, 422.68)
    p.lineTo(567.92, 423.51)
    p.lineTo(566.88, 424.04)
    p.lineTo(565.72, 424.22)
    p.lineTo(547.02, 424.22)
    p.close()
    return p
}

private func tbBuildGearCutout_8() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(575.58, 405.86)
    p.lineTo(575.58, 402.46)
    p.lineTo(575.36, 400.79)
    p.lineTo(574.71, 399.23)
    p.lineTo(573.69, 397.89)
    p.lineTo(572.35, 396.87)
    p.lineTo(570.79, 396.22)
    p.lineTo(569.12, 396.0)
    p.lineTo(547.36, 396.0)
    p.lineTo(545.6, 396.23)
    p.lineTo(543.96, 396.91)
    p.lineTo(542.55, 397.99)
    p.lineTo(541.47, 399.4)
    p.lineTo(540.79, 401.04)
    p.lineTo(540.56, 402.8)
    p.lineTo(540.56, 408.92)
    p.lineTo(540.79, 410.68)
    p.lineTo(541.47, 412.32)
    p.lineTo(542.55, 413.73)
    p.lineTo(543.96, 414.81)
    p.lineTo(545.6, 415.49)
    p.lineTo(547.36, 415.72)
    p.lineTo(567.42, 415.72)
    p.lineTo(568.2, 415.88)
    p.lineTo(568.86, 416.32)
    p.lineTo(569.3, 416.98)
    p.lineTo(569.46, 417.76)
    p.lineTo(569.46, 422.18)
    p.lineTo(569.3, 422.96)
    p.lineTo(568.86, 423.62)
    p.lineTo(568.2, 424.06)
    p.lineTo(567.42, 424.22)
    p.lineTo(549.06, 424.22)
    p.lineTo(548.28, 424.06)
    p.lineTo(547.62, 423.62)
    p.lineTo(547.18, 422.96)
    p.lineTo(547.02, 422.18)
    p.lineTo(547.02, 419.8)
    p.lineTo(540.22, 419.8)
    p.lineTo(540.22, 423.2)
    p.lineTo(540.45, 424.96)
    p.lineTo(541.13, 426.6)
    p.lineTo(542.21, 428.01)
    p.lineTo(543.62, 429.09)
    p.lineTo(545.26, 429.77)
    p.lineTo(547.02, 430.0)
    p.lineTo(569.46, 430.0)
    p.lineTo(571.22, 429.77)
    p.lineTo(572.86, 429.09)
    p.lineTo(574.27, 428.01)
    p.lineTo(575.35, 426.6)
    p.lineTo(576.03, 424.96)
    p.lineTo(576.26, 423.2)
    p.lineTo(576.26, 416.74)
    p.lineTo(576.03, 414.98)
    p.lineTo(575.35, 413.34)
    p.lineTo(574.27, 411.93)
    p.lineTo(572.86, 410.85)
    p.lineTo(571.22, 410.17)
    p.lineTo(569.46, 409.94)
    p.lineTo(549.06, 409.94)
    p.lineTo(548.28, 409.78)
    p.lineTo(547.62, 409.34)
    p.lineTo(547.18, 408.68)
    p.lineTo(547.02, 407.9)
    p.lineTo(547.02, 403.82)
    p.lineTo(547.18, 403.04)
    p.lineTo(547.62, 402.38)
    p.lineTo(548.28, 401.94)
    p.lineTo(549.06, 401.78)
    p.lineTo(567.08, 401.78)
    p.lineTo(567.86, 401.94)
    p.lineTo(568.52, 402.38)
    p.lineTo(568.96, 403.04)
    p.lineTo(569.12, 403.82)
    p.lineTo(569.12, 405.86)
    p.close()
    return p
}

private func tbBuildGearCutout_9() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(575.92, 406.2)
    p.lineTo(575.92, 404.16)
    p.lineTo(575.64, 402.05)
    p.lineTo(574.83, 400.08)
    p.lineTo(573.53, 398.39)
    p.lineTo(571.84, 397.09)
    p.lineTo(569.87, 396.28)
    p.lineTo(567.76, 396.0)
    p.lineTo(548.72, 396.0)
    p.lineTo(546.61, 396.28)
    p.lineTo(544.64, 397.09)
    p.lineTo(542.95, 398.39)
    p.lineTo(541.65, 400.08)
    p.lineTo(540.84, 402.05)
    p.lineTo(540.56, 404.16)
    p.lineTo(540.56, 421.84)
    p.lineTo(540.84, 423.95)
    p.lineTo(541.65, 425.92)
    p.lineTo(542.95, 427.61)
    p.lineTo(544.64, 428.91)
    p.lineTo(546.61, 429.72)
    p.lineTo(548.72, 430.0)
    p.lineTo(567.76, 430.0)
    p.lineTo(569.87, 429.72)
    p.lineTo(571.84, 428.91)
    p.lineTo(573.53, 427.61)
    p.lineTo(574.83, 425.92)
    p.lineTo(575.64, 423.95)
    p.lineTo(575.92, 421.84)
    p.lineTo(575.92, 419.8)
    p.lineTo(569.12, 419.8)
    p.lineTo(569.12, 420.82)
    p.lineTo(568.95, 421.87)
    p.lineTo(568.47, 422.82)
    p.lineTo(567.72, 423.57)
    p.lineTo(566.77, 424.05)
    p.lineTo(565.72, 424.22)
    p.lineTo(550.76, 424.22)
    p.lineTo(549.71, 424.05)
    p.lineTo(548.76, 423.57)
    p.lineTo(548.01, 422.82)
    p.lineTo(547.53, 421.87)
    p.lineTo(547.36, 420.82)
    p.lineTo(547.36, 405.18)
    p.lineTo(547.53, 404.13)
    p.lineTo(548.01, 403.18)
    p.lineTo(548.76, 402.43)
    p.lineTo(549.71, 401.95)
    p.lineTo(550.76, 401.78)
    p.lineTo(565.72, 401.78)
    p.lineTo(566.77, 401.95)
    p.lineTo(567.72, 402.43)
    p.lineTo(568.47, 403.18)
    p.lineTo(568.95, 404.13)
    p.lineTo(569.12, 405.18)
    p.lineTo(569.12, 406.2)
    p.close()
    return p
}

private func tbBuildGearCutout_10() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(541.24, 430.0)
    p.lineTo(548.04, 430.0)
    p.lineTo(548.04, 416.06)
    p.lineTo(571.16, 416.06)
    p.lineTo(571.16, 410.28)
    p.lineTo(548.04, 410.28)
    p.lineTo(548.04, 401.78)
    p.lineTo(575.24, 401.78)
    p.lineTo(575.24, 396.0)
    p.lineTo(541.24, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_11() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(540.56, 430.0)
    p.lineTo(547.36, 430.0)
    p.lineTo(547.36, 404.84)
    p.lineTo(567.76, 430.0)
    p.lineTo(575.92, 430.0)
    p.lineTo(575.92, 396.0)
    p.lineTo(569.12, 396.0)
    p.lineTo(569.12, 421.16)
    p.lineTo(548.72, 396.0)
    p.lineTo(540.56, 396.0)
    p.close()
    return p
}

private func tbBuildGearCutout_12() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(541.24, 430.0)
    p.lineTo(548.04, 430.0)
    p.lineTo(548.04, 416.06)
    p.lineTo(560.62, 416.06)
    p.lineTo(568.1, 430.0)
    p.lineTo(575.92, 430.0)
    p.lineTo(569.52, 415.83)
    p.lineTo(571.16, 415.15)
    p.lineTo(572.57, 414.07)
    p.lineTo(573.65, 412.66)
    p.lineTo(574.33, 411.02)
    p.lineTo(574.56, 409.26)
    p.lineTo(574.56, 402.8)
    p.lineTo(574.33, 401.04)
    p.lineTo(573.65, 399.4)
    p.lineTo(572.57, 397.99)
    p.lineTo(571.16, 396.91)
    p.lineTo(569.52, 396.23)
    p.lineTo(567.76, 396.0)
    p.lineTo(541.24, 396.0)
    p.close()
    p.moveTo(548.04, 401.78)
    p.lineTo(565.38, 401.78)
    p.lineTo(566.42, 401.99)
    p.lineTo(567.3, 402.58)
    p.lineTo(567.89, 403.46)
    p.lineTo(568.1, 404.5)
    p.lineTo(568.1, 407.9)
    p.lineTo(567.89, 408.94)
    p.lineTo(567.3, 409.82)
    p.lineTo(566.42, 410.41)
    p.lineTo(565.38, 410.62)
    p.lineTo(548.04, 410.62)
    p.close()
    return p
}

private func tbBuildGearCutout_13() -> DashPath {
    let p = DashPath()
    p.moveTo(584.24, 388.0)
    p.lineTo(586.31, 388.27)
    p.lineTo(588.24, 389.07)
    p.lineTo(589.9, 390.34)
    p.lineTo(591.17, 392.0)
    p.lineTo(591.97, 393.93)
    p.lineTo(592.24, 396.0)
    p.lineTo(592.24, 430.0)
    p.lineTo(591.97, 432.07)
    p.lineTo(591.17, 434.0)
    p.lineTo(589.9, 435.66)
    p.lineTo(588.24, 436.93)
    p.lineTo(586.31, 437.73)
    p.lineTo(584.24, 438.0)
    p.lineTo(532.24, 438.0)
    p.lineTo(530.17, 437.73)
    p.lineTo(528.24, 436.93)
    p.lineTo(526.58, 435.66)
    p.lineTo(525.31, 434.0)
    p.lineTo(524.51, 432.07)
    p.lineTo(524.24, 430.0)
    p.lineTo(524.24, 396.0)
    p.lineTo(524.51, 393.93)
    p.lineTo(525.31, 392.0)
    p.lineTo(526.58, 390.34)
    p.lineTo(528.24, 389.07)
    p.lineTo(530.17, 388.27)
    p.lineTo(532.24, 388.0)
    p.close()
    p.moveTo(544.64, 416.06)
    p.lineTo(571.84, 416.06)
    p.lineTo(571.84, 409.94)
    p.lineTo(544.64, 409.94)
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

// MARK: - Precomputed Monochrome LCD Weather Icons (Right Pocket cx=529, cy=204)

private func tbBuildWxCloudFgDay() -> DashPath {
    let p = DashPath()
    p.moveTo(499.41, 218.63)
    p.lineTo(498.96, 216.94)
    p.lineTo(499.2, 214.9)
    p.lineTo(500.19, 213.02)
    p.lineTo(501.74, 211.48)
    p.lineTo(503.61, 210.25)
    p.lineTo(505.73, 209.53)
    p.lineTo(507.92, 209.28)
    p.lineTo(509.75, 209.32)
    p.lineTo(511.12, 206.12)
    p.lineTo(513.18, 203.32)
    p.lineTo(515.81, 201.05)
    p.lineTo(518.91, 199.44)
    p.lineTo(522.28, 198.56)
    p.lineTo(525.77, 198.47)
    p.lineTo(529.18, 199.16)
    p.lineTo(532.35, 200.6)
    p.lineTo(535.1, 202.73)
    p.lineTo(537.29, 205.43)
    p.lineTo(538.82, 208.56)
    p.lineTo(540.64, 208.15)
    p.lineTo(542.52, 208.22)
    p.lineTo(544.33, 208.78)
    p.lineTo(545.96, 209.77)
    p.lineTo(547.29, 211.13)
    p.lineTo(548.26, 212.77)
    p.lineTo(548.78, 214.6)
    p.lineTo(548.82, 216.49)
    p.lineTo(548.38, 218.33)
    p.lineTo(547.5, 220.01)
    p.lineTo(546.22, 221.42)
    p.lineTo(544.63, 222.46)
    p.lineTo(542.84, 223.06)
    p.lineTo(540.95, 223.2)
    p.lineTo(507.68, 223.24)
    p.lineTo(505.56, 223.11)
    p.lineTo(503.48, 222.53)
    p.lineTo(501.66, 221.5)
    p.lineTo(500.27, 220.17)
    p.close()
    return p
}

private func tbBuildWxCloudHaloDayClip() -> DashPath {
    let p = DashPath()
    p.moveTo(475.0, 150.0)
    p.lineTo(583.0, 150.0)
    p.lineTo(583.0, 258.0)
    p.lineTo(475.0, 258.0)
    p.close()
    p.moveTo(496.12, 218.46)
    p.lineTo(495.88, 215.99)
    p.lineTo(496.43, 213.39)
    p.lineTo(497.83, 211.0)
    p.lineTo(499.92, 208.98)
    p.lineTo(502.45, 207.48)
    p.lineTo(505.29, 206.55)
    p.lineTo(507.51, 206.28)
    p.lineTo(509.12, 203.13)
    p.lineTo(511.48, 200.26)
    p.lineTo(514.45, 197.97)
    p.lineTo(517.94, 196.33)
    p.lineTo(521.7, 195.44)
    p.lineTo(525.64, 195.3)
    p.lineTo(529.54, 195.95)
    p.lineTo(533.16, 197.42)
    p.lineTo(536.38, 199.68)
    p.lineTo(538.98, 202.62)
    p.lineTo(540.51, 204.98)
    p.lineTo(542.84, 205.08)
    p.lineTo(545.27, 205.77)
    p.lineTo(547.49, 207.07)
    p.lineTo(549.3, 208.88)
    p.lineTo(550.67, 211.14)
    p.lineTo(551.49, 213.7)
    p.lineTo(551.7, 216.37)
    p.lineTo(551.29, 219.04)
    p.lineTo(550.19, 221.5)
    p.lineTo(548.48, 223.55)
    p.lineTo(546.23, 225.09)
    p.lineTo(543.59, 226.01)
    p.lineTo(540.92, 226.36)
    p.lineTo(507.61, 226.39)
    p.lineTo(504.74, 226.18)
    p.lineTo(502.07, 225.33)
    p.lineTo(499.71, 223.86)
    p.lineTo(497.8, 221.84)
    p.lineTo(496.6, 219.89)
    p.close()
    return p
}

private func tbBuildWxCloudFgOvercast() -> DashPath {
    let p = DashPath()
    p.moveTo(497.34, 217.24)
    p.lineTo(496.87, 215.5)
    p.lineTo(497.12, 213.42)
    p.lineTo(498.13, 211.5)
    p.lineTo(499.71, 209.92)
    p.lineTo(501.63, 208.66)
    p.lineTo(503.8, 207.93)
    p.lineTo(506.03, 207.67)
    p.lineTo(507.91, 207.71)
    p.lineTo(509.31, 204.45)
    p.lineTo(511.41, 201.58)
    p.lineTo(514.1, 199.26)
    p.lineTo(517.26, 197.62)
    p.lineTo(520.71, 196.72)
    p.lineTo(524.28, 196.62)
    p.lineTo(527.77, 197.33)
    p.lineTo(531.0, 198.8)
    p.lineTo(533.81, 200.98)
    p.lineTo(536.06, 203.73)
    p.lineTo(537.62, 206.94)
    p.lineTo(539.48, 206.52)
    p.lineTo(541.4, 206.59)
    p.lineTo(543.25, 207.16)
    p.lineTo(544.92, 208.17)
    p.lineTo(546.28, 209.57)
    p.lineTo(547.27, 211.24)
    p.lineTo(547.8, 213.11)
    p.lineTo(547.84, 215.05)
    p.lineTo(547.39, 216.93)
    p.lineTo(546.49, 218.65)
    p.lineTo(545.18, 220.08)
    p.lineTo(543.56, 221.14)
    p.lineTo(541.73, 221.76)
    p.lineTo(539.8, 221.9)
    p.lineTo(505.79, 221.95)
    p.lineTo(503.62, 221.81)
    p.lineTo(501.49, 221.21)
    p.lineTo(499.64, 220.17)
    p.lineTo(498.21, 218.81)
    p.close()
    return p
}

private func tbBuildWxCloudHaloOvercastClip() -> DashPath {
    let p = DashPath()
    p.moveTo(475.0, 150.0)
    p.lineTo(583.0, 150.0)
    p.lineTo(583.0, 258.0)
    p.lineTo(475.0, 258.0)
    p.close()
    p.moveTo(493.97, 217.05)
    p.lineTo(493.73, 214.54)
    p.lineTo(494.29, 211.88)
    p.lineTo(495.72, 209.43)
    p.lineTo(497.85, 207.37)
    p.lineTo(500.44, 205.83)
    p.lineTo(503.34, 204.89)
    p.lineTo(505.61, 204.61)
    p.lineTo(507.26, 201.39)
    p.lineTo(509.67, 198.46)
    p.lineTo(512.71, 196.11)
    p.lineTo(516.28, 194.43)
    p.lineTo(520.12, 193.53)
    p.lineTo(524.14, 193.39)
    p.lineTo(528.13, 194.05)
    p.lineTo(531.83, 195.55)
    p.lineTo(535.12, 197.86)
    p.lineTo(537.78, 200.87)
    p.lineTo(539.35, 203.28)
    p.lineTo(541.73, 203.38)
    p.lineTo(544.21, 204.08)
    p.lineTo(546.48, 205.41)
    p.lineTo(548.34, 207.26)
    p.lineTo(549.73, 209.57)
    p.lineTo(550.57, 212.19)
    p.lineTo(550.78, 214.92)
    p.lineTo(550.36, 217.65)
    p.lineTo(549.24, 220.17)
    p.lineTo(547.5, 222.26)
    p.lineTo(545.19, 223.84)
    p.lineTo(542.5, 224.78)
    p.lineTo(539.77, 225.13)
    p.lineTo(505.72, 225.16)
    p.lineTo(502.78, 224.95)
    p.lineTo(500.06, 224.08)
    p.lineTo(497.64, 222.58)
    p.lineTo(495.69, 220.51)
    p.lineTo(494.46, 218.52)
    p.close()
    return p
}

private func tbBuildWxCloudBackOvercast() -> DashPath {
    let p = DashPath()
    p.moveTo(514.15, 203.46)
    p.lineTo(513.76, 201.99)
    p.lineTo(513.97, 200.22)
    p.lineTo(514.83, 198.59)
    p.lineTo(516.16, 197.26)
    p.lineTo(517.79, 196.19)
    p.lineTo(519.63, 195.57)
    p.lineTo(521.52, 195.35)
    p.lineTo(523.11, 195.38)
    p.lineTo(524.3, 192.62)
    p.lineTo(526.08, 190.19)
    p.lineTo(528.36, 188.22)
    p.lineTo(531.04, 186.82)
    p.lineTo(533.97, 186.07)
    p.lineTo(536.99, 185.98)
    p.lineTo(539.95, 186.58)
    p.lineTo(542.69, 187.83)
    p.lineTo(545.08, 189.68)
    p.lineTo(546.98, 192.01)
    p.lineTo(548.31, 194.73)
    p.lineTo(549.88, 194.37)
    p.lineTo(551.51, 194.44)
    p.lineTo(553.08, 194.92)
    p.lineTo(554.49, 195.78)
    p.lineTo(555.65, 196.95)
    p.lineTo(556.48, 198.38)
    p.lineTo(556.93, 199.96)
    p.lineTo(556.97, 201.6)
    p.lineTo(556.59, 203.2)
    p.lineTo(555.82, 204.66)
    p.lineTo(554.71, 205.87)
    p.lineTo(553.34, 206.77)
    p.lineTo(551.79, 207.29)
    p.lineTo(550.15, 207.41)
    p.lineTo(521.32, 207.45)
    p.lineTo(519.48, 207.33)
    p.lineTo(517.67, 206.83)
    p.lineTo(516.1, 205.94)
    p.lineTo(514.89, 204.79)
    p.close()
    return p
}

private func tbBuildWxCloudRain() -> DashPath {
    let p = DashPath()
    p.moveTo(501.75, 202.4)
    p.lineTo(501.26, 200.56)
    p.lineTo(501.52, 198.34)
    p.lineTo(502.6, 196.29)
    p.lineTo(504.28, 194.61)
    p.lineTo(506.32, 193.27)
    p.lineTo(508.63, 192.49)
    p.lineTo(511.01, 192.21)
    p.lineTo(513.01, 192.26)
    p.lineTo(514.5, 188.78)
    p.lineTo(516.74, 185.73)
    p.lineTo(519.61, 183.25)
    p.lineTo(522.97, 181.5)
    p.lineTo(526.65, 180.55)
    p.lineTo(530.44, 180.45)
    p.lineTo(534.16, 181.2)
    p.lineTo(537.61, 182.77)
    p.lineTo(540.6, 185.09)
    p.lineTo(542.99, 188.02)
    p.lineTo(544.66, 191.43)
    p.lineTo(546.64, 190.99)
    p.lineTo(548.69, 191.07)
    p.lineTo(550.66, 191.67)
    p.lineTo(552.43, 192.75)
    p.lineTo(553.88, 194.23)
    p.lineTo(554.93, 196.02)
    p.lineTo(555.5, 198.01)
    p.lineTo(555.54, 200.07)
    p.lineTo(555.07, 202.08)
    p.lineTo(554.11, 203.91)
    p.lineTo(552.71, 205.43)
    p.lineTo(550.99, 206.57)
    p.lineTo(549.04, 207.22)
    p.lineTo(546.98, 207.37)
    p.lineTo(510.75, 207.42)
    p.lineTo(508.44, 207.27)
    p.lineTo(506.17, 206.64)
    p.lineTo(504.2, 205.52)
    p.lineTo(502.68, 204.08)
    p.close()
    return p
}

private func tbBuildWxCloudThunder() -> DashPath {
    let p = DashPath()
    p.moveTo(501.75, 200.88)
    p.lineTo(501.26, 199.04)
    p.lineTo(501.52, 196.82)
    p.lineTo(502.6, 194.77)
    p.lineTo(504.28, 193.09)
    p.lineTo(506.32, 191.75)
    p.lineTo(508.63, 190.97)
    p.lineTo(511.01, 190.69)
    p.lineTo(513.01, 190.74)
    p.lineTo(514.5, 187.26)
    p.lineTo(516.74, 184.21)
    p.lineTo(519.61, 181.73)
    p.lineTo(522.97, 179.98)
    p.lineTo(526.65, 179.03)
    p.lineTo(530.44, 178.93)
    p.lineTo(534.16, 179.68)
    p.lineTo(537.61, 181.25)
    p.lineTo(540.6, 183.57)
    p.lineTo(542.99, 186.5)
    p.lineTo(544.66, 189.91)
    p.lineTo(546.64, 189.47)
    p.lineTo(548.69, 189.55)
    p.lineTo(550.66, 190.15)
    p.lineTo(552.43, 191.23)
    p.lineTo(553.88, 192.71)
    p.lineTo(554.93, 194.5)
    p.lineTo(555.5, 196.49)
    p.lineTo(555.54, 198.55)
    p.lineTo(555.07, 200.56)
    p.lineTo(554.11, 202.39)
    p.lineTo(552.71, 203.91)
    p.lineTo(550.99, 205.05)
    p.lineTo(549.04, 205.7)
    p.lineTo(546.98, 205.85)
    p.lineTo(510.75, 205.9)
    p.lineTo(508.44, 205.75)
    p.lineTo(506.17, 205.12)
    p.lineTo(504.2, 204.0)
    p.lineTo(502.68, 202.56)
    p.close()
    return p
}

private func tbBuildWxCloudSnow() -> DashPath {
    let p = DashPath()
    p.moveTo(501.75, 201.64)
    p.lineTo(501.26, 199.8)
    p.lineTo(501.52, 197.58)
    p.lineTo(502.6, 195.53)
    p.lineTo(504.28, 193.85)
    p.lineTo(506.32, 192.51)
    p.lineTo(508.63, 191.73)
    p.lineTo(511.01, 191.45)
    p.lineTo(513.01, 191.5)
    p.lineTo(514.5, 188.02)
    p.lineTo(516.74, 184.97)
    p.lineTo(519.61, 182.49)
    p.lineTo(522.97, 180.74)
    p.lineTo(526.65, 179.79)
    p.lineTo(530.44, 179.69)
    p.lineTo(534.16, 180.44)
    p.lineTo(537.61, 182.01)
    p.lineTo(540.6, 184.33)
    p.lineTo(542.99, 187.26)
    p.lineTo(544.66, 190.67)
    p.lineTo(546.64, 190.23)
    p.lineTo(548.69, 190.31)
    p.lineTo(550.66, 190.91)
    p.lineTo(552.43, 191.99)
    p.lineTo(553.88, 193.47)
    p.lineTo(554.93, 195.26)
    p.lineTo(555.5, 197.25)
    p.lineTo(555.54, 199.31)
    p.lineTo(555.07, 201.32)
    p.lineTo(554.11, 203.15)
    p.lineTo(552.71, 204.67)
    p.lineTo(550.99, 205.81)
    p.lineTo(549.04, 206.46)
    p.lineTo(546.98, 206.61)
    p.lineTo(510.75, 206.66)
    p.lineTo(508.44, 206.51)
    p.lineTo(506.17, 205.88)
    p.lineTo(504.2, 204.76)
    p.lineTo(502.68, 203.32)
    p.close()
    return p
}

private func tbBuildWxCloudFog() -> DashPath {
    let p = DashPath()
    p.moveTo(502.86, 200.64)
    p.lineTo(502.39, 198.87)
    p.lineTo(502.64, 196.74)
    p.lineTo(503.67, 194.77)
    p.lineTo(505.29, 193.17)
    p.lineTo(507.25, 191.88)
    p.lineTo(509.46, 191.13)
    p.lineTo(511.75, 190.87)
    p.lineTo(513.66, 190.91)
    p.lineTo(515.09, 187.57)
    p.lineTo(517.24, 184.64)
    p.lineTo(519.99, 182.27)
    p.lineTo(523.22, 180.59)
    p.lineTo(526.74, 179.68)
    p.lineTo(530.39, 179.58)
    p.lineTo(533.95, 180.3)
    p.lineTo(537.26, 181.81)
    p.lineTo(540.13, 184.03)
    p.lineTo(542.42, 186.84)
    p.lineTo(544.02, 190.11)
    p.lineTo(545.92, 189.69)
    p.lineTo(547.88, 189.76)
    p.lineTo(549.77, 190.34)
    p.lineTo(551.48, 191.38)
    p.lineTo(552.87, 192.8)
    p.lineTo(553.88, 194.52)
    p.lineTo(554.42, 196.42)
    p.lineTo(554.46, 198.4)
    p.lineTo(554.0, 200.32)
    p.lineTo(553.08, 202.08)
    p.lineTo(551.75, 203.55)
    p.lineTo(550.09, 204.63)
    p.lineTo(548.22, 205.26)
    p.lineTo(546.25, 205.4)
    p.lineTo(511.5, 205.45)
    p.lineTo(509.28, 205.31)
    p.lineTo(507.1, 204.7)
    p.lineTo(505.21, 203.63)
    p.lineTo(503.75, 202.25)
    p.close()
    return p
}

private func tbBuildWxSunCoreMain() -> DashPath {
    let p = DashPath()
    p.moveTo(543.06, 204.0)
    p.lineTo(542.37, 208.34)
    p.lineTo(540.37, 212.26)
    p.lineTo(537.26, 215.37)
    p.lineTo(533.34, 217.37)
    p.lineTo(529.0, 218.06)
    p.lineTo(524.66, 217.37)
    p.lineTo(520.74, 215.37)
    p.lineTo(517.63, 212.26)
    p.lineTo(515.63, 208.34)
    p.lineTo(514.94, 204.0)
    p.lineTo(515.63, 199.66)
    p.lineTo(517.63, 195.74)
    p.lineTo(520.74, 192.63)
    p.lineTo(524.66, 190.63)
    p.lineTo(529.0, 189.94)
    p.lineTo(533.34, 190.63)
    p.lineTo(537.26, 192.63)
    p.lineTo(540.37, 195.74)
    p.lineTo(542.37, 199.66)
    p.close()
    return p
}

private func tbBuildWxSunCorePeek() -> DashPath {
    let p = DashPath()
    p.moveTo(550.66, 193.36)
    p.lineTo(550.12, 196.77)
    p.lineTo(548.56, 199.84)
    p.lineTo(546.12, 202.28)
    p.lineTo(543.05, 203.84)
    p.lineTo(539.64, 204.38)
    p.lineTo(536.23, 203.84)
    p.lineTo(533.16, 202.28)
    p.lineTo(530.72, 199.84)
    p.lineTo(529.16, 196.77)
    p.lineTo(528.62, 193.36)
    p.lineTo(529.16, 189.95)
    p.lineTo(530.72, 186.88)
    p.lineTo(533.16, 184.44)
    p.lineTo(536.23, 182.88)
    p.lineTo(539.64, 182.34)
    p.lineTo(543.05, 182.88)
    p.lineTo(546.12, 184.44)
    p.lineTo(548.56, 186.88)
    p.lineTo(550.12, 189.95)
    p.close()
    return p
}

private func tbBuildWxCrescentNight() -> DashPath {
    let p = DashPath()
    p.moveTo(545.74, 220.94)
    p.lineTo(542.66, 224.23)
    p.lineTo(539.05, 226.91)
    p.lineTo(535.01, 228.91)
    p.lineTo(530.68, 230.15)
    p.lineTo(526.2, 230.6)
    p.lineTo(521.71, 230.24)
    p.lineTo(517.36, 229.08)
    p.lineTo(513.29, 227.16)
    p.lineTo(509.62, 224.55)
    p.lineTo(506.48, 221.32)
    p.lineTo(503.97, 217.58)
    p.lineTo(502.17, 213.45)
    p.lineTo(501.13, 209.07)
    p.lineTo(500.9, 204.57)
    p.lineTo(501.47, 200.1)
    p.lineTo(502.84, 195.81)
    p.lineTo(504.94, 191.83)
    p.lineTo(507.73, 188.29)
    p.lineTo(511.11, 185.31)
    p.lineTo(514.96, 182.98)
    p.lineTo(519.17, 181.38)
    p.lineTo(523.6, 180.55)
    p.lineTo(528.1, 180.53)
    p.lineTo(532.53, 181.32)
    p.lineTo(529.08, 182.29)
    p.lineTo(525.85, 183.83)
    p.lineTo(522.92, 185.9)
    p.lineTo(520.39, 188.43)
    p.lineTo(518.32, 191.36)
    p.lineTo(516.77, 194.59)
    p.lineTo(515.8, 198.04)
    p.lineTo(515.43, 201.61)
    p.lineTo(515.67, 205.19)
    p.lineTo(516.51, 208.67)
    p.lineTo(517.93, 211.96)
    p.lineTo(519.88, 214.97)
    p.lineTo(522.32, 217.59)
    p.lineTo(525.17, 219.77)
    p.lineTo(528.34, 221.44)
    p.lineTo(531.75, 222.54)
    p.lineTo(535.3, 223.04)
    p.lineTo(538.88, 222.94)
    p.lineTo(542.4, 222.23)
    p.close()
    p.moveTo(544.52, 194.99)
    p.lineTo(539.95, 196.43)
    p.lineTo(538.5, 201.01)
    p.lineTo(537.05, 196.43)
    p.lineTo(532.48, 194.99)
    p.lineTo(537.05, 193.54)
    p.lineTo(538.5, 188.97)
    p.lineTo(539.95, 193.54)
    p.close()
    p.moveTo(551.54, 206.02)
    p.lineTo(548.49, 206.99)
    p.lineTo(547.53, 210.03)
    p.lineTo(546.56, 206.99)
    p.lineTo(543.52, 206.02)
    p.lineTo(546.56, 205.06)
    p.lineTo(547.53, 202.01)
    p.lineTo(548.49, 205.06)
    p.close()
    return p
}

private func tbBuildWxCrescentCloudy() -> DashPath {
    let p = DashPath()
    p.moveTo(553.75, 203.17)
    p.lineTo(551.79, 205.26)
    p.lineTo(549.49, 206.97)
    p.lineTo(546.92, 208.24)
    p.lineTo(544.17, 209.03)
    p.lineTo(541.31, 209.32)
    p.lineTo(538.46, 209.09)
    p.lineTo(535.69, 208.35)
    p.lineTo(533.09, 207.13)
    p.lineTo(530.76, 205.47)
    p.lineTo(528.76, 203.41)
    p.lineTo(527.17, 201.03)
    p.lineTo(526.02, 198.41)
    p.lineTo(525.36, 195.62)
    p.lineTo(525.21, 192.76)
    p.lineTo(525.58, 189.91)
    p.lineTo(526.44, 187.18)
    p.lineTo(527.79, 184.65)
    p.lineTo(529.56, 182.4)
    p.lineTo(531.71, 180.5)
    p.lineTo(534.16, 179.02)
    p.lineTo(536.84, 178.0)
    p.lineTo(539.66, 177.47)
    p.lineTo(542.52, 177.46)
    p.lineTo(545.34, 177.96)
    p.lineTo(543.15, 178.58)
    p.lineTo(541.09, 179.56)
    p.lineTo(539.23, 180.87)
    p.lineTo(537.61, 182.49)
    p.lineTo(536.3, 184.35)
    p.lineTo(535.31, 186.41)
    p.lineTo(534.7, 188.6)
    p.lineTo(534.46, 190.87)
    p.lineTo(534.61, 193.15)
    p.lineTo(535.14, 195.37)
    p.lineTo(536.05, 197.46)
    p.lineTo(537.29, 199.37)
    p.lineTo(538.84, 201.04)
    p.lineTo(540.66, 202.43)
    p.lineTo(542.68, 203.49)
    p.lineTo(544.85, 204.19)
    p.lineTo(547.1, 204.51)
    p.lineTo(549.38, 204.45)
    p.lineTo(551.62, 203.99)
    p.close()
    return p
}

private func tbBuildWxBolt() -> DashPath {
    let p = DashPath()
    p.moveTo(528.24, 211.6)
    p.lineTo(538.88, 211.6)
    p.lineTo(532.04, 221.48)
    p.lineTo(540.4, 221.48)
    p.lineTo(524.44, 236.68)
    p.lineTo(528.24, 224.52)
    p.lineTo(520.64, 224.52)
    p.close()
    return p
}

private func tbDrawWxSunRaysMain(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 550.28, y1: 204.0, x2: 559.02, y2: 204.0, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 544.05, y1: 219.05, x2: 550.23, y2: 225.23, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 529.0, y1: 225.28, x2: 529.0, y2: 234.02, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 513.95, y1: 219.05, x2: 507.77, y2: 225.23, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 507.72, y1: 204.0, x2: 498.98, y2: 204.0, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 513.95, y1: 188.95, x2: 507.77, y2: 182.77, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 529.0, y1: 182.72, x2: 529.0, y2: 173.98, color: color, width: 5.47, cap: DashLineCap.round)
    canvas.drawLine(x1: 544.05, y1: 188.95, x2: 550.23, y2: 182.77, color: color, width: 5.47, cap: DashLineCap.round)
}

private func tbDrawWxSunRaysPeek(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 527.82, y1: 181.54, x2: 523.52, y2: 177.24, color: color, width: 4.41, cap: DashLineCap.round)
    canvas.drawLine(x1: 539.64, y1: 176.64, x2: 539.64, y2: 170.56, color: color, width: 4.41, cap: DashLineCap.round)
    canvas.drawLine(x1: 551.46, y1: 181.54, x2: 555.76, y2: 177.24, color: color, width: 4.41, cap: DashLineCap.round)
    canvas.drawLine(x1: 556.36, y1: 193.36, x2: 562.44, y2: 193.36, color: color, width: 4.41, cap: DashLineCap.round)
    canvas.drawLine(x1: 551.46, y1: 205.18, x2: 555.76, y2: 209.48, color: color, width: 4.41, cap: DashLineCap.round)
}

private func tbDrawWxRainLines(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 515.32, y1: 216.92, x2: 510.0, y2: 230.6, color: color, width: 4.94, cap: DashLineCap.round)
    canvas.drawLine(x1: 530.52, y1: 216.92, x2: 525.2, y2: 230.6, color: color, width: 4.94, cap: DashLineCap.round)
    canvas.drawLine(x1: 545.72, y1: 216.92, x2: 540.4, y2: 230.6, color: color, width: 4.94, cap: DashLineCap.round)
}

private func tbDrawWxThunderLines(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 511.52, y1: 216.16, x2: 506.96, y2: 227.56, color: color, width: 4.56, cap: DashLineCap.round)
    canvas.drawLine(x1: 549.52, y1: 216.16, x2: 544.96, y2: 227.56, color: color, width: 4.56, cap: DashLineCap.round)
}

private func tbDrawWxSnowLines(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 505.82, y1: 222.24, x2: 518.74, y2: 222.24, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 509.05, y1: 216.65, x2: 515.51, y2: 227.83, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 515.51, y1: 216.65, x2: 509.05, y2: 227.83, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 522.54, y1: 228.32, x2: 535.46, y2: 228.32, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 525.77, y1: 222.73, x2: 532.23, y2: 233.91, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 532.23, y1: 222.73, x2: 525.77, y2: 233.91, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 539.26, y1: 222.24, x2: 552.18, y2: 222.24, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 542.49, y1: 216.65, x2: 548.95, y2: 227.83, color: color, width: 3.04, cap: DashLineCap.round)
    canvas.drawLine(x1: 548.95, y1: 216.65, x2: 542.49, y2: 227.83, color: color, width: 3.04, cap: DashLineCap.round)
}

private func tbDrawWxFogLines(_ canvas: DashCanvas, _ color: DashColor) {
    canvas.drawLine(x1: 504.68, y1: 216.92, x2: 553.32, y2: 216.92, color: color, width: 5.17, cap: DashLineCap.round)
    canvas.drawLine(x1: 510.76, y1: 228.32, x2: 547.24, y2: 228.32, color: color, width: 5.17, cap: DashLineCap.round)
}

// MARK: - Precomputed Simple Monochrome LCD Navigation Icons (Left Pocket cx=114, cy=186)

private func tbBuildNavFill_0() -> DashPath {
    let p = DashPath()
    p.moveTo(114.0, 159.12)
    p.lineTo(128.72, 177.68)
    p.lineTo(99.28, 177.68)
    p.close()
    return p
}

private func tbBuildNavStrokes_0() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(114.0, 210.32)
    s0.lineTo(114.0, 174.48)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_1() -> DashPath {
    let p = DashPath()
    p.moveTo(88.4, 178.32)
    p.lineTo(106.32, 163.92)
    p.lineTo(106.32, 192.72)
    p.close()
    return p
}

private func tbBuildNavStrokes_1() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(125.52, 210.32)
    s0.lineTo(125.52, 188.56)
    s0.lineTo(125.17, 185.91)
    s0.lineTo(124.15, 183.44)
    s0.lineTo(122.52, 181.32)
    s0.lineTo(120.4, 179.69)
    s0.lineTo(117.93, 178.67)
    s0.lineTo(115.28, 178.32)
    s0.lineTo(103.76, 178.32)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_2() -> DashPath {
    let p = DashPath()
    p.moveTo(121.68, 192.72)
    p.lineTo(121.68, 163.92)
    p.lineTo(139.6, 178.32)
    p.close()
    return p
}

private func tbBuildNavStrokes_2() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(102.48, 210.32)
    s0.lineTo(102.48, 188.56)
    s0.lineTo(102.83, 185.91)
    s0.lineTo(103.85, 183.44)
    s0.lineTo(105.48, 181.32)
    s0.lineTo(107.6, 179.69)
    s0.lineTo(110.07, 178.67)
    s0.lineTo(112.72, 178.32)
    s0.lineTo(124.24, 178.32)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_3() -> DashPath {
    let p = DashPath()
    p.moveTo(92.24, 160.4)
    p.lineTo(114.98, 161.93)
    p.lineTo(96.14, 182.85)
    p.close()
    return p
}

private func tbBuildNavStrokes_3() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(122.96, 210.32)
    s0.lineTo(122.96, 187.28)
    s0.lineTo(102.48, 169.36)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_4() -> DashPath {
    let p = DashPath()
    p.moveTo(131.86, 182.85)
    p.lineTo(113.02, 161.93)
    p.lineTo(135.76, 160.4)
    p.close()
    return p
}

private func tbBuildNavStrokes_4() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(105.04, 210.32)
    s0.lineTo(105.04, 187.28)
    s0.lineTo(125.52, 169.36)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_5() -> DashPath {
    let p = DashPath()
    p.moveTo(90.96, 205.2)
    p.lineTo(93.67, 182.57)
    p.lineTo(113.59, 202.49)
    p.close()
    return p
}

private func tbBuildNavStrokes_5() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(128.08, 210.32)
    s0.lineTo(128.08, 169.36)
    s0.lineTo(101.84, 194.96)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_6() -> DashPath {
    let p = DashPath()
    p.moveTo(114.41, 202.49)
    p.lineTo(134.33, 182.57)
    p.lineTo(137.04, 205.2)
    p.close()
    return p
}

private func tbBuildNavStrokes_6() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(99.92, 210.32)
    s0.lineTo(99.92, 169.36)
    s0.lineTo(126.16, 194.96)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_7() -> DashPath {
    let p = DashPath()
    p.moveTo(101.2, 210.32)
    p.lineTo(87.44, 193.04)
    p.lineTo(114.96, 193.04)
    p.close()
    return p
}

private func tbBuildNavStrokes_7() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(126.8, 210.32)
    s0.lineTo(126.8, 177.04)
    s0.lineTo(126.36, 173.72)
    s0.lineTo(125.08, 170.64)
    s0.lineTo(123.05, 167.99)
    s0.lineTo(120.4, 165.96)
    s0.lineTo(117.32, 164.68)
    s0.lineTo(114.0, 164.24)
    s0.lineTo(110.68, 164.68)
    s0.lineTo(107.6, 165.96)
    s0.lineTo(104.95, 167.99)
    s0.lineTo(102.92, 170.64)
    s0.lineTo(101.64, 173.72)
    s0.lineTo(101.2, 177.04)
    s0.lineTo(101.2, 194.96)
    arr.append(s0)
    return arr
}

private func tbBuildNavFill_8() -> DashPath {
    let p = DashPath()
    p.moveTo(138.32, 161.68)
    p.lineTo(136.05, 181.14)
    p.lineTo(118.86, 163.95)
    p.close()
    return p
}

private func tbBuildNavStrokes_8() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(111.44, 211.6)
    s0.lineTo(111.44, 199.44)
    arr.append(s0)
    let s1 = DashPath()
    s1.moveTo(122.32, 188.56)
    s1.lineTo(121.79, 191.92)
    s1.lineTo(120.24, 194.95)
    s1.lineTo(117.83, 197.36)
    s1.lineTo(114.8, 198.91)
    s1.lineTo(111.44, 199.44)
    s1.lineTo(108.08, 198.91)
    s1.lineTo(105.05, 197.36)
    s1.lineTo(102.64, 194.95)
    s1.lineTo(101.09, 191.92)
    s1.lineTo(100.56, 188.56)
    s1.lineTo(101.09, 185.2)
    s1.lineTo(102.64, 182.17)
    s1.lineTo(105.05, 179.76)
    s1.lineTo(108.08, 178.21)
    s1.lineTo(111.44, 177.68)
    s1.lineTo(114.8, 178.21)
    s1.lineTo(117.83, 179.76)
    s1.lineTo(120.24, 182.17)
    s1.lineTo(121.79, 185.2)
    arr.append(s1)
    let s2 = DashPath()
    s2.moveTo(119.12, 180.88)
    s2.lineTo(129.36, 170.64)
    arr.append(s2)
    return arr
}

private func tbBuildNavFill_9() -> DashPath {
    let p = DashPath()
    p.moveTo(122.0, 186.0)
    p.lineTo(121.39, 189.06)
    p.lineTo(119.66, 191.66)
    p.lineTo(117.06, 193.39)
    p.lineTo(114.0, 194.0)
    p.lineTo(110.94, 193.39)
    p.lineTo(108.34, 191.66)
    p.lineTo(106.61, 189.06)
    p.lineTo(106.0, 186.0)
    p.lineTo(106.61, 182.94)
    p.lineTo(108.34, 180.34)
    p.lineTo(110.94, 178.61)
    p.lineTo(114.0, 178.0)
    p.lineTo(117.06, 178.61)
    p.lineTo(119.66, 180.34)
    p.lineTo(121.39, 182.94)
    p.close()
    return p
}

private func tbBuildNavStrokes_9() -> [DashPath] {
    var arr: [DashPath] = []
    let s0 = DashPath()
    s0.moveTo(131.92, 186.0)
    s0.lineTo(131.31, 190.64)
    s0.lineTo(129.52, 194.96)
    s0.lineTo(126.67, 198.67)
    s0.lineTo(122.96, 201.52)
    s0.lineTo(118.64, 203.31)
    s0.lineTo(114.0, 203.92)
    s0.lineTo(109.36, 203.31)
    s0.lineTo(105.04, 201.52)
    s0.lineTo(101.33, 198.67)
    s0.lineTo(98.48, 194.96)
    s0.lineTo(96.69, 190.64)
    s0.lineTo(96.08, 186.0)
    s0.lineTo(96.69, 181.36)
    s0.lineTo(98.48, 177.04)
    s0.lineTo(101.33, 173.33)
    s0.lineTo(105.04, 170.48)
    s0.lineTo(109.36, 168.69)
    s0.lineTo(114.0, 168.08)
    s0.lineTo(118.64, 168.69)
    s0.lineTo(122.96, 170.48)
    s0.lineTo(126.67, 173.33)
    s0.lineTo(129.52, 177.04)
    s0.lineTo(131.31, 181.36)
    arr.append(s0)
    let s1 = DashPath()
    s1.moveTo(114.0, 159.12)
    s1.lineTo(114.0, 166.8)
    arr.append(s1)
    let s2 = DashPath()
    s2.moveTo(114.0, 205.2)
    s2.lineTo(114.0, 212.88)
    arr.append(s2)
    let s3 = DashPath()
    s3.moveTo(87.12, 186.0)
    s3.lineTo(94.8, 186.0)
    arr.append(s3)
    let s4 = DashPath()
    s4.moveTo(133.2, 186.0)
    s4.lineTo(140.88, 186.0)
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
        let dx = 179.0 + toDouble(d) * 156.75
        for s in 0..<7 {
            let seg = tbMainSegPath(s, dx, 106.0, 128.25, 228.0)
            a.speed2Segs.append(seg)
            a.ghostSpeed2Fill.addPath(seg)
        }
    }
    // Speed 3-digit (H=164, flush y=334, for >= 100 km/h)
    for d in 0..<3 {
        let dx = 171.12 + toDouble(d) * 104.25
        for s in 0..<7 {
            let seg = tbMainSegPath(s, dx, 170.0, 92.25, 164.0)
            a.speed3Segs.append(seg)
            a.ghostSpeed3Fill.addPath(seg)
        }
    }

    // Right Wing Row 1: 5-Slot Range (018.6, H=54, y=280..334)
    for d in 0..<5 {
        let dx = 646.06 + toDouble(d) * 39.38
        for s in 0..<7 {
            let seg = tbMainSegPath(s, dx, 280.0, 30.38, 54.0)
            a.rangeSegs.append(seg)
            a.ghostMainFill.addPath(seg)
        }
    }

    // Right Wing Row 2: 5-Slot Time (HH:MM, H=54, y=344..398)
    for d in 0..<5 {
        let dx = 646.06 + toDouble(d) * 39.38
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
        let dx = 50.76 + toDouble(d) * 60.94
        for s in 0..<7 {
            let seg = tbWideSegPath(s, dx, 390.0, 52.44, 46.0)
            a.pwrDigitSegs.append(seg)
            a.ghostMainFill.addPath(seg)
        }
    }

    // 3-Slot Wide Voltage Readout (XX.X V, H=46, y=390..436)
    var vxCur = 327.42
    for d in 0..<3 {
        for s in 0..<7 {
            let seg = tbWideSegPath(s, vxCur, 390.0, 52.44, 46.0)
            a.voltDigitSegs.append(seg)
            a.ghostMainFill.addPath(seg)
        }
        vxCur += 52.44 + (d == 1 ? 13.0 : 8.5)
    }
    // Voltage decimal ghost square & charge/discharge triangle ghosts
    a.ghostMainFill.addRect(DashRect(x: 444.0, y: 429.4, width: 6.6, height: 6.6))
    a.ghostMainFill.addPath(a.triUp)
    a.ghostMainFill.addPath(a.triDown)

    // Bottom-Right Optional TPMS (F x.x / R x.x)
    for d in 0..<2 {
        let dx = d == 0 ? 634.5 : 667.72
        for s in 0..<7 {
            let sf = tbWideSegPath(s, dx, 409.0, 26.22, 23.0)
            a.tpmsFSegs.append(sf)
            a.ghostTpmsFill.addPath(sf)
            let sr = tbWideSegPath(s, dx, 442.0, 26.22, 23.0)
            a.tpmsRSegs.append(sr)
            a.ghostTpmsFill.addPath(sr)
        }
    }
    a.ghostTpmsFill.addRect(DashRect(x: 662.22, y: 428.0, width: 4.0, height: 4.0))
    a.ghostTpmsFill.addRect(DashRect(x: 662.22, y: 461.0, width: 4.0, height: 4.0))

    // Bottom-Right Optional Ambient Temp (XX °C)
    for d in 0..<2 {
        let dx = 712.5 + toDouble(d) * 48.96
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

// Draws compact LCD turn distance centered at (114.0, 236.0) inside left pocket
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
    var curX = 114.0 - totalW * 0.5
    let topY = 236.0 - dH * 0.5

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
    let vDecRect = DashRect(x: 444.0, y: 429.4, width: 6.6, height: 6.6)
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
        let fDotR = DashRect(x: 662.22, y: 428.0, width: 4.0, height: 4.0)
        let fDotLvl = ch[217]
        if fDotLvl >= 0.995 {
            batch.addRect(fDotR)
        } else if fDotLvl > 0.005 {
            canvas.fillRect(rect: fDotR, color: withAlpha(baseInk, baseAlpha * fDotLvl))
        }
        let rDotR = DashRect(x: 662.22, y: 461.0, width: 4.0, height: 4.0)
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
            cx: 799.06,
            cy: 330.33,
            radius: 3.46,
            color: withAlpha(baseInk, baseAlpha * rDecLvl)
        )
    }
    let colLvl = ch[102]
    if colLvl > 0.005 {
        let colCol = withAlpha(baseInk, baseAlpha * colLvl)
        let cx3 = 740.0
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
        if neg {
            p0 = 10
            p1 = (aw / 100) % 10
            p2 = (aw / 10) % 10
        } else if aw >= 1000 {
            p0 = (aw / 1000) % 10
            p1 = (aw / 100) % 10
            p2 = (aw / 10) % 10
        } else if aw >= 100 {
            p1 = (aw / 100) % 10
            p2 = (aw / 10) % 10
        } else if aw >= 10 {
            p2 = (aw / 10) % 10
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
    let ghostCx3 = 740.0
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
