import Foundation
import RecallWatchCore

enum FDAAPI {
    /// Food / dietary enforcement (includes many US consumer food recalls).
    private static let base = "https://api.fda.gov/food/enforcement.json"

    static func fetchRecentRecalls(limit: Int = 100) async throws -> [RecallRecord] {
        let urlString = "\(base)?limit=\(limit)&sort=report_date:desc"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(FDAResponse.self, from: data)
        return decoded.results.map { row in
            RecallRecord(
                id: row.recallNumber ?? UUID().uuidString,
                recallingFirm: row.recallingFirm,
                productDescription: row.productDescription,
                reasonForRecall: row.reasonForRecall,
                reportDate: row.reportDate,
                classification: row.classification,
                codeInfo: row.codeInfo,
                distributionPattern: row.distributionPattern,
                status: row.status
            )
        }
    }

    private struct FDAResponse: Decodable {
        let results: [FDARow]
    }

    private struct FDARow: Decodable {
        let recallNumber: String?
        let recallingFirm: String?
        let productDescription: String?
        let reasonForRecall: String?
        let reportDate: String?
        let classification: String?
        let codeInfo: String?
        let distributionPattern: String?
        let status: String?

        enum CodingKeys: String, CodingKey {
            case recallNumber = "recall_number"
            case recallingFirm = "recalling_firm"
            case productDescription = "product_description"
            case reasonForRecall = "reason_for_recall"
            case reportDate = "report_date"
            case classification
            case codeInfo = "code_info"
            case distributionPattern = "distribution_pattern"
            case status
        }
    }
}