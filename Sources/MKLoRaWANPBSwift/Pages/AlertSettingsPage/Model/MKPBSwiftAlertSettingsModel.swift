//
//  MKPBSwiftAlertSettingsModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule

/// Alert Settings 页数据模型（对应 OC `MKPBAlertSettingsModel`）
public class MKPBSwiftAlertSettingsModel: NSObject {

    /// 0:Single Click 1:Double Click 2:Long Press 1s 3:Long Press 2s
    /// 4:Long Press 3s 5:Long Press 4s 6:Long Press 5s
    public var triggerMode: Int = 0

    /// 0:BLE 1:GPS 2:BLE&GPS
    public var strategy: Int = 0

    /// Notify Event On Alert Start
    public var start: Bool = false

    /// Notify Event On Alert End
    public var end: Bool = false

    private let readQueue = DispatchQueue(label: "AlertSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTriggerMode() {
                self.operationFailedBlock(with: "Read Trigger Mode Errro", block: failedBlock)
                return
            }
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readAlertStart() {
                self.operationFailedBlock(with: "Read Notify Event On Alert Start Error", block: failedBlock)
                return
            }
            if !self.readAlertEnd() {
                self.operationFailedBlock(with: "Read Notify Event On Alert End Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configTriggerMode() {
                self.operationFailedBlock(with: "Config Trigger Mode Errro", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configAlertStart() {
                self.operationFailedBlock(with: "Config Notify Event On Alert Start Error", block: failedBlock)
                return
            }
            if !self.configAlertEnd() {
                self.operationFailedBlock(with: "Config Notify Event On Alert End Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTriggerMode() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readAlertTriggerMode(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.triggerMode = MKPBSwiftValue.int(result?["triggerMode"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTriggerMode() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configAlertTriggerMode(MKPBSwiftAlertTriggerMode(rawValue: triggerMode) ?? .singleClick,
                                                     sucBlock: {
                                                         success = true
                                                         self.semaphore.signal()
                                                     }, failedBlock: { _ in
                                                         self.semaphore.signal()
                                                     })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readStrategy() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readAlertPositioningStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.strategy = MKPBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configAlertPositioningStrategy(MKPBSwiftPositioningStrategy(rawValue: strategy) ?? .ble,
                                                             sucBlock: {
                                                                 success = true
                                                                 self.semaphore.signal()
                                                             }, failedBlock: { _ in
                                                                 self.semaphore.signal()
                                                             })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAlertStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readNotifyEventOnAlertStart(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.start = MKPBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAlertStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configNotifyEventOnAlertStart(start, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAlertEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readNotifyEventOnAlertEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.end = MKPBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAlertEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configNotifyEventOnAlertEnd(end, sucBlock: {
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
            let error = NSError(domain: "AlertSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
