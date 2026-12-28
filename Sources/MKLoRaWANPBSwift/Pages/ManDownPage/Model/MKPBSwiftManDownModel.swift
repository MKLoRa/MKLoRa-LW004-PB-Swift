//
//  MKPBSwiftManDownModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule

/// ManDown Detection 页数据模型（对应 OC `MKPBManDownModel`）
public class MKPBSwiftManDownModel: NSObject {

    /// Man Down Detection
    public var isOn: Bool = false

    /// Detection Timeout，1~120
    public var timeout: String = ""

    /// 0:BLE 1:GPS 2:BLE&GPS
    public var strategy: Int = 0

    /// Report Interval，10~600
    public var interval: String = ""

    /// Notify Event On Man Down Start
    public var startIsOn: Bool = false

    /// Notify Event On Man Down End
    public var endIsOn: Bool = false

    private let readQueue = DispatchQueue(label: "ManDownQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readDetection() {
                self.operationFailedBlock(with: "Read Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.readTimeout() {
                self.operationFailedBlock(with: "Read Detection Timeout Error", block: failedBlock)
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
            if !self.readEventStart() {
                self.operationFailedBlock(with: "Read Notify Event On Man Down Start Error", block: failedBlock)
                return
            }
            if !self.readEventEnd() {
                self.operationFailedBlock(with: "Read Notify Event On Man Down End Error", block: failedBlock)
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
            if !self.configDetection() {
                self.operationFailedBlock(with: "Config Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.configTimeout() {
                self.operationFailedBlock(with: "Config Detection Timeout Error", block: failedBlock)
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
            if !self.configEventStart() {
                self.operationFailedBlock(with: "Config Notify Event On Man Down Start Error", block: failedBlock)
                return
            }
            if !self.configEventEnd() {
                self.operationFailedBlock(with: "Config Notify Event On Man Down End Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readDetection() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readManDownDetection(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.isOn = MKPBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDetection() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configManDownDetection(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readManDownDetectionTimeout(sucBlock: { returnData in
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

    private func configTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configManDownDetectionTimeout(Int(timeout) ?? 0, sucBlock: {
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
        MKPBSwiftInterface.pb_readManDownPositioningStrategy(sucBlock: { returnData in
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
        MKPBSwiftInterface.pb_configManDownPositioningStrategy(MKPBSwiftPositioningStrategy(rawValue: strategy) ?? .ble,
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
        MKPBSwiftInterface.pb_readManDownReportInterval(sucBlock: { returnData in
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
        MKPBSwiftInterface.pb_configManDownReportInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEventStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readNotifyEventOnManDownStart(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.startIsOn = MKPBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEventStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configNotifyEventOnManDownStart(startIsOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEventEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readNotifyEventOnManDownEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.endIsOn = MKPBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEventEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configNotifyEventOnManDownEnd(endIsOn, sucBlock: {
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
            let error = NSError(domain: "ManDownParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || (Int(timeout) ?? 0) < 1 || (Int(timeout) ?? 0) > 120 {
            return false
        }
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 10 || (Int(interval) ?? 0) > 600 {
            return false
        }
        return true
    }
}
