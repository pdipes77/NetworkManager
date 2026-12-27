//
//  Untitled.swift
//  Food-Community
//
//  Created by Dipesh Pokhrel on 03/12/26.
//
import Foundation

final class NetworkRequest {
    let id: UUID
    let urlRequest: URLRequest
    var priority: NetworkRequestPriority
    var callback: AnyNetworkCallback?
    var retryCount: Int
    let maxRetries: Int
    var body : Data?
    /// When `false`, enqueueing a matching request removes older matching items already in `queue`.
    var allowsParallelDuplicates: Bool
    /// Optional custom key; defaults to "<METHOD>:<URL>" when `nil`.
    var deduplicationKey: String?

    var effectiveDeduplicationKey: String {
        if let deduplicationKey {
            return deduplicationKey
        }
        let method = (urlRequest.httpMethod ?? "GET").uppercased()
        let urlString = urlRequest.url?.absoluteString ?? ""
        return "\(method):\(urlString)"
    }

    init(
        id: UUID = UUID(),
        urlRequest: URLRequest,
        priority: NetworkRequestPriority = .medium,
        callback: AnyNetworkCallback? = nil,
        retryCount: Int = 0,
        maxRetries: Int = 0,
        allowsParallelDuplicates: Bool = true,
        deduplicationKey: String? = nil
    ) {
        
        self.id = id
        self.urlRequest = urlRequest
        self.priority = priority
        self.callback = callback
        self.retryCount = retryCount
        self.maxRetries = maxRetries
        self.allowsParallelDuplicates = allowsParallelDuplicates
        self.deduplicationKey = deduplicationKey
    }
}
