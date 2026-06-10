//
//  PaceAnalysisView.swift
//  Test_CL3
//
//  Created by Danendra Darmawansyah on 10/06/26.
//

import SwiftUI

// MARK: - Pace Analysis Tokens (mirrors existing system)

private enum PT {
    static let ink     = Color(red: 0.051, green: 0.059, blue: 0.078)
    static let slate   = Color(red: 0.420, green: 0.447, blue: 0.502)
    static let canvas  = Color(red: 0.969, green: 0.969, blue: 0.976)
    static let surface = Color.white
    static let signal  = Color(red: 0.102, green: 0.337, blue: 0.859)
    static let ember   = Color(red: 0.910, green: 0.251, blue: 0.251)
    static let sage    = Color(red: 0.086, green: 0.663, blue: 0.478)
    static let amber   = Color(red: 0.902, green: 0.576, blue: 0.118)

    static let pad: CGFloat  = 24
    static let gap: CGFloat  = 36
}

// MARK: - Pace Models

struct PaceAnalysisData {
    let averageWPM: Int
    let peakWPM: Int
    let floorWPM: Int
    let idealRange: ClosedRange<Int>
    let status: PaceRating
    let timelinePoints: [PaceTimelinePoint]   // sampled every ~10 seconds
    let segments: [PaceSegment]
    let highlightedPhrases: [PacePhrase]
    let coachingTips: [String]
}

enum PaceRating {
    case tooFast, fast, ideal, slow, tooSlow

    var label: String {
        switch self {
        case .tooFast: return "Too Fast"
        case .fast:    return "Fast"
        case .ideal:   return "Ideal"
        case .slow:    return "Slow"
        case .tooSlow: return "Too Slow"
        }
    }

    var color: Color {
        switch self {
        case .tooFast: return PT.ember
        case .fast:    return PT.amber
        case .ideal:   return PT.sage
        case .slow:    return PT.amber
        case .tooSlow: return PT.ember
        }
    }
}

struct PaceTimelinePoint: Identifiable {
    let id = UUID()
    let secondOffset: Int   // time in seconds from start
    let wpm: Int
}

struct PaceSegment: Identifiable {
    let id = UUID()
    let label: String
    let timeRange: String   // "0:00 – 1:45"
    let averageWPM: Int
    let rating: PaceRating
    let note: String
}

struct PacePhrase: Identifiable {
    let id = UUID()
    let text: String
    let wpm: Int
    let startSecond: Int
    let isFlagged: Bool     // true = over threshold
}

// MARK: - Mock Data

private let mockPaceData = PaceAnalysisData(
    averageWPM: 189,
    peakWPM: 221,
    floorWPM: 134,
    idealRange: 130...160,
    status: .tooFast,
    timelinePoints: [
        PaceTimelinePoint(secondOffset: 0,   wpm: 142),
        PaceTimelinePoint(secondOffset: 15,  wpm: 158),
        PaceTimelinePoint(secondOffset: 30,  wpm: 171),
        PaceTimelinePoint(secondOffset: 45,  wpm: 185),
        PaceTimelinePoint(secondOffset: 60,  wpm: 194),
        PaceTimelinePoint(secondOffset: 75,  wpm: 210),
        PaceTimelinePoint(secondOffset: 90,  wpm: 221),
        PaceTimelinePoint(secondOffset: 105, wpm: 208),
        PaceTimelinePoint(secondOffset: 120, wpm: 198),
        PaceTimelinePoint(secondOffset: 135, wpm: 185),
        PaceTimelinePoint(secondOffset: 150, wpm: 179),
        PaceTimelinePoint(secondOffset: 165, wpm: 190),
        PaceTimelinePoint(secondOffset: 180, wpm: 203),
        PaceTimelinePoint(secondOffset: 195, wpm: 195),
        PaceTimelinePoint(secondOffset: 210, wpm: 182),
        PaceTimelinePoint(secondOffset: 225, wpm: 174),
        PaceTimelinePoint(secondOffset: 240, wpm: 168),
        PaceTimelinePoint(secondOffset: 255, wpm: 155),
        PaceTimelinePoint(secondOffset: 270, wpm: 148),
        PaceTimelinePoint(secondOffset: 285, wpm: 141),
        PaceTimelinePoint(secondOffset: 300, wpm: 134),
        PaceTimelinePoint(secondOffset: 312, wpm: 138),
    ],
    segments: [
        PaceSegment(
            label: "Opening",
            timeRange: "0:00 – 1:15",
            averageWPM: 162,
            rating: .fast,
            note: "Slightly elevated. Nerves are visible here — natural, but watch it."
        ),
        PaceSegment(
            label: "Core Argument",
            timeRange: "1:15 – 3:30",
            averageWPM: 198,
            rating: .tooFast,
            note: "This is where your key numbers live. Speaking at 198 WPM here is where you lose investors."
        ),
        PaceSegment(
            label: "Closing Ask",
            timeRange: "3:30 – 5:12",
            averageWPM: 149,
            rating: .ideal,
            note: "Good recovery. The closing felt measured and confident."
        ),
    ],
    highlightedPhrases: [
        PacePhrase(
            text: "and our platform currently handles over 2.4 million transactions per day with 99.98% uptime",
            wpm: 218,
            startSecond: 87,
            isFlagged: true
        ),
        PacePhrase(
            text: "which is why we're seeking a Series A of four million dollars",
            wpm: 204,
            startSecond: 198,
            isFlagged: true
        ),
        PacePhrase(
            text: "our go-to-market strategy focuses on enterprise clients in the financial sector",
            wpm: 191,
            startSecond: 145,
            isFlagged: true
        ),
        PacePhrase(
            text: "we started this company because we believed there had to be a better way",
            wpm: 148,
            startSecond: 12,
            isFlagged: false
        ),
    ],
    coachingTips: [
        "The pause is your most underused tool. A 1-second beat after a key number does more than slowing down your whole delivery.",
        "Your natural floor is 134 WPM — it shows in the closing segment. That version of you is more persuasive than the rushed middle.",
        "Rehearse the 'Core Argument' segment alone, at 140 WPM deliberately. Record it. Compare."
    ]
)

// MARK: - Pace Analysis View

struct PaceAnalysisView: View {
    let data: PaceAnalysisData

    @State private var appeared = false
    @State private var selectedSegment: UUID?
    @State private var showAllPhrases = false

    private var displayedPhrases: [PacePhrase] {
        showAllPhrases ? data.highlightedPhrases : Array(data.highlightedPhrases.prefix(2))
    }

    var body: some View {
        ZStack {
            PT.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Hero ────────────────────────────────────────────
                    PaceHero(data: data, appeared: appeared)
                        .padding(.horizontal, PT.pad)
                        .padding(.top, 8)

                    // ── Timeline Chart ──────────────────────────────────
                    sectionDivider
                        .padding(.top, PT.gap)

                    PaceTimelineSection(data: data, appeared: appeared)
                        .padding(.top, PT.gap)

                    // ── Segment Breakdown ───────────────────────────────
                    sectionDivider
                        .padding(.top, PT.gap)

                    SegmentBreakdownSection(
                        segments: data.segments,
                        selectedSegment: $selectedSegment,
                        appeared: appeared
                    )
                    .padding(.top, PT.gap)

                    // ── Flagged Phrases ─────────────────────────────────
                    sectionDivider
                        .padding(.top, PT.gap)

                    FlaggedPhrasesSection(
                        phrases: displayedPhrases,
                        allCount: data.highlightedPhrases.count,
                        showAll: $showAllPhrases,
                        appeared: appeared
                    )
                    .padding(.top, PT.gap)

                    // ── Coaching ────────────────────────────────────────
                    sectionDivider
                        .padding(.top, PT.gap)

                    CoachingSection(tips: data.coachingTips, appeared: appeared)
                        .padding(.top, PT.gap)

                    Spacer().frame(height: 60)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) {
                appeared = true
            }
        }
    }

    private var sectionDivider: some View {
        Divider()
            .overlay(PT.ink.opacity(0.07))
            .padding(.horizontal, PT.pad)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            VStack(spacing: 1) {
                Text("Pace")
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(PT.ink)
                Text("Investor Intro")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(PT.slate)
            }
        }
    }
}

// MARK: - Pace Hero

struct PaceHero: View {
    let data: PaceAnalysisData
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Eyebrow
            HStack(spacing: 6) {
                Circle()
                    .fill(data.status.color)
                    .frame(width: 7, height: 7)
                Text("Pace · \(data.status.label)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(data.status.color)
                    .kerning(0.6)
                    .textCase(.uppercase)
            }
            .opacity(appeared ? 1 : 0)
            .padding(.top, 20)

            // Main metric
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("\(data.averageWPM)")
                    .font(.system(size: 88, weight: .black))
                    .foregroundStyle(PT.ink)
                    .kerning(-5)
                    .contentTransition(.numericText())

                VStack(alignment: .leading, spacing: 3) {
                    Text("WPM")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(PT.slate)
                    Text("avg")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(PT.slate.opacity(0.6))
                }
                .padding(.bottom, 14)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .padding(.top, 4)

            // Range bar — shows where avg sits vs ideal range
            PaceRangeIndicator(
                value: data.averageWPM,
                idealRange: data.idealRange,
                floor: data.floorWPM,
                peak: data.peakWPM
            )
            .padding(.top, 20)
            .opacity(appeared ? 1 : 0)

            // Stat trio
            HStack(spacing: 0) {
                PaceStatCell(label: "Peak", value: "\(data.peakWPM)", unit: "wpm", color: PT.ember)
                Divider().frame(height: 32)
                PaceStatCell(label: "Floor", value: "\(data.floorWPM)", unit: "wpm", color: PT.sage)
                Divider().frame(height: 32)
                PaceStatCell(label: "Ideal Range", value: "\(data.idealRange.lowerBound)–\(data.idealRange.upperBound)", unit: "wpm", color: PT.slate)
            }
            .padding(.top, 20)
            .opacity(appeared ? 1 : 0)

            // Accent rule
            Rectangle()
                .fill(data.status.color)
                .frame(height: 3)
                .frame(maxWidth: appeared ? .infinity : 0, alignment: .leading)
                .padding(.top, 24)
                .animation(.easeOut(duration: 0.7).delay(0.3), value: appeared)
        }
    }
}

// MARK: - Pace Range Indicator

struct PaceRangeIndicator: View {
    let value: Int
    let idealRange: ClosedRange<Int>
    let floor: Int
    let peak: Int

    private let trackMin: CGFloat = 80
    private let trackMax: CGFloat = 260

    private func position(_ wpm: Int, in width: CGFloat) -> CGFloat {
        let clamped = min(max(CGFloat(wpm), trackMin), trackMax)
        return (clamped - trackMin) / (trackMax - trackMin) * width
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let w = geo.size.width
                let idealLeft  = position(idealRange.lowerBound, in: w)
                let idealRight = position(idealRange.upperBound, in: w)
                let valueX     = position(value, in: w)

                ZStack(alignment: .leading) {
                    // Track
                    Capsule()
                        .fill(PT.slate.opacity(0.12))
                        .frame(height: 6)

                    // Ideal zone
                    Rectangle()
                        .fill(PT.sage.opacity(0.28))
                        .frame(width: idealRight - idealLeft, height: 6)
                        .offset(x: idealLeft)

                    // Current value marker
                    ZStack {
                        Circle()
                            .fill(PT.surface)
                            .frame(width: 18, height: 18)
                            .shadow(color: PT.ink.opacity(0.18), radius: 4, x: 0, y: 2)
                        Circle()
                            .fill(PT.ember)
                            .frame(width: 10, height: 10)
                    }
                    .offset(x: valueX - 9)
                }
                .frame(height: 6)
                .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 20)

            // Labels row
            HStack {
                Text("Slow")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(PT.slate.opacity(0.5))
                Spacer()
                Text("Ideal (\(idealRange.lowerBound)–\(idealRange.upperBound) WPM)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(PT.sage)
                Spacer()
                Text("Fast")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(PT.slate.opacity(0.5))
            }
        }
    }
}

// MARK: - Pace Stat Cell

struct PaceStatCell: View {
    let label: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(alignment: .center, spacing: 3) {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(PT.slate)
                .kerning(0.3)
                .textCase(.uppercase)

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 17, weight: .black, design: .monospaced))
                    .foregroundStyle(color)
                    .kerning(-0.5)
                Text(unit)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(PT.slate.opacity(0.6))
                    .padding(.bottom, 1)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Pace Timeline Section

struct PaceTimelineSection: View {
    let data: PaceAnalysisData
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionLabel(text: "Pace Over Time")
                .padding(.horizontal, PT.pad)

            PaceAreaChart(
                points: data.timelinePoints,
                threshold: data.idealRange.upperBound,
                totalDuration: data.timelinePoints.last?.secondOffset ?? 312
            )
            .frame(height: 160)
            .opacity(appeared ? 1 : 0)
            .animation(.easeOut(duration: 0.6).delay(0.2), value: appeared)

            // Chart legend
            HStack(spacing: 20) {
                LegendItem(color: PT.ember.opacity(0.35), label: "Above ideal")
                LegendItem(color: PT.sage.opacity(0.35), label: "Within ideal")
                LegendItem(color: PT.slate.opacity(0.4), dashed: true, label: "160 WPM threshold")
            }
            .padding(.horizontal, PT.pad)
            .opacity(appeared ? 1 : 0)
        }
    }
}

struct LegendItem: View {
    let color: Color
    var dashed: Bool = false
    let label: String

    var body: some View {
        HStack(spacing: 5) {
            if dashed {
                // Dashed line indicator
                HStack(spacing: 1) {
                    ForEach(0..<3, id: \.self) { _ in
                        Rectangle()
                            .fill(PT.slate.opacity(0.6))
                            .frame(width: 4, height: 1.5)
                    }
                }
            } else {
                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(width: 14, height: 8)
            }
            Text(label)
                .font(.system(size: 10, weight: .regular))
                .foregroundStyle(PT.slate)
        }
    }
}

// MARK: - Pace Area Chart (pure SwiftUI Path)

struct PaceAreaChart: View {
    let points: [PaceTimelinePoint]
    let threshold: Int
    let totalDuration: Int

    private let wpmMin: CGFloat = 80
    private let wpmMax: CGFloat = 240
    private let thresholdFloat: CGFloat

    init(points: [PaceTimelinePoint], threshold: Int, totalDuration: Int) {
        self.points = points
        self.threshold = threshold
        self.totalDuration = totalDuration
        self.thresholdFloat = CGFloat(threshold)
    }

    private func xPos(_ second: Int, width: CGFloat) -> CGFloat {
        guard totalDuration > 0 else { return 0 }
        return CGFloat(second) / CGFloat(totalDuration) * width
    }

    private func yPos(_ wpm: Int, height: CGFloat) -> CGFloat {
        let clamped = min(max(CGFloat(wpm), wpmMin), wpmMax)
        return (1 - (clamped - wpmMin) / (wpmMax - wpmMin)) * height
    }

    private func thresholdY(height: CGFloat) -> CGFloat {
        yPos(threshold, height: height)
    }

    // Build the line path
    private func linePath(in rect: CGRect) -> Path {
        var path = Path()
        guard !points.isEmpty else { return path }
        let first = points[0]
        path.move(to: CGPoint(
            x: xPos(first.secondOffset, width: rect.width),
            y: yPos(first.wpm, height: rect.height)
        ))
        for point in points.dropFirst() {
            path.addLine(to: CGPoint(
                x: xPos(point.secondOffset, width: rect.width),
                y: yPos(point.wpm, height: rect.height)
            ))
        }
        return path
    }

    // Build area fill — above or below threshold
    private func areaPath(above: Bool, in rect: CGRect) -> Path {
        var path = Path()
        guard !points.isEmpty else { return path }
        let ty = thresholdY(height: rect.height)

        // Collect projected points clipped to threshold
        var clippedPoints: [(CGFloat, CGFloat)] = []

        for i in 0..<points.count {
            let cur = points[i]
            let cx = xPos(cur.secondOffset, width: rect.width)
            let cy = yPos(cur.wpm, height: rect.height)
            let isAbove = cy < ty   // smaller y = higher = above threshold

            if i > 0 {
                let prev = points[i - 1]
                let px = xPos(prev.secondOffset, width: rect.width)
                let py = yPos(prev.wpm, height: rect.height)
                let prevAbove = py < ty
                // Crossing detected — interpolate intersection
                if isAbove != prevAbove {
                    let t = (ty - py) / (cy - py)
                    let ix = px + t * (cx - px)
                    clippedPoints.append((ix, ty))
                }
            }
            clippedPoints.append((cx, cy))
        }

        // Now draw area for correct half
        var areaPoints: [(CGFloat, CGFloat)] = []
        for (x, y) in clippedPoints {
            let isAbove = y < ty
            if above && (isAbove || abs(y - ty) < 1) {
                areaPoints.append((x, y))
            } else if !above && (!isAbove || abs(y - ty) < 1) {
                areaPoints.append((x, y))
            } else {
                // Boundary
                areaPoints.append((x, ty))
            }
        }

        guard let first = areaPoints.first else { return path }
        path.move(to: CGPoint(x: first.0, y: ty))
        path.addLine(to: CGPoint(x: first.0, y: first.1))
        for pt in areaPoints.dropFirst() {
            path.addLine(to: CGPoint(x: pt.0, y: pt.1))
        }
        if let last = areaPoints.last {
            path.addLine(to: CGPoint(x: last.0, y: ty))
        }
        path.closeSubpath()
        return path
    }

    var body: some View {
        GeometryReader { geo in
            let rect = CGRect(origin: .zero, size: geo.size)
            let ty = thresholdY(height: rect.height)

            ZStack(alignment: .leading) {
                // Above-threshold fill (ember)
                areaPath(above: true, in: rect)
                    .fill(PT.ember.opacity(0.12))

                // Below-threshold fill (sage)
                areaPath(above: false, in: rect)
                    .fill(PT.sage.opacity(0.12))

                // Line stroke
                linePath(in: rect)
                    .stroke(PT.ink.opacity(0.7), style: StrokeStyle(lineWidth: 1.8, lineJoin: .round))

                // Threshold dashed line
                Path { path in
                    path.move(to: CGPoint(x: 0, y: ty))
                    path.addLine(to: CGPoint(x: rect.width, y: ty))
                }
                .stroke(PT.slate.opacity(0.4), style: StrokeStyle(
                    lineWidth: 1,
                    dash: [5, 4]
                ))

                // Threshold label
                Text("\(threshold) WPM")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(PT.slate.opacity(0.6))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(PT.canvas)
                    .offset(x: 4, y: ty - 16)

                // Y-axis labels (right side)
                VStack {
                    Text("\(Int(wpmMax))")
                        .font(.system(size: 9, weight: .regular, design: .monospaced))
                        .foregroundStyle(PT.slate.opacity(0.4))
                    Spacer()
                    Text("\(Int(wpmMin))")
                        .font(.system(size: 9, weight: .regular, design: .monospaced))
                        .foregroundStyle(PT.slate.opacity(0.4))
                }
                .frame(height: rect.height)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, 4)

                // X-axis: time markers
                HStack {
                    Text("0:00")
                    Spacer()
                    Text(formatSeconds(totalDuration / 2))
                    Spacer()
                    Text(formatSeconds(totalDuration))
                }
                .font(.system(size: 9, weight: .regular, design: .monospaced))
                .foregroundStyle(PT.slate.opacity(0.4))
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 2)
                .padding(.horizontal, 4)
            }
            .padding(.horizontal, PT.pad)
        }
    }

    private func formatSeconds(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }
}

// MARK: - Segment Breakdown Section

struct SegmentBreakdownSection: View {
    let segments: [PaceSegment]
    @Binding var selectedSegment: UUID?
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionLabel(text: "Breakdown by Segment")
                .padding(.horizontal, PT.pad)

            VStack(spacing: 0) {
                ForEach(Array(segments.enumerated()), id: \.element.id) { index, segment in
                    SegmentRow(
                        segment: segment,
                        isSelected: selectedSegment == segment.id,
                        isLast: index == segments.count - 1,
                        onTap: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                selectedSegment = selectedSegment == segment.id ? nil : segment.id
                            }
                        }
                    )
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 6)
                    .animation(.easeOut(duration: 0.35).delay(Double(index) * 0.07 + 0.15), value: appeared)
                }
            }
        }
    }
}

struct SegmentRow: View {
    let segment: PaceSegment
    let isSelected: Bool
    let isLast: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onTap) {
                HStack(alignment: .center, spacing: 0) {
                    Rectangle()
                        .fill(segment.rating.color)
                        .frame(width: 2, height: isSelected ? 52 : 42)
                        .cornerRadius(1)
                        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isSelected)
                        .padding(.trailing, 16)
                        .padding(.leading, PT.pad)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(segment.label)
                            .font(.system(.callout, weight: .semibold))
                            .foregroundStyle(PT.ink)
                        Text(segment.timeRange)
                            .font(.system(size: 11, weight: .regular, design: .monospaced))
                            .foregroundStyle(PT.slate)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        HStack(alignment: .lastTextBaseline, spacing: 2) {
                            Text("\(segment.averageWPM)")
                                .font(.system(size: 17, weight: .black, design: .monospaced))
                                .foregroundStyle(segment.rating.color)
                                .kerning(-0.5)
                            Text("wpm")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundStyle(PT.slate.opacity(0.6))
                                .padding(.bottom, 1)
                        }
                        Text(segment.rating.label)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(segment.rating.color.opacity(0.8))
                    }
                    .padding(.trailing, 4)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(PT.slate.opacity(0.4))
                        .rotationEffect(.degrees(isSelected ? 180 : 0))
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
                        .padding(.trailing, PT.pad)
                        .padding(.leading, 12)
                }
                .padding(.vertical, 16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isSelected {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "text.quote")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(segment.rating.color.opacity(0.7))
                        .padding(.top, 1)

                    Text(segment.note)
                        .font(.system(.footnote, weight: .regular))
                        .foregroundStyle(PT.slate)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, PT.pad)
                .padding(.leading, 18)
                .padding(.bottom, 16)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .top)),
                    removal: .opacity
                ))
            }

            if !isLast {
                Divider()
                    .overlay(PT.ink.opacity(0.06))
                    .padding(.horizontal, PT.pad)
                    .padding(.leading, 18)
            }
        }
    }
}

// MARK: - Flagged Phrases Section

struct FlaggedPhrasesSection: View {
    let phrases: [PacePhrase]
    let allCount: Int
    @Binding var showAll: Bool
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                SectionLabel(text: "Rapid Phrases")
                Spacer()
                if allCount > 2 {
                    Button {
                        withAnimation(.easeOut(duration: 0.3)) { showAll.toggle() }
                    } label: {
                        Text(showAll ? "Show less" : "Show all \(allCount)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(PT.signal)
                    }
                }
            }
            .padding(.horizontal, PT.pad)

            VStack(spacing: 8) {
                ForEach(Array(phrases.enumerated()), id: \.element.id) { index, phrase in
                    PhraseCard(phrase: phrase)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 6)
                        .animation(.easeOut(duration: 0.3).delay(Double(index) * 0.05 + 0.15), value: appeared)
                }
            }
            .padding(.horizontal, PT.pad)
        }
    }
}

struct PhraseCard: View {
    let phrase: PacePhrase

    // Workaround: rename param to avoid confusion
    init(phrase: PacePhrase) {
        self.phrase = phrase
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Play button
            Button {
                // play from startSecond
            } label: {
                ZStack {
                    Circle()
                        .fill(phrase.isFlagged ? PT.ember.opacity(0.1) : PT.sage.opacity(0.1))
                        .frame(width: 32, height: 32)
                    Image(systemName: "play.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(phrase.isFlagged ? PT.ember : PT.sage)
                        .offset(x: 1)
                }
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 5) {
                Text(phrase.text)
                    .font(.system(.footnote, weight: .regular))
                    .foregroundStyle(PT.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    Text("\(phrase.wpm) WPM")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(phrase.isFlagged ? PT.ember : PT.sage)

                    Text("at \(formatTime(phrase.startSecond))")
                        .font(.system(size: 11, weight: .regular, design: .monospaced))
                        .foregroundStyle(PT.slate.opacity(0.6))
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(PT.surface)
                .shadow(color: PT.ink.opacity(0.04), radius: 5, x: 0, y: 2)
        )
    }

    private func formatTime(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }
}

// MARK: - Coaching Section

struct CoachingSection: View {
    let tips: [String]
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionLabel(text: "Coach's Notes")
                .padding(.horizontal, PT.pad)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(tips.enumerated()), id: \.offset) { index, tip in
                    HStack(alignment: .top, spacing: 14) {
                        // Numbered marker
                        ZStack {
                            Circle()
                                .fill(PT.ink)
                                .frame(width: 22, height: 22)
                            Text("\(index + 1)")
                                .font(.system(size: 11, weight: .black, design: .monospaced))
                                .foregroundStyle(.white)
                        }
                        .padding(.top, 1)

                        Text(tip)
                            .font(.system(.subheadline, weight: .regular))
                            .foregroundStyle(PT.ink.opacity(0.85))
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, PT.pad)
                    .padding(.vertical, 14)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.35).delay(Double(index) * 0.08 + 0.2), value: appeared)

                    if index < tips.count - 1 {
                        Divider()
                            .overlay(PT.ink.opacity(0.06))
                            .padding(.horizontal, PT.pad)
                            .padding(.leading, 50)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(PT.surface)
                    .shadow(color: PT.ink.opacity(0.04), radius: 8, x: 0, y: 2)
                    .padding(.horizontal, PT.pad)
            )
        }
    }
}

// MARK: - Shared Section Label

struct SectionLabel: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(PT.slate)
            .kerning(0.7)
    }
}

// MARK: - PhraseCard init fix

// Swift doesn't allow two stored properties with same name.
// Restructure PhraseCard to take PacePhrase directly.
// (The duplicate 'phrase' property above was a draft artifact — see clean version below.)

// MARK: - Preview

#Preview("Pace Analysis — Critical") {
    NavigationStack {
        PaceAnalysisView(data: mockPaceData)
    }
}
