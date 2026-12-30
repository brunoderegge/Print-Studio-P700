import SwiftUI
import AppKit

// MARK: - A print's settings in plain words

enum PrintDetails {
    static let fileName = "print-details.txt"

    /// Label and value for everything that was recorded about a print, in the order it is shown.
    /// Settings that an older version of the app did not save yet are marked as not recorded.
    static func rows(_ r: PrintRecord, useCM: Bool) -> [(String, String)] {
        let s = r.settings ?? [:]
        let missing = "Not recorded"
        func onOff(_ key: String) -> String { s[key].map { $0 == "1" ? "On" : "Off" } ?? missing }
        func number(_ v: Double) -> String { String(format: useCM ? "%.1f" : "%.2f", v * (useCM ? 2.54 : 1)) }
        func signed(_ key: String) -> String {
            guard let v = s[key].flatMap({ Double($0) }) else { return missing }
            let n = Int(v.rounded())
            return n == 0 ? "0" : String(format: "%+d", n)
        }
        let unit = useCM ? "cm" : "in"

        var layout = LayoutMode(rawValue: r.mode)?.label ?? r.mode
        if r.mode == LayoutMode.half.rawValue, let h = s["half"].flatMap({ HalfPosition(rawValue: $0) }) {
            layout += ", \(h.label.lowercased())"
        }
        if r.mode == LayoutMode.custom.rawValue, let k = s["customScale"].flatMap({ Double($0) }) {
            layout += ", \(Int((k * 100).rounded()))%"
        }
        var size = missing
        if let w = s["printW"].flatMap({ Double($0) }), let h = s["printH"].flatMap({ Double($0) }) {
            size = "\(number(w)) × \(number(h)) \(unit)"
        }

        var out: [(String, String)] = [
            ("Paper", r.paper),
            ("Printer media", P700.mediaName(r.mediaCode)),
            ("Black ink", r.blackInk),
            ("Sheet", SheetSize.all.first(where: { $0.id == r.sheetID })?.label ?? r.sheetID),
            ("Layout", layout),
            ("Photo size", size),
            ("Border", s["border"].flatMap { Double($0) }.map { "\(number($0)) \(unit)" } ?? missing),
            ("Copies", String(r.copies)),
            ("Color setting", s["intent"].flatMap { Intent(rawValue: $0) }?.label ?? missing),
            ("Black point compensation", onOff("blackPoint")),
            ("Brightness", signed("brightness")),
            ("Contrast", signed("contrast")),
            ("Saturation", signed("saturation")),
            ("Print quality", s["quality"].flatMap { PrintQuality(rawValue: $0) }?.label ?? missing),
            ("Front feed", onOff("frontFeed")),
            ("Black Enhance Overcoat", onOff("overcoat")),
            ("Gloss Smoothing", onOff("glossSmooth")),
            ("Bottom edge priority", onOff("bottomEdge")),
            ("Printing direction", s["highSpeed"].map { $0 == "1" ? "Both (high speed)" : "One" } ?? missing),
        ]
        if let levels = r.inkLevels {
            out.append(("Ink before printing", zip(Ink.names, levels).map { "\($0) \($1 < 0 ? "?" : "\($1)%")" }.joined(separator: ", ")))
        }
        return out
    }

    static func text(_ r: PrintRecord, useCM: Bool) -> String {
        var lines = [r.title, "Printed " + r.date.formatted(date: .long, time: .shortened), ""]
        let all = rows(r, useCM: useCM)
        let width = (all.map { $0.0.count }.max() ?? 0) + 2
        lines += all.map { ($0.0 + ":").padding(toLength: width, withPad: " ", startingAt: 0) + $0.1 }
        let stars = r.rating ?? 0
        lines += ["", "Rating: " + (stars > 0 ? "\(stars) of 5" : "none yet"), "", "Notes:", r.notes ?? ""]
        return lines.joined(separator: "\n") + "\n"
    }

    /// Puts a readable copy of the details next to the saved photo. Only writes inside the history folder.
    static func write(_ r: PrintRecord) {
        guard let f = r.folder else { return }
        let dir = URL(fileURLWithPath: f)
        guard dir.standardizedFileURL.path.hasPrefix(PrintStats.historyRoot.standardizedFileURL.path + "/"),
              FileManager.default.fileExists(atPath: dir.path) else { return }
        let cm = UserDefaults.standard.bool(forKey: "useCM")
        try? text(r, useCM: cm).write(to: dir.appendingPathComponent(fileName), atomically: true, encoding: .utf8)
    }
}

// MARK: - Details window

struct PrintDetailsSheet: View {
    @EnvironmentObject var s: AppState
    @ObservedObject var stats = PrintStats.shared
    @Environment(\.dismiss) private var dismiss
    let record: PrintRecord
    let thumb: NSImage?
    @ViewState private var rating = 0
    @ViewState private var notes = ""
    @ViewState private var loaded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 16) {
                if let t = thumb {
                    Image(nsImage: t).resizable().scaledToFit().frame(width: 200, height: 150)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(record.title).font(.title3.weight(.semibold)).lineLimit(2)
                    Text(record.date.formatted(date: .long, time: .shortened))
                        .font(.callout).foregroundStyle(.secondary)
                    HStack(spacing: 4) {
                        ForEach(1...5, id: \.self) { n in
                            Button { rating = rating == n ? 0 : n } label: {
                                Image(systemName: n <= rating ? "star.fill" : "star")
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(s.palette.accent)
                            .accessibilityLabel("\(n) of 5 stars")
                        }
                    }
                    .help("Click the same star again to clear the rating")
                }
                Spacer(minLength: 0)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(PrintDetails.rows(record, useCM: s.useCM), id: \.0) { row in
                        HStack(alignment: .top) {
                            Text(row.0).foregroundStyle(.secondary).frame(width: 210, alignment: .leading)
                            Text(row.1).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                    }
                }
                .font(.callout)
            }
            .frame(height: 300)
            Text("Notes").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            TextEditor(text: $notes)
                .font(.body)
                .frame(height: 90)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.secondary.opacity(0.4)))
            HStack {
                Text("Also saved as \(PrintDetails.fileName) next to the photo.")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        .frame(width: 600)
        .onAppear {
            guard !loaded else { return }
            rating = record.rating ?? 0
            notes = record.notes ?? ""
            loaded = true
        }
        // Saved however the window is closed, so notes are never lost.
        .onDisappear { if loaded { stats.saveReview(record.id, rating: rating, notes: notes) } }
    }
}
