import Foundation
import Capacitor
import CoreMIDI
import CoreAudioKit
import UIKit

/// Reads notes from a USB (or Bluetooth) MIDI keyboard with CoreMIDI and sends them to the web app.
/// JS: Capacitor.registerPlugin('TTMidi'); start() -> { sources: [String] };
/// bluetooth() opens Apple's Bluetooth MIDI panel and resolves with { sources } when it is closed;
/// events: 'midi' { m: [[status, data1, data2], ...] }, 'devices' { sources: [String] }.
@objc(TTMidiPlugin)
public class TTMidiPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "TTMidiPlugin"
    public let jsName = "TTMidi"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "start", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "sources", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "bluetooth", returnType: CAPPluginReturnPromise)
    ]

    private var client = MIDIClientRef()
    private var inPort = MIDIPortRef()
    private var started = false
    private var runningStatus: UInt8 = 0

    @objc func start(_ call: CAPPluginCall) {
        if !started {
            var status = MIDIClientCreateWithBlock("TuneTwin" as CFString, &client) { [weak self] notification in
                if notification.pointee.messageID == .msgSetupChanged {
                    DispatchQueue.main.async {
                        guard let self = self else { return }
                        self.connectAll()
                        self.notifyListeners("devices", data: ["sources": self.sourceNames()])
                    }
                }
            }
            guard status == noErr else { call.reject("Could not start MIDI (\(status))"); return }
            status = MIDIInputPortCreateWithBlock(client, "TuneTwin Input" as CFString, &inPort) { [weak self] packetList, _ in
                self?.handle(packetList)
            }
            guard status == noErr else { call.reject("Could not open MIDI input (\(status))"); return }
            started = true
        }
        connectAll()
        call.resolve(["sources": sourceNames()])
    }

    @objc func sources(_ call: CAPPluginCall) {
        call.resolve(["sources": sourceNames()])
    }

    /// Shows Apple's Bluetooth MIDI panel. A piano connected there becomes a normal CoreMIDI source,
    /// so the setup-changed notification connects it like a USB keyboard.
    @objc func bluetooth(_ call: CAPPluginCall) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, let presenter = self.bridge?.viewController else {
                call.reject("Bluetooth panel unavailable"); return
            }
            let panel = CABTMIDICentralViewController()
            panel.title = "Bluetooth piano"
            let nav = UINavigationController(rootViewController: panel)
            nav.modalPresentationStyle = .formSheet
            nav.isModalInPresentation = true // close with Done so the result is always sent back
            panel.navigationItem.rightBarButtonItem = UIBarButtonItem(systemItem: .done, primaryAction: UIAction { [weak self, weak nav] _ in
                nav?.dismiss(animated: true) {
                    guard let self = self else { return }
                    self.connectAll()
                    call.resolve(["sources": self.sourceNames()])
                }
            })
            presenter.present(nav, animated: true)
        }
    }

    private func connectAll() {
        for i in 0..<MIDIGetNumberOfSources() {
            MIDIPortConnectSource(inPort, MIDIGetSource(i), nil)
        }
    }

    private func sourceNames() -> [String] {
        return (0..<MIDIGetNumberOfSources()).map { i in
            var name: Unmanaged<CFString>?
            MIDIObjectGetStringProperty(MIDIGetSource(i), kMIDIPropertyDisplayName, &name)
            return (name?.takeRetainedValue() as String?) ?? "MIDI keyboard"
        }
    }

    /// Parses channel messages (note on/off, control change) and forwards them in one batch.
    private func handle(_ list: UnsafePointer<MIDIPacketList>) {
        var events: [[Int]] = []
        for packetPtr in list.unsafeSequence() {
            let length = Int(packetPtr.pointee.length)
            let bytes: [UInt8] = withUnsafeBytes(of: packetPtr.pointee.data) { Array($0.prefix(min(length, 256))) }
            var i = 0
            while i < bytes.count {
                var b = bytes[i]
                if b >= 0xF8 { i += 1; continue }                 // real-time (clock, active sensing)
                if b >= 0xF0 { runningStatus = 0; i += 1; continue } // system common / SysEx: skip
                if b >= 0x80 { runningStatus = b; i += 1 } else { b = runningStatus }
                let type = b & 0xF0
                let needs = (type == 0xC0 || type == 0xD0) ? 1 : 2
                if b < 0x80 || i + needs > bytes.count { break }
                let d1 = Int(bytes[i]), d2 = needs == 2 ? Int(bytes[i + 1]) : 0
                i += needs
                if type == 0x80 || type == 0x90 || type == 0xB0 { events.append([Int(b), d1, d2]) }
            }
        }
        if events.isEmpty { return }
        DispatchQueue.main.async { [weak self] in
            self?.notifyListeners("midi", data: ["m": events])
        }
    }
}
