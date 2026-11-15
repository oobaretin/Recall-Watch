import XCTest
@testable import RecallWatchCore

final class RecallMatcherTests: XCTestCase {
    func testStrongMatchWhenBrandAndProductOverlap() {
        let item = WatchlistItem(brand: "Acme Foods", productName: "Organic Peanut Butter")
        let recall = RecallRecord(
            id: "1",
            recallingFirm: "Acme Foods Inc",
            productDescription: "Organic Peanut Butter 16oz jars",
            reasonForRecall: "Salmonella",
            reportDate: "20250101",
            classification: "Class I",
            codeInfo: nil,
            distributionPattern: "US",
            status: "Ongoing"
        )

        let matches = RecallMatcher.matches(watchlist: [item], recalls: [recall])
        XCTAssertEqual(matches.count, 1)
        XCTAssertEqual(matches.first?.confidence, .strong)
    }

    func testNoMatchForUnrelatedRecall() {
        let item = WatchlistItem(brand: "Acme Foods", productName: "Oat Milk")
        let recall = RecallRecord(
            id: "2",
            recallingFirm: "Other Brand",
            productDescription: "Frozen chicken nuggets",
            reasonForRecall: "Foreign material",
            reportDate: "20250101",
            classification: "Class II",
            codeInfo: nil,
            distributionPattern: "US",
            status: "Ongoing"
        )

        let matches = RecallMatcher.matches(watchlist: [item], recalls: [recall])
        XCTAssertTrue(matches.isEmpty)
    }
}