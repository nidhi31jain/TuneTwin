import UIKit
import Capacitor

/// Registers TuneTwin's own native plugins (MIDI input) with the Capacitor bridge.
class MainViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        bridge?.registerPluginInstance(TTMidiPlugin())
    }
}
