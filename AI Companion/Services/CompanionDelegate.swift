import AppKit
import Carbon.HIToolbox
import Combine

@MainActor
final class CompanionDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    var onToggle: (() -> Void)?
    @Published private(set) var shortcutUnavailable = false
    private var hotKey: EventHotKeyRef?
    private var handler: EventHandlerRef?

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Register just this combination. No keyboard monitoring or accessibility access.
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                 eventKind: UInt32(kEventHotKeyPressed))
        let target = GetApplicationEventTarget()
        let installed = InstallEventHandler(target, { _, event, context in
            guard let event, let context else { return OSStatus(eventNotHandledErr) }
            var key = EventHotKeyID()
            guard GetEventParameter(event, EventParamName(kEventParamDirectObject),
                                    EventParamType(typeEventHotKeyID), nil,
                                    MemoryLayout<EventHotKeyID>.size, nil, &key) == noErr,
                  key.signature == 0x41494358, key.id == 1 else { return OSStatus(eventNotHandledErr) }
            MainActor.assumeIsolated {
                Unmanaged<CompanionDelegate>.fromOpaque(context).takeUnretainedValue().onToggle?()
            }
            return noErr
        }, 1, &type, Unmanaged.passUnretained(self).toOpaque(), &handler)
        let key = EventHotKeyID(signature: 0x41494358, id: 1)
        shortcutUnavailable = installed != noErr ||
            RegisterEventHotKey(UInt32(kVK_Space), UInt32(controlKey | optionKey),
                                key, target, 0, &hotKey) != noErr
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let hotKey { UnregisterEventHotKey(hotKey) }
        if let handler { RemoveEventHandler(handler) }
    }
}
