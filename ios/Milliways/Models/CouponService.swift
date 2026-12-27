//
//  CouponService.swift
//  Milliways
//

import Foundation

struct Coupon: Decodable {
    let name: String
    let percentOff: Int32
    let centsOff: Int32

    var isValid: Bool {
        (0...100).contains(percentOff) && centsOff >= 0
    }

    // The percentage comes off first, then the fixed amount
    func discountInCents(totalInCents: Int) -> Int {
        (totalInCents * Int(percentOff) + 50) / 100 + Int(centsOff)
    }
}

enum CouponResult {
    case found(Coupon)
    case unknown
    case failed
}

enum CouponService {
    private static let baseURL = "https://mobilewright.dev/samples/milliways/coupons/"
    private static let timeout: TimeInterval = 30
    private static let maxCodeLength = 20

    // nil unless the code is plain ASCII letters and digits, so nothing else ever reaches the URL.
    // Checked before uppercasing, which turns some other letters into ASCII ones (ß becomes SS).
    static func url(for code: String) -> URL? {
        guard (1...maxCodeLength).contains(code.count),
              code.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else {
            return nil
        }
        return URL(string: baseURL + code.uppercased() + ".json")
    }

    // A completion handler rather than async/await: mobilecli's network interception hooks this call
    static func fetch(_ url: URL, completion: @escaping @MainActor (CouponResult) -> Void) -> URLSessionDataTask {
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: timeout)
        let task = URLSession.shared.dataTask(with: request) { data, response, _ in
            let status = (response as? HTTPURLResponse)?.statusCode
            DispatchQueue.main.async {
                completion(result(status: status, data: data))
            }
        }
        task.resume()
        return task
    }

    private static func result(status: Int?, data: Data?) -> CouponResult {
        if status == 404 {
            return .unknown
        }
        guard status == 200,
              let data,
              let coupon = try? JSONDecoder().decode(Coupon.self, from: data),
              coupon.isValid else {
            return .failed
        }
        return .found(coupon)
    }
}
