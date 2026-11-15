import Foundation

struct OpenFoodFactsProduct: Decodable {
    let code: String?
    let productName: String?
    let brands: String?
    let imageURL: String?

    enum CodingKeys: String, CodingKey {
        case code
        case productName = "product_name"
        case brands
        case imageURL = "image_url"
    }

    var displayBrand: String {
        let trimmed = brands?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? "Unknown brand" : trimmed.components(separatedBy: ",").first?.trimmingCharacters(in: .whitespaces) ?? trimmed
    }

    var displayName: String {
        let name = productName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return name.isEmpty ? "Unknown product" : name
    }
}

struct OpenFoodFactsResponse: Decodable {
    let status: Int
    let product: OpenFoodFactsProduct?
}

enum OpenFoodFactsAPI {
    static func fetchProduct(barcode: String) async throws -> OpenFoodFactsProduct {
        guard let url = URL(string: "https://world.openfoodfacts.org/api/v2/product/\(barcode).json") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("RecallWatch/1.0 (iOS; contact: developer)", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(OpenFoodFactsResponse.self, from: data)
        guard decoded.status == 1, let product = decoded.product else {
            throw OpenFoodFactsError.notFound
        }
        return product
    }

    enum OpenFoodFactsError: LocalizedError {
        case notFound

        var errorDescription: String? {
            switch self {
            case .notFound: return "No product found for this barcode in Open Food Facts."
            }
        }
    }
}