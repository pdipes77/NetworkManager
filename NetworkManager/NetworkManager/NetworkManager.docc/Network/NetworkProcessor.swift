//
//  Untitled.swift
//  Food-Community
//
//  Created by Dipesh Pokhrel on 03/12/26.
//

import Foundation

final class NetworkProcessor {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func processRequest(request: NetworkRequest) async throws -> Data {
       
        var urlRequest = request.urlRequest
        
        if urlRequest.value(forHTTPHeaderField: "Accept") == nil {
            urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
            urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        }
    
        let (data, response) = try await session.data(for: urlRequest)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.failed
        }
        return data
    }
}
