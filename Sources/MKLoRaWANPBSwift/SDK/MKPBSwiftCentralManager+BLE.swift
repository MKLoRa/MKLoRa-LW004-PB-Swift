//
//  MKPBSwiftCentralManager+BLE.swift
//  MKLoRaWANPBSwift
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - MKSwiftBleScanProtocol
extension MKPBSwiftCentralManager {

    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let dataModel = self.parseModel(with: advertisementData, peripheral: peripheral)
            guard !dataModel.isEmpty else {
                return
            }
            DispatchQueue.main.async {
                self.delegate?.mk_pb_receiveDevice(dataModel)
            }
        }
    }

    public func centralManagerStartScan() {
        logToLocal("开始扫描")
        delegate?.mk_pb_startScan()
    }

    public func centralManagerStopScan() {
        logToLocal("停止扫描")
        delegate?.mk_pb_stopScan()
    }

    private func parseModel(with advertisementData: MKBleAdvInfo,
                            peripheral: CBPeripheral) -> [String: Any] {
        guard advertisementData.rssi.intValue != 127 else {
            return [:]
        }
        guard let manufacturerData = advertisementData.manufacturerData, manufacturerData.count == 15 else {
            return [:]
        }
        let hexString = MKSwiftBleSDKAdopter.hexStringFromData(manufacturerData)
        guard hexString.count >= 4 else { return [:] }
        let header = hexString.bleSubstring(from: 0, length: 4).uppercased()
        guard header == "07AA" else {
            return [:]
        }
        let content = hexString.bleSubstring(from: 4, length: hexString.count - 4)

        let tempMac = content.bleSubstring(from: 0, length: 12).uppercased()
        let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                tempMac.bleSubstring(from: 0, length: 2),
                                tempMac.bleSubstring(from: 2, length: 2),
                                tempMac.bleSubstring(from: 4, length: 2),
                                tempMac.bleSubstring(from: 6, length: 2),
                                tempMac.bleSubstring(from: 8, length: 2),
                                tempMac.bleSubstring(from: 10, length: 2))

        let txPower = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 12, length: 2))
        let battery = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 14, length: 2))
        let voltage = String(format: "%.3f",
                             Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 16, length: 4))) * 0.001)
        let needPassword = content.bleSubstring(from: 20, length: 2) == "01"
        let deviceMode = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 22, length: 2))
        let deviceState = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 24, length: 2))

        logToLocal("扫描到设备:" + content)

        var model: [String: Any] = [
            "rssi": advertisementData.rssi,
            "peripheral": peripheral,
            "deviceName": advertisementData.localName ?? "",
            "macAddress": macAddress,
            "voltage": voltage,
            "battery": battery,
            "needPassword": needPassword,
            "deviceMode": deviceMode,
            "deviceState": deviceState,
            "txPower": txPower,
        ]
        if let connectable = advertisementData.isConnectable {
            model["connectable"] = connectable
        }
        return model
    }
}

// MARK: - MKSwiftBleCentralManagerStateProtocol
extension MKPBSwiftCentralManager {

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        logToLocal("蓝牙中心改变:\(state == .enable ? 1 : 0)")
        NotificationCenter.default.post(name: .mk_pb_centralManagerStateChangedNotification, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // 连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknow
        case .connecting:
            connectStatus = .connecting
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .disconnect:
            connectStatus = .disconnect
        case .connected:
            break
        }
        logToLocal("连接状态发生改变:\(connectStatus.rawValue)")
        NotificationCenter.default.post(name: .mk_pb_peripheralConnectStateChangedNotification, object: nil)
    }
}

// MARK: - 数据收发回调
extension MKPBSwiftCentralManager {

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        if characteristic.uuid != CBUUID(string: "AA02") {
            // 非日志
            saveToLogData(MKSwiftBleSDKAdopter.hexStringFromData(value), appToDevice: false)
        }
        if characteristic.uuid == CBUUID(string: "AA01") {
            // 引起设备断开连接的类型
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            NotificationCenter.default.post(name: .mk_pb_deviceDisconnectTypeNotification,
                                            object: nil,
                                            userInfo: ["type": content.bleSubstring(from: 8, length: 2)])
            return
        }
        if characteristic.uuid == CBUUID(string: "AA02") {
            // 日志
            guard let content = String(data: value, encoding: .utf8), !content.isEmpty else { return }
            saveToLogData(content, appToDevice: false)
            logDelegate?.mk_pb_receiveLog(content)
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("发送数据出错")
        }
    }
}
