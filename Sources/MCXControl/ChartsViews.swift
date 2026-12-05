import Charts
import MCXCore
import SwiftUI

struct ChartPoint: Identifiable { let id: Int; let minutes: Double; let volts: Double; let amps: Double; let temp: Double; let segment: String; let status: UInt8 }

func chartPoints(_ raw: [Sample], max n: Int = 1500) -> [ChartPoint] {
    guard let t0 = raw.first?.time else { return [] }
    return Analysis.chartSegments(raw, max: n).enumerated().map { i, p in
        let x = p.sample
        return ChartPoint(id: i, minutes: x.time.timeIntervalSince(t0) / 60, volts: Double(x.millivolts) / 1000, amps: Double(x.milliamps) / 1000, temp: x.temperature, segment: "\(p.segment)", status: x.status)
    }
}

private func phaseColor(_ s: UInt8) -> Color { s == 1 ? .blue : s == 2 ? .orange : .gray }

struct RunCharts: View, Equatable {
    let samples: [Sample]
    var height: CGFloat = 200
    /// Redraws for a new reading, not every time something else on the screen changes.
    static func == (a: RunCharts, b: RunCharts) -> Bool { a.height == b.height && a.samples.count == b.samples.count && a.samples.last?.time == b.samples.last?.time && a.samples.first?.time == b.samples.first?.time }
    @Local private var metric = "Voltage"
    @Local private var window = "All"
    /// Left edge of the visible part, in the chart's x units.
    @Local private var scrollX = 0.0
    /// Keeps a live chart on the newest reading until it's scrolled back.
    @Local private var following = true
    static let windows: [(name: String, minutes: Double?)] = [("All", nil), ("1 min", 1), ("5 min", 5), ("30 min", 30), ("60 min", 60), ("2 h", 120), ("4 h", 240)]
    var body: some View {
        let total = samples.count > 1 ? samples.last!.time.timeIntervalSince(samples.first!.time) / 60 : 0
        let shown = Self.windows.first { $0.name == window }?.minutes
        let scrolling = shown.map { $0 < total } ?? false
        // Enough points that a short window still shows detail, without drawing every reading of a long run.
        let p = chartPoints(samples, max: scrolling ? min(20000, max(1500, Int(300 * total / shown!))) : 1500)
        let hasTemperature = samples.contains { $0.temperature > 0 }
        // Long spans read better in hours than in hundreds of minutes.
        let inHours = (scrolling ? shown! : total) >= 120
        let unit = inHours ? 60.0 : 1
        let end = total / unit, length = (scrolling ? shown! : total) / unit
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Picker("Chart", selection: $metric) { ForEach(hasTemperature ? ["Voltage", "Current", "Temperature"] : ["Voltage", "Current"], id: \.self) { Text($0) } }
                    .pickerStyle(.segmented).labelsHidden().fixedSize()
                    .onChange(of: hasTemperature, initial: true) { if !hasTemperature && metric == "Temperature" { metric = "Voltage" } }
                Spacer()
                Picker("Show", selection: $window) { ForEach(Self.windows, id: \.name) { Text($0.name) } }
                    .pickerStyle(.menu).fixedSize()
                    .help("How much of the run the chart shows. A shorter window scrolls sideways and follows the newest reading.")
            }
            if p.isEmpty {
                ContentUnavailableView("No readings yet", systemImage: "chart.xyaxis.line", description: Text("The chart fills in once a run starts.")).frame(maxWidth: .infinity, minHeight: height)
            } else {
                let chart = Chart(p) { x in
                    LineMark(x: .value(inHours ? "Hours" : "Minutes", x.minutes / unit), y: .value(metric, value(x)), series: .value("Segment", x.segment))
                        .foregroundStyle(phaseColor(x.status))
                        // The charger's pulsed charge current packs the line tight, so a thin one keeps it from filling in solid.
                        .lineStyle(.init(lineWidth: metric == "Current" ? 0.75 : 2))
                }
                .chartXAxis { AxisMarks(values: .automatic(desiredCount: 10)) }
                .chartYScale(domain: .automatic(includesZero: metric == "Current"))
                .chartYAxisLabel(metric == "Voltage" ? "V" : metric == "Current" ? "A" : "°C")
                .chartXAxisLabel(inHours ? "Hours" : "Minutes")
                .frame(height: height)
                Group {
                    if scrolling {
                        chart.chartScrollableAxes(.horizontal)
                            .chartXVisibleDomain(length: length)
                            .chartXScale(domain: 0...end)
                            .chartScrollPosition(x: $scrollX)
                    } else { chart }
                }
                .onChange(of: window) { following = true; scrollX = max(0, end - length) }
                .onChange(of: scrolling, initial: true) { if following { scrollX = max(0, end - length) } }
                .onChange(of: end) { if following { scrollX = max(0, end - length) } }
                // Scrolling back stops following; scrolling to the end picks it up again.
                .onChange(of: scrollX) { following = scrollX + length >= end - length * 0.02 }
                HStack(spacing: 14) {
                    ForEach(legend(p), id: \.0) { name, color in
                        HStack(spacing: 5) { Capsule().fill(color).frame(width: 14, height: 3); Text(name) }
                    }
                }
                .font(.callout).foregroundStyle(.secondary)
            }
        }
    }
    private func legend(_ p: [ChartPoint]) -> [(String, Color)] {
        let seen = Set(p.map(\.status))
        var out: [(String, Color)] = []
        if seen.contains(1) { out.append(("Charge", phaseColor(1))) }
        if seen.contains(2) { out.append(("Discharge", phaseColor(2))) }
        if !seen.subtracting([1, 2]).isEmpty { out.append(("Rest or done", phaseColor(0))) }
        return out
    }
    private func value(_ x: ChartPoint) -> Double { metric == "Voltage" ? x.volts : metric == "Current" ? x.amps : x.temp }
}
