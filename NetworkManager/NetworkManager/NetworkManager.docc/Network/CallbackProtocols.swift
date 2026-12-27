//
//  CallbackProtocols.swift
//  Food-Community
//
//  Created by Dipesh Pokhrel on 03/12/26.
//

import Foundation

protocol CallbackProtocols {
    associatedtype Request
    associatedtype Response

    func requestResponse(request: NetworkRequest, response: Response)
}

struct AnyNetworkCallback {
    private let _onResponse: (NetworkRequest, Result<Data, Error>) -> Void

    init<C: CallbackProtocols>(_ callback: C) where C.Request == URLRequest, C.Response == Result<Data, Error> {
        self._onResponse = { request, result in
            callback.requestResponse(request: request, response: result)
        }
    }

    func send(request: NetworkRequest, response: Result<Data, Error>) {
        _onResponse(request, response)
    }
}
