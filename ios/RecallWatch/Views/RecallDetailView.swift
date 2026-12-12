import SwiftUI
import RecallWatchCore

struct RecallDetailView: View {
    private static let openFDAURL = URL(string: "https://open.fda.gov/")!

    let match: RecallMatch
    let item: WatchlistItem?

    var body: some View {
        List {
            if let item {
                Section("Your item") {
                    LabeledContent("Brand", value: item.brand)
                    LabeledContent("Product", value: item.productName)
                    if let code = item.barcode {
                        LabeledContent("UPC", value: code)
                    }
                }
            }

            Section("FDA enforcement") {
                LabeledContent("Firm", value: match.recall.recallingFirm ?? "—")
                LabeledContent("Report date", value: formattedDate(match.recall.reportDate))
                LabeledContent("Class", value: match.recall.classification ?? "—")
                LabeledContent("Status", value: match.recall.status ?? "—")
            }

            if let reason = match.recall.reasonForRecall {
                Section("Reason") {
                    Text(reason)
                }
            }

            if let distribution = match.recall.distributionPattern {
                Section("Distribution") {
                    Text(distribution)
                }
            }

            if !match.overlappingTokens.isEmpty {
                Section("Matched keywords") {
                    Text(match.overlappingTokens.joined(separator: ", "))
                        .font(.footnote)
                }
            }

            Section {
                Link("Search on openFDA", destination: Self.openFDAURL)
                Text("Confirm with the manufacturer and FDA before discarding or consuming products.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Recall detail")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func formattedDate(_ raw: String?) -> String {
        guard let raw, raw.count == 8 else { return raw ?? "—" }
        let year = raw.prefix(4)
        let month = raw.dropFirst(4).prefix(2)
        let day = raw.suffix(2)
        return "\(month)/\(day)/\(year)"
    }
}