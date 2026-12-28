//
//  MKPBSwiftSOSSettingsModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule

/// SOS Settings 页数据模型（对应 OC `MKPBSOSSettingsModel`）
public class MKPBSwiftSOSSettingsModel: NSObject {

    /// 0:Double Click 1:Triple Click 2:Long Press 1s 3:Long Press 2s
    /// 4:Long Press 3s 5:Long Press 4s 6:Long Press 5s
    public var triggerMode: Int = 0

    /// 0:BLE 1:GPS 2:BLE&GPS
    public var strategy: Int = 0

    /// Report Interval，10~600
    public var interval: String = ""

    /// Notify Event On SOS Start
    public var start: Bool = false

    /// Notify Event On SOS End
    public var end: Bool = false

    private let readQueue = DispatchQueue(label: "SOSSettingsQueue")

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
            if !self.readInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
                return
            }
            if !self.readSOSStart() {
                self.operationFailedBlock(with: "Read Notify Event On SOS Start Error", block: failedBlock)
                return
            }
            if !self.readSOSEnd() {
                self.operationFailedBlock(with: "Read Notify Event On SOS End Error", block: failedBlock)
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
            if !self.configTriggerMode() {
                self.operationFailedBlock(with: "Config Trigger Mode Errro", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }
            if !self.configSOSStart() {
                self.operationFailedBlock(with: "Config Notify Event On SOS Start Error", block: failedBlock)
                return
            }
            if !self.configSOSEnd() {
                self.operationFailedBlock(with: "Config Notify Event On SOS End Error", block: failedBlock)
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
        MKPBSwiftInterface.pb_readSOSTriggerMode(sucBlock: { returnData in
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
        MKPBSwiftInterface.pb_configSOSTriggerMode(MKPBSwiftSOSTriggerMode(rawValue: triggerMode) ?? .doubleClick,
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
        MKPBSwiftInterface.pb_readSOSPositioningStrategy(sucBlock: { returnData in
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
        MKPBSwiftInterface.pb_configSOSPositioningStrategy(MKPBSwiftPositioningStrategy(rawValue: strategy) ?? .ble,
                                                           sucBlock: {
                                                               success = true
                                                               self.semaphore.signal()
                                                           }, failedBlock: { _ in
                                                               self.semaphore.signal()
                                                           })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readInterval() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readSOSReportInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.interval = MKPBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configInterval() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configSOSReportInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSOSStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readNotifyEventOnSOSStart(sucBlock: { returnData in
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

    private func configSOSStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configNotifyEventOnSOSStart(start, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSOSEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readNotifyEventOnSOSEnd(sucBlock: { returnData in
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

    private func configSOSEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configNotifyEventOnSOSEnd(end, sucBlock: {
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
            let error = NSError(domain: "SOSSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 10 || (Int(interval) ?? 0) > 600 {
            return false
        }
        return true
    }
}
