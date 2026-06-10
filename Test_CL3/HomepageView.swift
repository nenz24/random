import SwiftUI

// MARK: - Design Tokens

private enum Token {
    // Color
    static let ink      = Color(red: 0.051, green: 0.059, blue: 0.078)   // #0D0F14
    static let slate    = Color(red: 0.420, green: 0.447, blue: 0.502)   // #6B7280
    static let canvas   = Color(red: 0.969, green: 0.969, blue: 0.976)   // #F7F7F9
    static let surface  = Color.white
    static let signal   = Color(red: 0.102, green: 0.337, blue: 0.859)   // #1A56DB
    static let ember    = Color(red: 0.910, green: 0.251, blue: 0.251)   // #E84040
    static let sage     = Color(red: 0.086, green: 0.663, blue: 0.478)   // #16A97A

    // Spacing
    static let pagePad: CGFloat  = 24
    static let sectionGap: CGFloat = 40

    // Radius
    static let radiusS: CGFloat  = 10
    static let radiusM: CGFloat  = 16
    static let radiusL: CGFloat  = 24
}

// MARK: - Mock Models

enum FeedbackStatus {
    case alert(dimension: String, headline: String, body: String, metric: String, unit: String)
    case clear(headline: String, body: String)
    case empty
}

struct Recording: Identifiable {
    let id = UUID()
    let title: String
    let date: Date
    let durationSeconds: Int
    let flags: [SpeechFlag]
}

enum SpeechFlag: String {
    case intonation   = "Intonation"
    case articulation = "Articulation"
    case pace         = "Pace"
    case volume       = "Volume"
    case fillerWords  = "Filler Words"
}

// MARK: - Mock Data

private let mockStatus: FeedbackStatus = .alert(
    dimension:  "Pace",
    headline:   "Slow down.",
    body:       "You averaged 189 WPM across your last three recordings. Audiences lose comprehension above 160. The fix is deliberate pausing, not speaking slower.",
    metric:     "189",
    unit:       "WPM"
)

private let mockRecordings: [Recording] = {
    let cal = Calendar.current
    let now = Date()
    return [
        Recording(
            title: "Investor Intro",
            date:  cal.date(byAdding: .day, value: -1, to: now)!,
            durationSeconds: 312,
            flags: [.pace, .articulation, .intonation, .volume]
        ),
        Recording(
            title: "Product Demo",
            date:  cal.date(byAdding: .day, value: -3, to: now)!,
            durationSeconds: 488,
            flags: [.volume]
        ),
        Recording(
            title: "Elevator Pitch",
            date:  cal.date(byAdding: .day, value: -6, to: now)!,
            durationSeconds: 97,
            flags: [.intonation, .fillerWords]
        ),
        Recording(
            title: "Seed Round Deck",
            date:  cal.date(byAdding: .day, value: -9, to: now)!,
            durationSeconds: 540,
            flags: []
        ),
    ]
}()

// MARK: - Homepage

struct HomepageView: View {
    @State private var recordSheetPresented = false
    @State private var heroAppeared = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Token.canvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {

                        // ── Hero Feedback Band ──────────────────────────────
                        FeedbackHeroBand(status: mockStatus, appeared: $heroAppeared)
                            .padding(.top, 4)

                        // ── Divider ─────────────────────────────────────────
                        Divider()
                            .overlay(Token.ink.opacity(0.07))
                            .padding(.top, Token.sectionGap)

                        // ── History ─────────────────────────────────────────
                        HistoryBand(recordings: mockRecordings)
                            .padding(.top, Token.sectionGap)

                        Spacer().frame(height: 120)
                    }
                    .padding(.horizontal, Token.pagePad)
                }
                .onAppear {
                    withAnimation(.easeOut(duration: 0.55).delay(0.15)) {
                        heroAppeared = true
                    }
                }

                // ── Record CTA ───────────────────────────────────────────
                RecordCTA(action: { recordSheetPresented = true })
                    .padding(.bottom, 32)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Text("PitchUp")
                .font(.system(.callout, design: .default, weight: .black))
                .foregroundStyle(Token.ink)
                .kerning(-0.3)
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                // profile
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 19, weight: .light))
                    .foregroundStyle(Token.slate)
            }
        }
    }
}

// MARK: - Feedback Hero Band

struct FeedbackHeroBand: View {
    let status: FeedbackStatus
    @Binding var appeared: Bool

    var body: some View {
        switch status {

        case .alert(let dimension, let headline, let body, let metric, let unit):
            AlertHero(
                dimension: dimension,
                headline: headline,
                description: body,
                metric: metric,
                unit: unit,
                appeared: appeared
            )

        case .clear(let headline, let body):
            ClearHero(headline: headline, description: body, appeared: appeared)

        case .empty:
            EmptyHero(appeared: appeared)
        }
    }
}

// MARK: - Alert Hero

struct AlertHero: View {
    let dimension: String
    let headline: String
    let description: String
    let metric: String
    let unit: String
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Eyebrow
            HStack(spacing: 6) {
                Circle()
                    .fill(Token.ember)
                    .frame(width: 7, height: 7)
                Text("Focus Area · \(dimension)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Token.ember)
                    .kerning(0.6)
                    .textCase(.uppercase)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 6)
            .padding(.top, 32)

            // Big Metric
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text(metric)
                    .font(.system(size: 80, weight: .black, design: .default))
                    .foregroundStyle(Token.ink)
                    .kerning(-4)
                    .contentTransition(.numericText())

                Text(unit)
                    .font(.system(size: 22, weight: .semibold, design: .default))
                    .foregroundStyle(Token.slate)
                    .padding(.bottom, 10)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 14)
            .padding(.top, 6)

            // Headline
            Text(headline)
                .font(.system(size: 34, weight: .black, design: .default))
                .foregroundStyle(Token.ink)
                .kerning(-1.2)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

            // Description
            Text(description)
                .font(.system(.subheadline, design: .default, weight: .regular))
                .foregroundStyle(Token.slate)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(appeared ? 1 : 0)
                .padding(.top, 12)

            // Ember accent rule
            Rectangle()
                .fill(Token.ember)
                .frame(height: 3)
                .frame(maxWidth: appeared ? .infinity : 0, alignment: .leading)
                .padding(.top, 28)
                .animation(.easeOut(duration: 0.7).delay(0.3), value: appeared)
        }
    }
}

// MARK: - Clear Hero

struct ClearHero: View {
    let headline: String
    let description: String
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Circle()
                    .fill(Token.sage)
                    .frame(width: 7, height: 7)
                Text("On Track")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Token.sage)
                    .kerning(0.6)
                    .textCase(.uppercase)
            }
            .opacity(appeared ? 1 : 0)
            .padding(.top, 32)

            Text(headline)
                .font(.system(size: 40, weight: .black, design: .default))
                .foregroundStyle(Token.ink)
                .kerning(-1.5)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)
                .padding(.top, 10)

            Text(description)
                .font(.system(.subheadline, weight: .regular))
                .foregroundStyle(Token.slate)
                .lineSpacing(5)
                .opacity(appeared ? 1 : 0)
                .padding(.top, 12)

            Rectangle()
                .fill(Token.sage)
                .frame(height: 3)
                .frame(maxWidth: appeared ? .infinity : 0, alignment: .leading)
                .padding(.top, 28)
                .animation(.easeOut(duration: 0.7).delay(0.3), value: appeared)
        }
    }
}

// MARK: - Empty Hero

struct EmptyHero: View {
    let appeared: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Ready\nwhen you are.")
                .font(.system(size: 40, weight: .black, design: .default))
                .foregroundStyle(Token.ink)
                .kerning(-1.5)
                .lineSpacing(2)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)
                .padding(.top, 36)

            Text("Record your first pitch. We'll analyze your pace, intonation, articulation, and filler word usage — then tell you exactly what to fix.")
                .font(.system(.subheadline, weight: .regular))
                .foregroundStyle(Token.slate)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(appeared ? 1 : 0)
                .padding(.top, 16)

            Rectangle()
                .fill(Token.signal.opacity(0.3))
                .frame(height: 2)
                .frame(maxWidth: appeared ? .infinity : 0, alignment: .leading)
                .padding(.top, 28)
                .animation(.easeOut(duration: 0.7).delay(0.3), value: appeared)
        }
    }
}

// MARK: - History Band

struct HistoryBand: View {
    let recordings: [Recording]
    private let displayCount = 4

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Section header
            HStack(alignment: .firstTextBaseline) {
                Text("Recent")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Token.slate)
                    .kerning(0.4)
                    .textCase(.uppercase)

                Spacer()

                Button {
                    // navigate to full history
                } label: {
                    Text("All recordings")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Token.signal)
                }
            }

            if recordings.isEmpty {
                Text("No recordings yet.")
                    .font(.system(.callout, weight: .regular))
                    .foregroundStyle(Token.slate.opacity(0.6))
                    .padding(.top, 28)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(recordings.prefix(displayCount).enumerated()), id: \.element.id) { index, rec in
                        RecordingRow(recording: rec, isLast: index == min(displayCount, recordings.count) - 1)
                    }
                }
                .padding(.top, 20)
            }
        }
    }
}

// MARK: - Recording Row

struct RecordingRow: View {
    let recording: Recording
    let isLast: Bool

    private var formattedDate: String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f.localizedString(for: recording.date, relativeTo: Date())
    }

    private var formattedDuration: String {
        let m = recording.durationSeconds / 60
        let s = recording.durationSeconds % 60
        return String(format: "%d:%02d", m, s)
    }

    var body: some View {
        Button {
            // navigate to review
        } label: {
            VStack(spacing: 0) {
                HStack(alignment: .center, spacing: 0) {

                    // Status indicator
                    Rectangle()
                        .fill(recording.flags.isEmpty ? Token.sage : Token.ember)
                        .frame(width: 2, height: 44)
                        .cornerRadius(1)
                        .padding(.trailing, 16)

                    // Info
                    VStack(alignment: .leading, spacing: 4) {
                        Text(recording.title)
                            .font(.system(.callout, design: .default, weight: .semibold))
                            .foregroundStyle(Token.ink)
                            .lineLimit(1)

                        if recording.flags.isEmpty {
                            Text("No issues found")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundStyle(Token.sage)
                        } else {
                            // Flags as inline text, not pills
                            Text(recording.flags.map(\.rawValue).joined(separator: "  ·  "))
                                .font(.system(size: 12, weight: .regular))
                                .foregroundStyle(Token.ember.opacity(0.8))
                                .lineLimit(1)
                        }
                    }

                    Spacer()

                    // Right side: duration + date + chevron
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(formattedDuration)
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                            .foregroundStyle(Token.ink)

                        Text(formattedDate)
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(Token.slate)
                    }

                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Token.slate.opacity(0.5))
                        .padding(.leading, 12)
                }
                .padding(.vertical, 18)

                if !isLast {
                    Divider()
                        .overlay(Token.ink.opacity(0.06))
                        .padding(.leading, 18)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Record CTA

struct RecordCTA: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Mic icon with subtle container
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.18))
                        .frame(width: 36, height: 36)
                    Image(systemName: "mic.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                }

                Text("Start Recording")
                    .font(.system(.callout, design: .default, weight: .bold))
                    .foregroundStyle(.white)
                    .kerning(0.1)

                Spacer()

                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: Token.radiusM, style: .continuous)
                    .fill(Token.ink)
            )
            .padding(.horizontal, Token.pagePad)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("With Alert") {
    HomepageView()
}

#Preview("Empty State") {
    // Swap the mock status to .empty to preview
    NavigationStack {
        ZStack(alignment: .bottom) {
            Token.canvas.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    EmptyHero(appeared: true)
                        .padding(.horizontal, Token.pagePad)
                        .padding(.top, 4)
                }
                Spacer().frame(height: 120)
            }
            RecordCTA(action: {})
                .padding(.bottom, 32)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Text("PitchUp")
                    .font(.system(.callout, design: .default, weight: .black))
                    .foregroundStyle(Token.ink)
                    .kerning(-0.3)
            }
        }
    }
}
