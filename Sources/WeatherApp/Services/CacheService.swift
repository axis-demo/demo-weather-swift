import Foundation

// MARK: - CacheEntry

private struct CacheEntry<V> {
    let value: V
    let expiresAt: Date

    var isExpired: Bool {
        return Date() > expiresAt
    }
}

// MARK: - CacheService

final class CacheService<Key: Hashable, Value> {
    private var store: [Key: CacheEntry<Value>] = [:]
    private let ttl: TimeInterval
    private let lock = NSLock()

    /// Maximum number of entries before LRU eviction runs.
    private let maxCapacity: Int
    private var accessOrder: [Key] = []

    init(ttl: TimeInterval = 300, maxCapacity: Int = 128) {
        self.ttl = ttl
        self.maxCapacity = maxCapacity
    }

    // MARK: - Public API

    func get(_ key: Key) -> Value? {
        lock.lock()
        defer { lock.unlock() }

        guard let entry = store[key] else { return nil }
        if entry.isExpired {
            store.removeValue(forKey: key)
            accessOrder.removeAll { $0 == key }
            return nil
        }
        recordAccess(key)
        return entry.value
    }

    func set(_ key: Key, value: Value) {
        lock.lock()
        defer { lock.unlock() }

        let entry = CacheEntry(value: value, expiresAt: Date().addingTimeInterval(ttl))
        store[key] = entry
        recordAccess(key)
        evictIfNeeded()
    }

    func remove(_ key: Key) {
        lock.lock()
        defer { lock.unlock() }

        store.removeValue(forKey: key)
        accessOrder.removeAll { $0 == key }
    }

    func flush() {
        lock.lock()
        defer { lock.unlock() }

        store.removeAll()
        accessOrder.removeAll()
    }

    func purgeExpired() {
        lock.lock()
        defer { lock.unlock() }

        let expiredKeys = store.filter { $0.value.isExpired }.map(\.key)
        for key in expiredKeys {
            store.removeValue(forKey: key)
            accessOrder.removeAll { $0 == key }
        }
    }

    var count: Int {
        lock.lock()
        defer { lock.unlock() }
        return store.count
    }

    var isEmpty: Bool {
        return count == 0
    }

    func contains(_ key: Key) -> Bool {
        return get(key) != nil
    }

    // MARK: - Stats

    struct Stats {
        let totalEntries: Int
        let expiredEntries: Int
        let liveEntries: Int
        let oldestEntry: Date?
        let newestEntry: Date?
    }

    func stats() -> Stats {
        lock.lock()
        defer { lock.unlock() }

        let allEntries = store.values
        let expired = allEntries.filter(\.isExpired)
        let live = allEntries.filter { !$0.isExpired }
        let expirations = live.map(\.expiresAt)

        return Stats(
            totalEntries: allEntries.count,
            expiredEntries: expired.count,
            liveEntries: live.count,
            oldestEntry: expirations.min(),
            newestEntry: expirations.max()
        )
    }

    // MARK: - Private

    private func recordAccess(_ key: Key) {
        accessOrder.removeAll { $0 == key }
        accessOrder.append(key)
    }

    private func evictIfNeeded() {
        guard store.count > maxCapacity else { return }
        // Evict least recently used
        let toEvict = accessOrder.prefix(store.count - maxCapacity)
        for key in toEvict {
            store.removeValue(forKey: key)
        }
        accessOrder.removeFirst(toEvict.count)
    }
}
