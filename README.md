# LW004-PB iOS SDK & UI Guide (Swift)

* This package only supports devices based on LW004-PB.
* It is the Swift version of the Objective-C module `MKLoRaWAN-PB`, and contains **both the SDK layer and the UI layer**.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANPBSwift/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANPBSwift/Common` | Shared objects: bundle resource, connect model, notification names |
| `Sources/MKLoRaWANPBSwift/Pages` | UI layer: scan page, tab bar page, settings pages |
| `Sources/MKLoRaWANPBSwift/Assets` | Image resources (`pb_*`) |

## Design instructions

* We divide the communications between SDK and devices into two stages: Scanning stage, Connection stage.
* For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKPBSwiftCentralManager`: global manager, check system's bluetooth status, listen status changes, the most important is scan and connect to devices;

`MKPBSwiftInterface`: when the device is successfully connected, the device data can be read and configured through the interfaces declared in the SDK layer.

## Scanning Stage

In this stage, `MKPBSwiftCentralManager` will scan and analyze the advertisement data of LW004-PB devices.
Each scanned device is reported as a dictionary, all the keys and the parsing rules are documented in the `MKPBSwiftCentralManager+BLE` file.

## Connection Stage

The device broadcast information includes whether a password is required when connecting.

1. Enter the password to connect, then call the following method to connect:
   `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. You do not need to enter a password to connect, call the following method to connect:
   `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANPBSwift` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MKLoRa/MKLoRa-LW004-PB-Swift.git", branch: "main")
```

Or add it via Xcode: File -> Add Package Dependencies... and enter the repository URL.

Then import the module:

```swift
import MKLoRaWANPBSwift
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `SnapKit` | Auto layout |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base view controller, base table view, cells, alert, picker, HUD |
| `MKSwiftBleModule` | BLE base central manager |
| `MKLoRaSwiftCommonModule` | Shared LoRa pages (LoRa settings, BLE settings, device info, debugger, OTA, about) |
| `IQKeyboardManager` | Keyboard avoiding |

## Start Developing (SDK)

### Get the shared instance of the manager

```swift
let manager = MKPBSwiftCentralManager.shared
```

### 1. Start scanning task to find devices around you

```swift
manager.delegate = self
manager.startScan()
```

```swift
extension ViewController: MKPBSwiftCentralManagerScanDelegate {

    func receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel keys are documented in the MKPBSwiftCentralManager+BLE file
    }
}
```

### 2. Connect to device

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKPBSwiftCentralManager.shared.connectPeripheral(peripheral,
                                        password: "12345678",
                                        sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // handle error
})
```

Disconnect the device:

```swift
MKPBSwiftCentralManager.shared.disconnect()
```

### 3. Notifications

* `mk_pb_popToRootViewControllerNotification`
* `mk_pb_centralDeallocNotification`
* `mk_pb_startDfuProcessNotification`
* `mk_pb_startDebuggerMode`
* `mk_pb_stopDebuggerMode`
* `mk_pb_needDismissAlert`

### 4. Read / configure data

Interfaces are declared in `MKPBSwiftInterface+Config.swift`, `MKPBSwiftInterface.swift`.
All interfaces use the same callback style:

```swift
MKPBSwiftInterface.pb_readDeviceModel(sucBlock: { returnData in
    // handle the result
}, failedBlock: { error in
    // handle error
})
```

## Pages

| Page | Controller |
| --- | --- |
| AlarmFunctionPage | `MKPBSwiftAlarmFunctionController` |
| AlertSettingsPage | `MKPBSwiftAlertSettingsController` |
| BleSettingPage | `MKPBSwiftBleSettingsController` |
| DeviceModePage | `MKPBSwiftDeviceModeController` |
| DeviceSettingPage | `MKPBSwiftDeviceSettingController` |
| GeneralPage | `MKPBSwiftGeneralController` |
| ManDownPage | `MKPBSwiftManDownController` |
| ONOFFSettingsPage | `MKPBSwiftOnOffSettingsController` |
| PositionPage | `MKPBSwiftPositionController` |
| SOSSettingsPage | `MKPBSwiftSOSSettingsController` |
| ScanPage | `MKPBSwiftScanController` |
| SelftestPage | `MKPBSwiftSelftestController` |
| TabBarPage | `MKPBSwiftTabBarController` |

## Start Developing (UI)

`MKPBSwiftModuleRouter` replaces the Objective-C `CTMediator` target:

```swift
let scanController = MKPBSwiftModuleRouter.scanController()
let aboutController = MKPBSwiftModuleRouter.aboutController()
```


## Changelog

### 1.0.0

* First Swift release, converted from the Objective-C module `MKLoRaWAN-PB`.
* SDK layer and UI layer are both included, the behavior is aligned with the Objective-C implementation.
