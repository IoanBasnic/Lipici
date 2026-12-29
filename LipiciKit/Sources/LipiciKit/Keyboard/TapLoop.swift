import CoreGraphics
import Foundation
import os

/// Owns the event tap and does what `KeyRules` decides.
///
/// An instance is created, used and released on the keyboard thread only.
final class TapLoop {
    /// Marks the key presses that Lipici sends itself (KEY-14).
    static let signature: Int64 = 0x4C49_5049

    private let rules: OSAllocatedUnfairLock<KeyRules>
    private let send: (KeyCommand) -> Void
    private var port: CFMachPort?
    private var source: CFRunLoopSource?
    private var holdTimer: CFRunLoopTimer?
    private var healthTimer: CFRunLoopTimer?
    private var keptEvent: CGEvent?

    init(rules: OSAllocatedUnfairLock<KeyRules>, send: @escaping (KeyCommand) -> Void) {
        self.rules = rules
        self.send = send
    }

    // MARK: The event tap

    /// Asks macOS for the event tap. Returns false when the permission is missing.
    func attach() -> Bool {
        let callback: CGEventTapCallBack = { proxy, type, event, reference in
            guard let reference else { return Unmanaged.passUnretained(event) }
            let loop = Unmanaged<TapLoop>.fromOpaque(reference).takeUnretainedValue()
            let passes = loop.handle(type, event) { $0.tapPostEvent(proxy) }
            return passes ? Unmanaged.passUnretained(event) : nil
        }
        let mask = KeyEvent.watchedTypes.reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }

        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ), let source = CFMachPortCreateRunLoopSource(nil, port, 0) else { return false }

        self.port = port
        self.source = source
        CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        startHealthTimer()
        return true
    }

    func detach() {
        stopHoldTimer()
        if let healthTimer { CFRunLoopTimerInvalidate(healthTimer) }
        healthTimer = nil
        guard let port, let source else { return }
        CGEvent.tapEnable(tap: port, enable: false)
        CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
        CFMachPortInvalidate(port)
        self.port = nil
        self.source = nil
    }

    // MARK: Events

    /// Returns false when the current app must not get the event.
    /// `resend` puts an event into the stream right before this one.
    func handle(_ type: CGEventType, _ event: CGEvent, resend: (CGEvent) -> Void) -> Bool {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            recover()
            return true
        }
        guard event.getIntegerValueField(.eventSourceUserData) != Self.signature,
              let keyEvent = KeyEvent(type, event) else { return true }

        let answer = rules.withLock { $0.answer(to: keyEvent) }
        defer { answer.commands.forEach(send) }

        switch answer.delivery {
        case .pass:
            return true
        case .hide:
            return false
        case .keep:
            keptEvent = event.copy()
            startHoldTimer()
            return false
        case .sendKeptThenPass:
            stopHoldTimer()
            if let keptEvent { resend(keptEvent) }
            keptEvent = nil
            return true
        }
    }

    // MARK: Tap or hold

    private func startHoldTimer() {
        stopHoldTimer()
        let fireDate = CFAbsoluteTimeGetCurrent() + KeyRules.holdTime
        holdTimer = CFRunLoopTimerCreateWithHandler(nil, fireDate, 0, 0, 0) { [weak self] _ in
            self?.holdTimeIsUp()
        }
        CFRunLoopAddTimer(CFRunLoopGetCurrent(), holdTimer, .commonModes)
    }

    private func stopHoldTimer() {
        if let holdTimer { CFRunLoopTimerInvalidate(holdTimer) }
        holdTimer = nil
    }

    private func holdTimeIsUp() {
        holdTimer = nil
        let commands = rules.withLock { $0.holdTimeIsUp() }
        if !commands.isEmpty { keptEvent = nil }
        commands.forEach(send)
    }

    // MARK: Interruptions

    /// macOS normally says when it switches the event tap off, but not always, for example after sleep.
    private func startHealthTimer() {
        let interval = 5.0
        healthTimer = CFRunLoopTimerCreateWithHandler(
            nil, CFAbsoluteTimeGetCurrent() + interval, interval, 0, 0
        ) { [weak self] _ in
            if let port = self?.port, !CGEvent.tapIsEnabled(tap: port) { self?.recover() }
        }
        CFRunLoopTimerSetTolerance(healthTimer, interval / 2)
        CFRunLoopAddTimer(CFRunLoopGetCurrent(), healthTimer, .commonModes)
    }

    /// macOS switches an event tap off when it answers too late, or when the permission is gone.
    private func recover() {
        let answer = rules.withLock { $0.interrupted() }
        stopHoldTimer()
        if answer.delivery == .sendKeptThenPass, let keptEvent {
            // The place in the event stream is lost, so the event is sent as a new one.
            keptEvent.setIntegerValueField(.eventSourceUserData, value: Self.signature)
            keptEvent.post(tap: .cgSessionEventTap)
        }
        keptEvent = nil
        answer.commands.forEach(send)

        guard let port else { return }
        CGEvent.tapEnable(tap: port, enable: true)
        if !CGEvent.tapIsEnabled(tap: port) {
            send(.keyboardLost)
            CFRunLoopStop(CFRunLoopGetCurrent())
        }
    }
}
