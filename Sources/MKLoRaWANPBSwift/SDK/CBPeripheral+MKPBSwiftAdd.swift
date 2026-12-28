//
//  CBPeripheral+MKPBSwiftAdd.swift
//  MKLoRaWANPBSwift
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var pb_manufacturerKey: UInt8 = 0
private var pb_deviceModelKey: UInt8 = 0
private var pb_hardwareKey: UInt8 = 0
private var pb_softwareKey: UInt8 = 0
private var pb_firmwareKey: UInt8 = 0

private var pb_passwordKey: UInt8 = 0
private var pb_disconnectTypeKey: UInt8 = 0
private var pb_customKey: UInt8 = 0
private var pb_logKey: UInt8 = 0

private var pb_passwordNotifySuccessKey: UInt8 = 0
private var pb_disconnectTypeNotifySuccessKey: UInt8 = 0
private var pb_customNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral 特征管理

public extension CBPeripheral {

    // MARK: - 特征读取

    /// 厂商信息（R）
    var pb_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_manufacturerKey) as? CBCharacteristic
    }

    /// 产品型号（R）
    var pb_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_deviceModelKey) as? CBCharacteristic
    }

    /// 硬件版本（R）
    var pb_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_hardwareKey) as? CBCharacteristic
    }

    /// 软件版本（R）
    var pb_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_softwareKey) as? CBCharacteristic
    }

    /// 固件版本（R）
    var pb_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_firmwareKey) as? CBCharacteristic
    }

    /// 密码特征（W/N）
    var pb_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_passwordKey) as? CBCharacteristic
    }

    /// 设备断开连接类型（N）
    var pb_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_disconnectTypeKey) as? CBCharacteristic
    }

    /// 日志特征（N）
    var pb_log: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_logKey) as? CBCharacteristic
    }

    /// 自定义数据（W/N）
    var pb_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &pb_customKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func pb_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &pb_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &pb_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &pb_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &pb_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &pb_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &pb_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &pb_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &pb_logKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "AA04"):
                    objc_setAssociatedObject(self, &pb_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                default:
                    break
                }
            }
            return
        }
    }

    /// 监听通知成功的回调
    func pb_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &pb_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &pb_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA04"):
            objc_setAssociatedObject(self, &pb_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func pb_connectSuccess() -> Bool {
        let customSuccess = (objc_getAssociatedObject(self, &pb_customNotifySuccessKey) as? Bool) ?? false
        let passwordSuccess = (objc_getAssociatedObject(self, &pb_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &pb_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        guard customSuccess, passwordSuccess, disconnectTypeSuccess else {
            return false
        }
        guard pb_manufacturer != nil,
              pb_deviceModel != nil,
              pb_hardware != nil,
              pb_software != nil,
              pb_firmware != nil else {
            return false
        }
        guard pb_password != nil,
              pb_disconnectType != nil,
              pb_custom != nil,
              pb_log != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func pb_setNil() {
        objc_setAssociatedObject(self, &pb_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &pb_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_logKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &pb_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &pb_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
