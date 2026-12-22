import Foundation

@MainActor
public protocol LocationScheduledTask: AnyObject {
    func cancel()
}

@MainActor
public protocol LocationTimeoutScheduling: AnyObject {
    func schedule(
        after duration: TimeInterval,
        action: @escaping @MainActor () -> Void
    ) -> any LocationScheduledTask
}

@MainActor
public final class TaskLocationTimeoutScheduler: LocationTimeoutScheduling {
    public init() {}

    public func schedule(
        after duration: TimeInterval,
        action: @escaping @MainActor () -> Void
    ) -> any LocationScheduledTask {
        TaskLocationScheduledTask(duration: duration, action: action)
    }
}

@MainActor
private final class TaskLocationScheduledTask: LocationScheduledTask {
    private var task: Task<Void, Never>?

    init(duration: TimeInterval, action: @escaping @MainActor () -> Void) {
        task = Task {
            do {
                try await Task.sleep(for: .seconds(duration))
            } catch {
                return
            }

            guard !Task.isCancelled else { return }
            action()
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
    }
}
