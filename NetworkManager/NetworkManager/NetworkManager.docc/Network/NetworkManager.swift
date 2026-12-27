// NetworkManager.swift
import Foundation

actor NetworkManager {
    private let maxConcurrentRequests: Int = 10
    private let enforceDuplicateRules: Bool
    private let authSession: any AuthSessionProviding

    private var isBlockingActive: Bool = false
    private var activeRequestsCount: Int = 0
    private let queue: RequestQueue
    private(set) var failedRequest: [NetworkRequest] = []

    init(
        queue: RequestQueue = RequestQueue(),
        enforceDuplicateRules: Bool = true,
        authSession: any AuthSessionProviding = AuthProvider()
    ) {
        self.queue = queue
        self.enforceDuplicateRules = enforceDuplicateRules
        self.authSession = authSession
    }

    private func currentTokensSnapshot() -> (accessToken: String?, refreshToken: String?) {
        (authSession.accessToken, authSession.refreshToken)
    }

    func enqueNetwork(item: NetworkRequest) async {
        if enforceDuplicateRules && !item.allowsParallelDuplicates {
            await queue.removeMatchingDuplicates(for: item)
        }
        await queue.enqueue(item)
        await drainQueue()
    }

    private func currentConcurrencyState() async -> (active: Int, isBlocking: Bool, remainingInQueue: Int) {
        let remaining = await queue.count
        return (activeRequestsCount, isBlockingActive, remaining)
    }

    private func drainQueue() async {
        guard !isBlockingActive else { return }

        while activeRequestsCount < maxConcurrentRequests {
            if let blocker = await queue.dequeueBlockerIfReady(activeRequestsCount: activeRequestsCount) {
                isBlockingActive = true
                activeRequestsCount += 1
                Task { [weak self] in
                    await self?.runRequest(blocker)
                }
                break
            }

            guard let nextRequest = await queue.dequeueNext() else { break }
            activeRequestsCount += 1
            Task { [weak self] in
                await self?.runRequest(nextRequest)
            }
        }
    }

    private func runRequest(_ request: NetworkRequest) async {
        do {
            let resolvedTokens = try await authSession.authenticateAndGetToken()
            var authorizedRequest = request.urlRequest
            authorizedRequest.setValue("Bearer \(resolvedTokens.accessToken)", forHTTPHeaderField: "Authorization")

            _ = currentTokensSnapshot()

            let processor = await NetworkProcessor()
            let data: Data = try await processor.processRequest(request: request)
            await handleResponse(for: request, result: .success(data))
        } catch {
            await handleResponse(for: request, result: .failure(error))
        }
    }

    private func handleResponse(for request: NetworkRequest, result: Result<Data, Error>) async {
        await request.callback?.send(request: request, response: result)

        activeRequestsCount = max(0, activeRequestsCount - 1)

        if request.priority == .blockOthers {
            isBlockingActive = false
        }

        if case .failure = result {
            await requeueOnFailure(request)
        }

        await drainQueue()
    }

    private func requeueOnFailure(_ request: NetworkRequest) async {
        request.retryCount += 1

        if !failedRequest.contains(where: { $0 === request }) {
            failedRequest.append(request)
        }

        if request.retryCount <= request.maxRetries {
            await queue.enqueue(request)
        }
    }
}
