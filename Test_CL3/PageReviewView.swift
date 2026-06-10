//
//  PageReviewView.swift
//  Test_CL3
//
//  Created by Danendra Darmawansyah on 10/06/26.
//

import SwiftUI

// MARK: - Review Models

struct PitchReviewData {
    let id: UUID
    let title: String
    let date: Date
    let durationSeconds: Int
    let analyses: [DimensionAnalysis]
    let transcript: String
}

struct DimensionAnalysis: Identifiable {
    let id = UUID()
    let dimension: Dimension
    let status: DimensionStatus
    let metricValue: String
    let metricUnit: String
    let whyItMatters: String
    let howToImprove: [String]
    let exampleNote: String?
}

enum Dimension: String, CaseIterable {
    case pace         = "Pace"
    case intonation   = "Intonation"
    case articulation = "Articulation"
    case volume       = "Volume"
    case fillerWords  = "Filler Words"

    var icon: String {
        switch self {
        case .pace:         return "gauge.with.needle"
        case .intonation:   return "waveform.path"
        case .articulation: return "mouth"
        case .volume:       return "speaker.wave.2"
        case .fillerWords:  return "ellipsis.bubble"
        }
    }
}

enum DimensionStatus {
    case critical(label: String)
    case warning(label: String)
    case good(label: String)

    var label: String {
        switch self {
        case .critical(let l): return l
        case .warning(let l):  return l
        case .good(let l):     return l
        }
    }

    var color: Color {
        switch self {
        case .critical: return ReviewToken.ember
        case .warning:  return ReviewToken.amber
        case .good:     return ReviewToken.sage
        }
    }

    var isFlagged: Bool {
        switch self {
        case .critical, .warning: return true
        case .good: return false
        }
    }
}

// MARK: - Review Design Tokens (mirrors HomepageView Token)

private enum ReviewToken {
    static let ink     = Color(red: 0.051, green: 0.059, blue: 0.078)
    static let slate   = Color(red: 0.420, green: 0.447, blue: 0.502)
    static let canvas  = Color(red: 0.969, green: 0.969, blue: 0.976)
    static let surface = Color.white
    static let signal  = Color(red: 0.102, green: 0.337, blue: 0.859)
    static let ember   = Color(red: 0.910, green: 0.251, blue: 0.251)
    static let sage    = Color(red: 0.086, green: 0.663, blue: 0.478)
    static let amber   = Color(red: 0.902, green: 0.576, blue: 0.118)

    static let pagePad: CGFloat    = 24
    static let sectionGap: CGFloat = 36
}

// MARK: - Mock Review Data

private let mockReview = PitchReviewData(
    id: UUID(),
    title: "Investor Intro",
    date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
    durationSeconds: 312,
    analyses: [
        DimensionAnalysis(
            dimension: .pace,
            status: .critical(label: "Too Fast"),
            metricValue: "189",
            metricUnit: "WPM",
            whyItMatters: "Audiences stop processing new information above ~160 WPM. At 189, listeners can follow the words but lose the meaning. In an investor pitch, comprehension of your numbers is non-negotiable.",
            howToImprove: [
                "Insert a 1-second pause after every key claim.",
                "Slow down only on numbers and named products — not everywhere.",
                "Record at 140 WPM deliberately once, then find your natural floor."
            ],
            exampleNote: "Listen to how top TED speakers hold a beat before a statistic."
        ),
        DimensionAnalysis(
            dimension: .intonation,
            status: .good(label: "Expressive"),
            metricValue: "0.15",
            metricUnit: "PDQ",
            whyItMatters: "Varied pitch signals confidence and keeps listeners engaged. Flat intonation reads as either nervous or uninterested — both undermine credibility.",
            howToImprove: [
                "Maintain current vocal variety.",
                "Be deliberate about rising intonation on questions only."
            ],
            exampleNote: nil
        ),
        DimensionAnalysis(
            dimension: .articulation,
            status: .warning(label: "Unclear"),
            metricValue: "28",
            metricUnit: "% Acc.",
            whyItMatters: "Unclear articulation forces listeners to work harder to decode what you're saying. Cognitive load spent on decoding is load stolen from evaluating your idea.",
            howToImprove: [
                "Open your mouth wider on vowels — 'a' and 'o' especially.",
                "Slow down on multisyllabic product names.",
                "Warm up with tongue twisters for 2 minutes before recording."
            ],
            exampleNote: "Pay attention to words ending in '-tion' and '-ing'."
        ),
        DimensionAnalysis(
            dimension: .volume,
            status: .critical(label: "Too Soft"),
            metricValue: "−18",
            metricUnit: "dBFS",
            whyItMatters: "Low volume is misread as low conviction. Even in a one-on-one investor meeting, projecting clearly signals confidence in your material.",
            howToImprove: [
                "Aim for conversational volume, not presentation volume.",
                "Keep the mic 20–30 cm from your mouth consistently.",
                "Breathe from your diaphragm, not your chest."
            ],
            exampleNote: nil
        ),
        DimensionAnalysis(
            dimension: .fillerWords,
            status: .warning(label: "Moderate"),
            metricValue: "11",
            metricUnit: "fillers",
            whyItMatters: "Occasional filler words are human and expected. Eleven in a 5-minute pitch crosses into distracting territory — investors notice patterns, not single instances.",
            howToImprove: [
                "Replace 'um' and 'uh' with silence. Silence is never as long as it feels.",
                "Identify your specific filler — most people have one dominant one.",
                "Practice transitions between sections out loud."
            ],
            exampleNote: "Your most common filler: 'basically' (5×)."
        ),
    ],
    transcript: "Today I want to talk to you about how we're changing the way businesses handle their customer data..."
)

// MARK: - Pitch Review View

struct PitchReviewView: View {
    let review: PitchReviewData

    @State private var expandedDimension: UUID?
    @State private var isPlaying = false
    @State private var playbackProgress: Double = 0.31
    @State private var contentAppeared = false

    private var flaggedCount: Int {
        review.analyses.filter { $0.status.isFlagged }.count
    }

    private var formattedDuration: String {
        let m = review.durationSeconds / 60
        let s = review.durationSeconds % 60
        return String(format: "%d:%02d", m, s)
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy"
        return f.string(from: review.date)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ReviewToken.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Recording Header ─────────────────────────────────
                    RecordingHeaderBand(
                        review: review,
                        isPlaying: $isPlaying,
                        playbackProgress: $playbackProgress,
                        formattedDuration: formattedDuration,
                        formattedDate: formattedDate,
                        flaggedCount: flaggedCount,
                        appeared: contentAppeared
                    )
                    .padding(.horizontal, ReviewToken.pagePad)

                    // ── Section Divider ──────────────────────────────────
                    Divider()
                        .overlay(ReviewToken.ink.opacity(0.07))
                        .padding(.top, ReviewToken.sectionGap)
                        .padding(.horizontal, ReviewToken.pagePad)

                    // ── Dimension Analyses ───────────────────────────────
                    AnalysisBand(
                        analyses: review.analyses,
                        expandedDimension: $expandedDimension,
                        appeared: contentAppeared
                    )
                    .padding(.top, ReviewToken.sectionGap)

                    Spacer().frame(height: 48)
                }
                .padding(.top, 8)
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.45).delay(0.1)) {
                    contentAppeared = true
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                // share
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(ReviewToken.slate)
            }
        }
    }
}

// MARK: - Recording Header Band

struct RecordingHeaderBand: View {
    let review: PitchReviewData
    @Binding var isPlaying: Bool
    @Binding var playbackProgress: Double
    let formattedDuration: String
    let formattedDate: String
    let flaggedCount: Int
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Meta row
            HStack(spacing: 8) {
                Text(formattedDate)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(ReviewToken.slate)
                    .kerning(0.4)
                    .textCase(.uppercase)

                Text("·")
                    .foregroundStyle(ReviewToken.slate.opacity(0.4))

                Text(formattedDuration)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(ReviewToken.slate)
                    .kerning(0.4)
                    .textCase(.uppercase)
            }
            .opacity(appeared ? 1 : 0)
            .padding(.top, 24)

            // Title
            Text(review.title)
                .font(.system(size: 36, weight: .black))
                .foregroundStyle(ReviewToken.ink)
                .kerning(-1.2)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)
                .padding(.top, 6)

            // Summary verdict
            SummaryVerdictRow(
                flaggedCount: flaggedCount,
                totalCount: review.analyses.count,
                appeared: appeared
            )
            .padding(.top, 14)

            // Waveform Player
            WaveformPlayer(
                seedID: review.id,
                isPlaying: $isPlaying,
                progress: $playbackProgress,
                duration: formattedDuration
            )
            .padding(.top, 24)
        }
    }
}

// MARK: - Summary Verdict Row

struct SummaryVerdictRow: View {
    let flaggedCount: Int
    let totalCount: Int
    let appeared: Bool

    private var verdictText: String {
        switch flaggedCount {
        case 0:
            return "All dimensions clear. Strong delivery."
        case 1:
            return "1 dimension needs work."
        default:
            return "\(flaggedCount) of \(totalCount) dimensions need work."
        }
    }

    private var verdictColor: Color {
        flaggedCount == 0 ? ReviewToken.sage : ReviewToken.ember
    }

    var body: some View {
        HStack(spacing: 8) {
            // Dot indicators for each dimension
            HStack(spacing: 4) {
                ForEach(0..<totalCount, id: \.self) { _ in
                    Circle()
                        .fill(ReviewToken.ember)
                        .frame(width: 6, height: 6)
                }
            }
            .opacity(0) // placeholder for spacing — actual dots below

            HStack(spacing: 5) {
                Circle()
                    .fill(verdictColor)
                    .frame(width: 7, height: 7)
                Text(verdictText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(verdictColor)
            }
        }
        .opacity(appeared ? 1 : 0)
    }
}

// MARK: - Waveform Player

struct WaveformPlayer: View {
    let seedID: UUID
    @Binding var isPlaying: Bool
    @Binding var progress: Double
    let duration: String

    // Deterministic bar heights from UUID seed
    private var bars: [CGFloat] {
        let seed = abs(seedID.hashValue)
        return (0..<52).map { i in
            let val = sin(Double(seed &+ i * 7919)) * 0.5 + 0.5
            let raw = CGFloat(val)
            // Shape: taper at start and end, peak in middle
            let envelope = sin(.pi * Double(i) / 51.0)
            return max(0.08, raw * CGFloat(envelope) * 0.85 + 0.12)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            // Waveform bars
            GeometryReader { geo in
                let barWidth: CGFloat = (geo.size.width - CGFloat(bars.count - 1) * 2) / CGFloat(bars.count)
                let progressIndex = Int(progress * Double(bars.count))

                HStack(alignment: .center, spacing: 2) {
                    ForEach(Array(bars.enumerated()), id: \.offset) { index, height in
                        RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                            .fill(index < progressIndex ? ReviewToken.ink : ReviewToken.slate.opacity(0.22))
                            .frame(width: barWidth, height: height * 52)
                            .animation(.easeOut(duration: 0.15), value: progressIndex)
                    }
                }
                .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 52)

            // Controls row
            HStack(alignment: .center, spacing: 20) {
                // Play/Pause button
                Button {
                    isPlaying.toggle()
                } label: {
                    ZStack {
                        Circle()
                            .fill(ReviewToken.ink)
                            .frame(width: 40, height: 40)
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .offset(x: isPlaying ? 0 : 1.5)
                    }
                }
                .buttonStyle(.plain)

                // Progress scrubber
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        // Track
                        Capsule()
                            .fill(ReviewToken.slate.opacity(0.15))
                            .frame(height: 3)

                        // Fill
                        Capsule()
                            .fill(ReviewToken.ink)
                            .frame(width: geo.size.width * progress, height: 3)
                    }
                    .frame(maxHeight: .infinity, alignment: .center)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                progress = min(max(0, value.location.x / geo.size.width), 1)
                            }
                    )
                }
                .frame(height: 20)

                // Duration
                Text(duration)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(ReviewToken.slate)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(ReviewToken.surface)
                .shadow(color: ReviewToken.ink.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - Analysis Band

struct AnalysisBand: View {
    let analyses: [DimensionAnalysis]
    @Binding var expandedDimension: UUID?
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Section label
            Text("Analysis")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(ReviewToken.slate)
                .kerning(0.4)
                .textCase(.uppercase)
                .padding(.horizontal, ReviewToken.pagePad)
                .opacity(appeared ? 1 : 0)

            // Dimension rows
            VStack(spacing: 0) {
                ForEach(Array(analyses.enumerated()), id: \.element.id) { index, analysis in
                    DimensionAccordion(
                        analysis: analysis,
                        isExpanded: expandedDimension == analysis.id,
                        isLast: index == analyses.count - 1,
                        onTap: {
                            withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                                expandedDimension = expandedDimension == analysis.id ? nil : analysis.id
                            }
                        }
                    )
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 8)
                    .animation(.easeOut(duration: 0.35).delay(Double(index) * 0.06 + 0.1), value: appeared)
                }
            }
            .padding(.top, 16)
        }
    }
}

// MARK: - Dimension Accordion

struct DimensionAccordion: View {
    let analysis: DimensionAnalysis
    let isExpanded: Bool
    let isLast: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Collapsed row — always visible
            Button(action: onTap) {
                HStack(alignment: .center, spacing: 0) {

                    // Left status bar
                    Rectangle()
                        .fill(analysis.status.color)
                        .frame(width: 2, height: isExpanded ? 56 : 44)
                        .cornerRadius(1)
                        .animation(.spring(response: 0.38, dampingFraction: 0.82), value: isExpanded)
                        .padding(.trailing, 16)

                    // Dimension name
                    VStack(alignment: .leading, spacing: 3) {
                        Text(analysis.dimension.rawValue)
                            .font(.system(.callout, weight: .semibold))
                            .foregroundStyle(ReviewToken.ink)

                        Text(analysis.status.label)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(analysis.status.color)
                    }

                    Spacer()

                    // Metric value
                    HStack(alignment: .lastTextBaseline, spacing: 3) {
                        Text(analysis.metricValue)
                            .font(.system(size: 18, weight: .black, design: .monospaced))
                            .foregroundStyle(analysis.status.isFlagged ? analysis.status.color : ReviewToken.ink)
                            .kerning(-0.5)

                        Text(analysis.metricUnit)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(ReviewToken.slate)
                            .padding(.bottom, 2)
                    }

                    // Expand chevron
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(ReviewToken.slate.opacity(0.5))
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: isExpanded)
                        .padding(.leading, 14)
                }
                .padding(.vertical, 18)
                .padding(.horizontal, ReviewToken.pagePad)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Expanded content
            if isExpanded {
                DimensionDetail(analysis: analysis)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .top)),
                        removal: .opacity
                    ))
            }

            if !isLast {
                Divider()
                    .overlay(ReviewToken.ink.opacity(0.06))
                    .padding(.horizontal, ReviewToken.pagePad)
                    .padding(.leading, 18)
            }
        }
    }
}

// MARK: - Dimension Detail (expanded content)

struct DimensionDetail: View {
    let analysis: DimensionAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Inner container — inset, lighter background
            VStack(alignment: .leading, spacing: 24) {

                // Why it matters
                DetailSection(
                    eyebrow: "Why it matters",
                    eyebrowColor: ReviewToken.slate,
                    content: {
                        Text(analysis.whyItMatters)
                            .font(.system(.subheadline, weight: .regular))
                            .foregroundStyle(ReviewToken.slate)
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                )

                // Divider
                Rectangle()
                    .fill(ReviewToken.ink.opacity(0.05))
                    .frame(height: 1)

                // How to improve
                DetailSection(
                    eyebrow: "How to improve",
                    eyebrowColor: analysis.status.color,
                    content: {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(analysis.howToImprove.enumerated()), id: \.offset) { index, tip in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(index + 1)")
                                        .font(.system(size: 11, weight: .black, design: .monospaced))
                                        .foregroundStyle(analysis.status.color)
                                        .frame(width: 16, alignment: .leading)
                                        .padding(.top, 2)

                                    Text(tip)
                                        .font(.system(.subheadline, weight: .regular))
                                        .foregroundStyle(ReviewToken.ink)
                                        .lineSpacing(4)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                )

                // Example note (optional)
                if let note = analysis.exampleNote {
                    Rectangle()
                        .fill(ReviewToken.ink.opacity(0.05))
                        .frame(height: 1)

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "lightbulb")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(ReviewToken.amber)
                            .padding(.top, 2)

                        Text(note)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(ReviewToken.slate)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                            .italic()
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(ReviewToken.surface)
                    .shadow(color: ReviewToken.ink.opacity(0.04), radius: 6, x: 0, y: 2)
            )
            .padding(.horizontal, ReviewToken.pagePad)
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Detail Section Helper

struct DetailSection<Content: View>: View {
    let eyebrow: String
    let eyebrowColor: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(eyebrow.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(eyebrowColor)
                .kerning(0.8)

            content()
        }
    }
}

// MARK: - Preview

#Preview("Full Review") {
    NavigationStack {
        PitchReviewView(review: mockReview)
    }
}

#Preview("Navigate from Home") {
    NavigationStack {
        // Simulates tapping a row from HomepageView
        PitchReviewView(review: mockReview)
            .navigationTitle("")
    }
}
