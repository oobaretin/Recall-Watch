import Foundation

public struct WatchlistItem: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var barcode: String?
    public var brand: String
    public var productName: String
    public var addedAt: Date

    public init(
        id: UUID = UUID(),
        barcode: String? = nil,
        brand: String,
        productName: String,
        addedAt: Date = Date()
    ) {
        self.id = id
        self.barcode = barcode
        self.brand = brand
        self.productName = productName
        self.addedAt = addedAt
    }

    public var matchTokens: [String] {
        RecallMatcher.tokenize("\(brand) \(productName)")
    }
}

public enum MatchConfidence: String, Codable, Sendable {
    case strong
    case possible
}

public struct RecallRecord: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public let recallingFirm: String?
    public let productDescription: String?
    public let reasonForRecall: String?
    public let reportDate: String?
    public let classification: String?
    public let codeInfo: String?
    public let distributionPattern: String?
    public let status: String?

    public init(
        id: String,
        recallingFirm: String?,
        productDescription: String?,
        reasonForRecall: String?,
        reportDate: String?,
        classification: String?,
        codeInfo: String?,
        distributionPattern: String?,
        status: String?
    ) {
        self.id = id
        self.recallingFirm = recallingFirm
        self.productDescription = productDescription
        self.reasonForRecall = reasonForRecall
        self.reportDate = reportDate
        self.classification = classification
        self.codeInfo = codeInfo
        self.distributionPattern = distributionPattern
        self.status = status
    }
}

public struct RecallMatch: Equatable, Hashable, Codable, Sendable {
    public let watchlistItemID: UUID
    public let recall: RecallRecord
    public let confidence: MatchConfidence
    public let overlappingTokens: [String]

    public init(
        watchlistItemID: UUID,
        recall: RecallRecord,
        confidence: MatchConfidence,
        overlappingTokens: [String]
    ) {
        self.watchlistItemID = watchlistItemID
        self.recall = recall
        self.confidence = confidence
        self.overlappingTokens = overlappingTokens
    }
}