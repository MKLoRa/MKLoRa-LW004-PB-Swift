//
//  MKPBSwiftBleSettingsDataModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule

/// Bluetooth Settings 页数据模型（对应 OC `MKPBBleSettingsDataModel`）
public class MKPBSwiftBleSettingsDataModel: NSObject {

    /// ADV Name
    public var advName: String = ""

    /// ADV Interval，1~100
    public var advInterval: String = ""

    /// Broadcast Timeout，1~60
    public var timeout: String = ""

    /// Login Password
    public var needPassword: Bool = false

    /// 0:-40dBm 1:-20dBm 2:-16dBm 3:-12dBm 4:-8dBm 5:-4dBm
    /// 6:0dBm 7:3dBm 8:4dBm
    public var txPower: Int = 0

    private let readQueue = DispatchQueue(label: "BleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAdvName() {
                self.operationFailedBlock(with: "Read Device Name Error", block: failedBlock)
                return
            }
            if !self.readAdvInterval() {
                self.operationFailedBlock(with: "Read Adv Interval Error", block: failedBlock)
                return
            }
            if !self.readBroadcastTimeout() {
                self.operationFailedBlock(with: "Read Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.readNeedPassword() {
                self.operationFailedBlock(with: "Read Need Password Error", block: failedBlock)
                return
            }
            if !self.readTxPower() {
                self.operationFailedBlock(with: "Read Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAdvName() {
                self.operationFailedBlock(with: "Config Device Name Error", block: failedBlock)
                return
            }
            if !self.configAdvInterval() {
                self.operationFailedBlock(with: "Config Adv Interval Error", block: failedBlock)
                return
            }
            if !self.configBroadcastTimeout() {
                self.operationFailedBlock(with: "Config Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.configNeedPassword() {
                self.operationFailedBlock(with: "Config Need Password Error", block: failedBlock)
                return
            }
            if !self.configTxPower() {
                self.operationFailedBlock(with: "Config Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readAdvName() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readDeviceName(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.advName = MKPBSwiftValue.string(result?["deviceName"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvName() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdvInterval() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readAdvInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.advInterval = MKPBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvInterval() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configAdvInterval(Int(advInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBroadcastTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readBroadcastTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKPBSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBroadcastTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configBroadcastTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNeedPassword() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readConnectationNeedPassword(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.needPassword = MKPBSwiftValue.bool(result?["need"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNeedPassword() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configNeedPassword(needPassword, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTxPower() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readTxPower(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.txPower = self.fetchTxPowerValueString(MKPBSwiftValue.string(result?["txPower"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTxPower() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configTxPower(MKPBSwiftTxPower(rawValue: txPower) ?? .neg40dBm, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if advName.count > 16 {
            return false
        }
        if !MKValid.isStringValid(timeout) || (Int(timeout) ?? 0) < 1 || (Int(timeout) ?? 0) > 60 {
            return false
        }
        if !MKValid.isStringValid(advInterval) || (Int(advInterval) ?? 0) < 1 || (Int(advInterval) ?? 0) > 100 {
            return false
        }
        return true
    }

    private func fetchTxPowerValueString(_ content: String) -> Int {
        if content == "-40dBm" {
            return 0
        }
        if content == "-20dBm" {
            return 1
        }
        if content == "-16dBm" {
            return 2
        }
        if content == "-12dBm" {
            return 3
        }
        if content == "-8dBm" {
            return 4
        }
        if content == "-4dBm" {
            return 5
        }
        if content == "0dBm" {
            return 6
        }
        if content == "3dBm" {
            return 7
        }
        if content == "4dBm" {
            return 8
        }
        return 0
    }
}
