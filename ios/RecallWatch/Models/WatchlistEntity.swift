import Foundation
import RecallWatchCore
import SwiftData

@Model
final class WatchlistEntity {
    @Attribute(.unique) var id: UUID
    var barcode: String?
    var brand: String
    var productName: String
    var addedAt: Date

    init(
        id: UUID = UUID(),
        barcode: String?,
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

    convenience init(from item: WatchlistItem) {
        self.init(
            id: item.id,
            barcode: item.barcode,
            brand: item.brand,
            productName: item.productName,
            addedAt: item.addedAt
        )
    }

    func toDomain() -> WatchlistItem {
        WatchlistItem(
            id: id,
            barcode: barcode,
            brand: brand,
            productName: productName,
            addedAt: addedAt
        )
    }
}