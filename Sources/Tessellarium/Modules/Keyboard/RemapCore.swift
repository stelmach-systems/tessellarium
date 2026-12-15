import Foundation

/// The rules that apply in one app, in a shape that is fast to look up on every key press.
struct CompiledRules: Equatable {
    struct Output: Equatable {
        /// nil switches the key off.
        var combo: KeyCombo?
        var hold: Bool
    }

    var remaps: [KeyCombo: Output] = [:]
    var taps: [RemapModifierKey: KeyCombo] = [:]
    /// Which physical modifier acts as which. Only keys that change are listed.
    var swaps: [PhysicalModifier: PhysicalModifier] = [:]

    struct ShortcutModifier: Equatable {
        var from: KeyModifiers
        var to: KeyModifiers
        var keys: Set<UInt16>
    }
    var shortcutModifier: ShortcutModifier?

    var isEmpty: Bool { remaps.isEmpty && taps.isEmpty && swaps.isEmpty && shortcutModifier == nil }

    /// Groups are read top to bottom; the first rule for a shortcut wins.
    init(groups: [KeyRuleGroup], bundleID: String?) {
        for group in groups where group.applies(to: bundleID) {
            for rule in group.rules where rule.enabled {
                switch rule.kind {
                case let .remap(from, to):
                    if remaps[from] == nil {
                        remaps[from] = Output(combo: to, hold: rule.holdModifiers && to != nil)
                    }
                case let .modifierTap(key, to):
                    if taps[key] == nil { taps[key] = to }
                case let .shortcutModifier(from, to, except):
                    if shortcutModifier == nil && from != to {
                        shortcutModifier = ShortcutModifier(from: from.flag, to: to.flag,
                                                            keys: KeyCodes.typing.subtracting(except))
                    }
                case let .swap(a, b, side):
                    guard a != b else { continue }
                    for left in [true, false] {
                        if side == .left && !left { continue }
                        if side == .right && left { continue }
                        let pa = PhysicalModifier.of(a, left: left)
                        let pb = PhysicalModifier.of(b, left: left)
                        // A key already swapped by an earlier rule keeps that swap.
                        if swaps[pa] == nil && swaps[pb] == nil {
                            swaps[pa] = pb
                            swaps[pb] = pa
                        }
                    }
                }
            }
        }
    }

    init() {}
}

/// One keyboard or mouse event as the remapper sees it.
struct KeyInput: Equatable {
    enum Kind: Equatable { case keyDown, keyUp, flagsChanged, mouse }

    var kind: Kind
    var keyCode: UInt16 = 0
    var flags: UInt64 = 0
    var isRepeat = false
    /// Seconds, any monotonic clock.
    var time: TimeInterval = 0
}

/// An event the remapper wants to create.
struct SyntheticKey: Equatable {
    enum Kind: Equatable { case down, up, flags }

    var kind: Kind
    var keyCode: UInt16
    var flags: UInt64
    var isRepeat = false
}

struct RemapResult: Equatable {
    enum Disposition: Equatable {
        /// Let the event through untouched.
        case pass
        /// Same event, new modifier flags (mouse clicks, keys under a modifier swap).
        case setFlags(UInt64)
        /// A modifier key event that now stands for another modifier.
        case setModifier(keyCode: UInt16, flags: UInt64)
        /// Replace with a freshly made key event (so its characters match the new key).
        case replace(SyntheticKey)
        /// Swallow the event.
        case drop
    }

    var disposition: Disposition = .pass
    /// Posted right after the tap, in this order. Used together with `.drop`.
    var post: [SyntheticKey] = []
    /// Posted a moment later, after the current event has gone through (modifier taps).
    var postLater: [SyntheticKey] = []

    static let pass = RemapResult()
}

/// The remapping state machine. Pure logic, no CoreGraphics, so it can be unit tested.
/// Rules always match the keys the user physically pressed; a modifier swap applies
/// only to events no rule claimed.
struct RemapCore {
    var rules = CompiledRules()
    /// How long a lone modifier may be held and still count as a tap.
    var tapTimeout: TimeInterval = 0.5

    /// Keys whose key-down was remapped, so the key-up goes out as the same key.
    private var held: [UInt16: KeyCombo?] = [:]
    /// Output modifiers kept down while the input modifiers are held (app switcher).
    private var latch: (source: KeyModifiers, output: KeyModifiers)?
    private var tapCandidate: (key: RemapModifierKey, time: TimeInterval)?

    init(rules: CompiledRules = CompiledRules()) {
        self.rules = rules
    }

    var isLatched: Bool { latch != nil }

    mutating func process(_ e: KeyInput) -> RemapResult {
        switch e.kind {
        case .keyDown: return keyDown(e)
        case .keyUp: return keyUp(e)
        case .flagsChanged: return flagsChanged(e)
        case .mouse:
            tapCandidate = nil
            if let latch { return RemapResult(disposition: .setFlags(e.flags | latch.output.eventFlags)) }
            return swappedFlagsResult(e.flags)
        }
    }

    // MARK: Keys

    private mutating func keyDown(_ e: KeyInput) -> RemapResult {
        tapCandidate = nil
        let physical = KeyModifiers(eventFlags: e.flags)
        let lock = e.flags & EventFlagBits.alphaShift

        if let rule = rules.remaps[KeyCombo(e.keyCode, physical)] {
            held[e.keyCode] = .some(rule.combo)
            guard let to = rule.combo else { return RemapResult(disposition: .drop) }
            let out = SyntheticKey(kind: .down, keyCode: to.keyCode, flags: flags(for: to) | lock, isRepeat: e.isRepeat)

            if rule.hold {
                let holdMods = to.modifiers.subtracting(.shift)
                if latch == nil && !holdMods.isEmpty {
                    latch = (source: physical.subtracting(.shift), output: holdMods)
                    // Press the held modifiers first, then the key, in this order.
                    var post = modifierPresses(holdMods)
                    post.append(out)
                    return RemapResult(disposition: .drop, post: post)
                }
            }
            return RemapResult(disposition: .replace(out))
        }

        // Ctrl + letter → ⌘ + letter. Only Ctrl or Ctrl+Shift, so ⌃⌥ shortcuts (Zones) stay as they are.
        if latch == nil, let general = rules.shortcutModifier, physical.contains(general.from),
           physical.isSubset(of: general.from.union(.shift)), general.keys.contains(e.keyCode) {
            let combo = KeyCombo(e.keyCode, physical.subtracting(general.from).union(general.to))
            held[e.keyCode] = .some(combo)
            return RemapResult(disposition: .replace(SyntheticKey(kind: .down, keyCode: combo.keyCode,
                                                                  flags: flags(for: combo) | lock, isRepeat: e.isRepeat)))
        }

        if let latch {
            // Any other key while the switcher is open (arrows, Q, Esc) keeps the held modifiers.
            let mods = physical.subtracting(latch.source).union(latch.output)
            held[e.keyCode] = .some(KeyCombo(e.keyCode, mods))
            return RemapResult(disposition: .replace(SyntheticKey(kind: .down, keyCode: e.keyCode,
                                                                  flags: flags(for: KeyCombo(e.keyCode, mods)) | lock,
                                                                  isRepeat: e.isRepeat)))
        }

        held[e.keyCode] = nil
        return swappedKeyResult(e, kind: .down)
    }

    private mutating func keyUp(_ e: KeyInput) -> RemapResult {
        if let entry = held.removeValue(forKey: e.keyCode) {
            guard let to = entry else { return RemapResult(disposition: .drop) }
            let lock = e.flags & EventFlagBits.alphaShift
            return RemapResult(disposition: .replace(SyntheticKey(kind: .up, keyCode: to.keyCode, flags: flags(for: to) | lock)))
        }
        return swappedKeyResult(e, kind: .up)
    }

    // MARK: Modifiers

    private mutating func flagsChanged(_ e: KeyInput) -> RemapResult {
        let physical = KeyModifiers(eventFlags: e.flags)
        let key = PhysicalModifier(keyCode: e.keyCode)

        // App switcher: release the held output once the input modifiers let go.
        if let latch {
            if !physical.isSuperset(of: latch.source) {
                self.latch = nil
                tapCandidate = nil
                var post = modifierReleases(latch.output, remaining: e.flags)
                post.append(SyntheticKey(kind: .flags, keyCode: e.keyCode, flags: e.flags))
                return RemapResult(disposition: .drop, post: post)
            }
            return RemapResult(disposition: .setModifier(keyCode: e.keyCode, flags: e.flags | latch.output.eventFlags))
        }

        var result = RemapResult.pass
        if let key {
            let isDown = e.flags & key.deviceBit != 0 || (e.flags & EventFlagBits.device == 0 && physical.contains(key.key.flag))
            if isDown {
                tapCandidate = (physical == key.key.flag && rules.taps[key.key] != nil) ? (key.key, e.time) : nil
            } else if let candidate = tapCandidate, candidate.key == key.key, physical.isEmpty,
                      e.time - candidate.time <= tapTimeout, let to = rules.taps[key.key] {
                tapCandidate = nil
                result.postLater = shortcutPresses(to)
            } else {
                tapCandidate = nil
            }
        } else {
            tapCandidate = nil
        }

        if let key, let mapped = rules.swaps[key] {
            result.disposition = .setModifier(keyCode: mapped.keyCode, flags: swapFlags(e.flags))
        } else if !rules.swaps.isEmpty {
            let swapped = swapFlags(e.flags)
            if swapped != e.flags { result.disposition = .setModifier(keyCode: e.keyCode, flags: swapped) }
        }
        return result
    }

    // MARK: Swap helpers

    private func swappedKeyResult(_ e: KeyInput, kind: SyntheticKey.Kind) -> RemapResult {
        guard !rules.swaps.isEmpty else { return .pass }
        let swapped = swapFlags(e.flags)
        guard swapped != e.flags else { return .pass }
        return RemapResult(disposition: .replace(SyntheticKey(kind: kind, keyCode: e.keyCode, flags: swapped, isRepeat: e.isRepeat)))
    }

    private func swappedFlagsResult(_ flags: UInt64) -> RemapResult {
        guard !rules.swaps.isEmpty else { return .pass }
        let swapped = swapFlags(flags)
        return swapped == flags ? .pass : RemapResult(disposition: .setFlags(swapped))
    }

    /// Rewrites modifier bits through the swap table. A generic bit with no device bit
    /// (events made by other software) counts as the left key.
    func swapFlags(_ flags: UInt64) -> UInt64 {
        guard !rules.swaps.isEmpty else { return flags }
        var pressed: [PhysicalModifier] = []
        for key in RemapModifierKey.allCases where flags & key.genericBit != 0 {
            let sides = [PhysicalModifier.of(key, left: true), PhysicalModifier.of(key, left: false)]
                .filter { flags & $0.deviceBit != 0 }
            pressed += sides.isEmpty ? [PhysicalModifier.of(key, left: true)] : sides
        }
        var out = flags & ~(EventFlagBits.generic | EventFlagBits.device)
        for key in pressed {
            let mapped = rules.swaps[key] ?? key
            out |= mapped.key.genericBit | mapped.deviceBit
        }
        return out
    }

    // MARK: Building events

    private func flags(for combo: KeyCombo) -> UInt64 {
        combo.modifiers.eventFlags | KeyCodes.intrinsicFlags(for: combo.keyCode)
    }

    private static let order: [RemapModifierKey] = [.command, .control, .option, .shift]

    private func modifierPresses(_ mods: KeyModifiers) -> [SyntheticKey] {
        var current: KeyModifiers = []
        var out: [SyntheticKey] = []
        for key in Self.order where mods.contains(key.flag) {
            current.insert(key.flag)
            out.append(SyntheticKey(kind: .flags, keyCode: PhysicalModifier.of(key, left: true).keyCode, flags: current.eventFlags))
        }
        return out
    }

    private func modifierReleases(_ mods: KeyModifiers, remaining: UInt64) -> [SyntheticKey] {
        let base = KeyModifiers(eventFlags: remaining)
        var current = base.union(mods)
        var out: [SyntheticKey] = []
        for key in Self.order.reversed() where mods.contains(key.flag) && !base.contains(key.flag) {
            current.remove(key.flag)
            out.append(SyntheticKey(kind: .flags, keyCode: PhysicalModifier.of(key, left: true).keyCode, flags: current.eventFlags))
        }
        return out
    }

    /// Full press and release of a shortcut, modifiers included.
    func shortcutPresses(_ combo: KeyCombo) -> [SyntheticKey] {
        var out = modifierPresses(combo.modifiers)
        out.append(SyntheticKey(kind: .down, keyCode: combo.keyCode, flags: flags(for: combo)))
        out.append(SyntheticKey(kind: .up, keyCode: combo.keyCode, flags: flags(for: combo)))
        out += modifierReleases(combo.modifiers, remaining: 0)
        return out
    }
}
