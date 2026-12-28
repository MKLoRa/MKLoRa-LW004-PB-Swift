//
//  MKPBSwiftUpdateModel.swift
//  MKLoRaWANPBSwift
//

import Foundation
@preconcurrency import CoreBluetooth

import MKLoRaSwiftCommonModule

/// DFU 升级页面数据模型（对应 OC `MKPBUpdateModel`）
public class MKPBSwiftUpdateModel: MKLoRaSwiftUpdatePageProtocol {

    public init() {}

    public func mk_lora_update_useDFUWapper() -> Bool {
        false
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKPBSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_centralManagerDealloc() {
        MKPBSwiftCentralManager.sharedDealloc()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        Notification.Name.mk_pb_startDfuProcessNotification.rawValue
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKPBSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_pb_centralDeallocNotification, object: nil)
    }
}
