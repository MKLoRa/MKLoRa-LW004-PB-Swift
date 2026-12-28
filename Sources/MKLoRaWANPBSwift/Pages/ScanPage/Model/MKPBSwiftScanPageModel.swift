//
//  MKPBSwiftScanPageModel.swift
//  MKLoRaWANPBSwift
//

import Foundation
@preconcurrency import CoreBluetooth

/// 扫描到的设备模型（对应 OC `MKPBScanPageModel`）
public class MKPBSwiftScanPageModel: NSObject {

    /// 当前 model 所在的 row
    public var index: Int = 0

    public var rssi: Int = 0

    public var peripheral: CBPeripheral?

    public var deviceName: String = ""

    public var macAddress: String = ""

    /// 电压，v
    public var voltage: String = ""

    /// 电池电量，%
    public var battery: String = ""

    /// 是否需要密码连接
    public var needPassword: Bool = false

    /// 是否可连接
    public var connectable: Bool = false

    public var txPower: Int = 0

    /// cell 上面显示的时间
    public var scanTime: String = ""

    /// 上一次扫描到的时间
    public var lastScanDate: String = ""

    /// 扫描到的设备字典转 model（对应 OC `mk_modelWithJSON:`）
    public class func mk_modelWithJSON(_ dictionary: [String: Any]) -> MKPBSwiftScanPageModel {
        let dataModel = MKPBSwiftScanPageModel()
        dataModel.rssi = MKPBSwiftValue.int(dictionary["rssi"])
        dataModel.peripheral = dictionary["peripheral"] as? CBPeripheral
        dataModel.deviceName = MKPBSwiftValue.string(dictionary["deviceName"])
        dataModel.macAddress = MKPBSwiftValue.string(dictionary["macAddress"])
        dataModel.voltage = MKPBSwiftValue.string(dictionary["voltage"])
        dataModel.battery = MKPBSwiftValue.string(dictionary["battery"])
        dataModel.needPassword = MKPBSwiftValue.bool(dictionary["needPassword"])
        dataModel.connectable = MKPBSwiftValue.bool(dictionary["connectable"])
        dataModel.txPower = MKPBSwiftValue.int(dictionary["txPower"])
        return dataModel
    }
}
