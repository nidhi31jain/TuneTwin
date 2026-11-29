import UIKit
import Capacitor

/// Registers TuneTwin's own native plugins (MIDI input, backup folder) with the Capacitor bridge.
class MainViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        bridge?.registerPluginInstance(TTMidiPlugin())
        bridge?.registerPluginInstance(TTBackupPlugin())
        bridge?.registerPluginInstance(TTThemePlugin())
    }
}

/// Light / dark / system appearance for the whole app (status bar, keyboard, web content's prefers-color-scheme).
/// JS: Capacitor.registerPlugin('TTTheme').set({ mode: 'light' | 'dark' | 'system' }).
@objc(TTThemePlugin)
public class TTThemePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "TTThemePlugin"
    public let jsName = "TTTheme"
    public let pluginMethods: [CAPPluginMethod] = [CAPPluginMethod(name: "set", returnType: CAPPluginReturnPromise)]

    @objc func set(_ call: CAPPluginCall) {
        let mode = call.getString("mode") ?? "system"
        DispatchQueue.main.async {
            let style: UIUserInterfaceStyle = mode == "dark" ? .dark : mode == "light" ? .light : .unspecified
            self.bridge?.viewController?.overrideUserInterfaceStyle = style
            self.bridge?.viewController?.view.window?.overrideUserInterfaceStyle = style
            call.resolve()
        }
    }
}
