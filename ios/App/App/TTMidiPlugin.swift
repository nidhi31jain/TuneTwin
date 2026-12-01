import Foundation
import Capacitor
import CoreMIDI
import CoreAudioKit
import CoreBluetooth
import UIKit

/// Reads notes from a USB (or Bluetooth) MIDI keyboard with CoreMIDI and sends them to the web app.
/// JS: Capacitor.registerPlugin('TTMidi'); start() -> { sources: [String] };
/// bluetooth() opens Apple's Bluetooth MIDI panel and resolves with { sources } when it is closed;
/// btCheck() reports Bluetooth permission/state and which Bluetooth MIDI pianos are advertising or already connected;
/// send({ events: [[offsetMs, status, data1, data2], ...] }) plays MIDI on every connected destination (the piano);
/// events: 'midi' { m: [[status, data1, data2], ...] }, 'devices' { sources: [String] }.
@objc(TTMidiPlugin)
public class TTMidiPlugin: CAPPlugin, CAPBridgedPlugin, CBCentralManagerDelegate {
    public let identifier = "TTMidiPlugin"
    public let jsName = "TTMidi"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "start", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "sources", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "bluetooth", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "btCheck", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "diag", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "send", returnType: CAPPluginReturnPromise)
    ]
    private var outPort = MIDIPortRef()
    // Bluetooth LE MIDI service UUID (from the BLE-MIDI specification)
    private let bleMidiService = CBUUID(string: "03B80E5A-EDE8-4B33-A751-6CE34EC4C700")
    private var central: CBCentralManager?
    private var btCall: CAPPluginCall?
    private var btFound: [String] = []
    private var btScanning = false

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
            MIDIOutputPortCreate(client, "TuneTwin Output" as CFString, &outPort)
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

    /// Diagnoses Bluetooth MIDI: permission, power, pianos advertising the MIDI service (6-second scan),
    /// and MIDI pianos already connected to the iPad (e.g. paired in Settings or held by another app).
    @objc func btCheck(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            if self.btCall != nil || self.btScanning { call.reject("A Bluetooth check is already running"); return }
            self.btCall = call
            self.btFound = []
            if let c = self.central { self.centralManagerDidUpdateState(c) }
            else { self.central = CBCentralManager(delegate: self, queue: nil) }   // first use shows the permission prompt
        }
    }

    private func authString() -> String {
        switch CBManager.authorization {
        case .allowedAlways: return "allowed"
        case .denied: return "denied"
        case .restricted: return "restricted"
        default: return "notDetermined"
        }
    }

    public func centralManagerDidUpdateState(_ c: CBCentralManager) {
        guard let call = btCall, !btScanning else { return }
        switch c.state {
        case .unknown, .resetting:
            return                                   // wait for the next update
        case .poweredOn:
            btScanning = true
            c.scanForPeripherals(withServices: [bleMidiService], options: nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [weak self] in
                guard let self = self else { return }
                c.stopScan()
                self.btScanning = false
                let connected = c.retrieveConnectedPeripherals(withServices: [self.bleMidiService]).map { $0.name ?? "MIDI device" }
                self.btCall = nil
                call.resolve(["auth": self.authString(), "state": "on", "found": self.btFound, "connected": connected])
            }
        default:
            btCall = nil
            let st: String
            switch c.state {
            case .poweredOff: st = "off"
            case .unauthorized: st = "unauthorized"
            case .unsupported: st = "unsupported"
            default: st = "unknown"
            }
            call.resolve(["auth": authString(), "state": st, "found": [String](), "connected": [String]()])
        }
    }

    public func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let name = (advertisementData[CBAdvertisementDataLocalNameKey] as? String) ?? peripheral.name ?? "MIDI device"
        if !btFound.contains(name) { btFound.append(name) }
    }

    /// Lists every MIDI device CoreMIDI knows (including offline ones) with its driver and number of inputs.
    @objc func diag(_ call: CAPPluginCall) {
        func str(_ o: MIDIObjectRef, _ k: CFString) -> String { var v: Unmanaged<CFString>?; MIDIObjectGetStringProperty(o, k, &v); return (v?.takeRetainedValue() as String?) ?? "" }
        func int(_ o: MIDIObjectRef, _ k: CFString) -> Int { var v: Int32 = 0; MIDIObjectGetIntegerProperty(o, k, &v); return Int(v) }
        var devices: [[String: Any]] = []
        for i in 0..<MIDIGetNumberOfDevices() {
            let d = MIDIGetDevice(i)
            var inputs = 0
            for e in 0..<MIDIDeviceGetNumberOfEntities(d) { inputs += MIDIEntityGetNumberOfSources(MIDIDeviceGetEntity(d, e)) }
            devices.append(["name": str(d, kMIDIPropertyName), "driver": str(d, kMIDIPropertyDriverOwner), "offline": int(d, kMIDIPropertyOffline), "entities": MIDIDeviceGetNumberOfEntities(d), "inputs": inputs])
        }
        var external: [String] = []
        for i in 0..<MIDIGetNumberOfExternalDevices() { external.append(str(MIDIGetExternalDevice(i), kMIDIPropertyName)) }
        let result: [String: Any] = ["started": started, "sources": sourceNames(), "devices": devices, "external": external]
        NSLog("TuneTwin MIDI diag: %@", String(describing: result))
        call.resolve(result)
    }

    /// Sends MIDI messages to every destination (e.g. the piano), each scheduled `offsetMs` from now.
    @objc func send(_ call: CAPPluginCall) {
        guard started, outPort != 0 else { call.reject("MIDI is not started"); return }
        let raw = call.getArray("events") ?? []
        var events: [(Double, [UInt8])] = []
        for item in raw {
            guard let a = item as? [Any], a.count >= 3 else { continue }
            let nums = a.compactMap { ($0 as? NSNumber)?.doubleValue }
            guard nums.count == a.count else { continue }
            events.append((max(0, nums[0]), nums.dropFirst().map { UInt8(clamping: Int($0)) }))
        }
        if events.isEmpty { call.resolve(); return }
        var tb = mach_timebase_info_data_t(); mach_timebase_info(&tb)
        let now = mach_absolute_time()
        let size = 64 + events.count * 32
        let buffer = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: MemoryLayout<MIDIPacketList>.alignment)
        defer { buffer.deallocate() }
        let list = buffer.bindMemory(to: MIDIPacketList.self, capacity: 1)
        var packet = MIDIPacketListInit(list)
        for (offset, bytes) in events {
            let ticks = UInt64(offset * 1_000_000 * Double(tb.denom) / Double(tb.numer))
            packet = bytes.withUnsafeBufferPointer { MIDIPacketListAdd(list, size, packet, now + ticks, bytes.count, $0.baseAddress!) }
        }
        for i in 0..<MIDIGetNumberOfDestinations() { MIDISend(outPort, MIDIGetDestination(i), list) }
        call.resolve(["destinations": MIDIGetNumberOfDestinations()])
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
