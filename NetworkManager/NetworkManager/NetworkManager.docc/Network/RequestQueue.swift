// RequestQueue.swift
import Foundation

actor RequestQueue {
    private var items: [NetworkRequest] = []

    var count: Int {
        items.count
    }

    func enqueue(_ request: NetworkRequest) {
        items.append(request)
    }

    func dequeueNext() -> NetworkRequest? {
        guard !items.isEmpty else { return nil }
        return items.removeFirst()
    }

    func containsBlocker() -> Bool {
        items.contains { $0.priority == .blockOthers }
    }

    /// Atomically checks for a `.blockOthers` request and dequeues it only when no other requests are active.
    func dequeueBlockerIfReady(activeRequestsCount: Int) -> NetworkRequest? {
        guard activeRequestsCount == 0 else { return nil }
        guard let index = items.firstIndex(where: { $0.priority == .blockOthers }) else {
            return nil
        }
        return items.remove(at: index)
    }

    func removeMatchingDuplicates(for item: NetworkRequest) {
        items.removeAll { existing in
            existing.id == item.id
        }
    }
}
