//
//  MKPBSwiftMotionModeModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 运动模式事件模型（对应 OC `MKPBMotionModeEventsModel`）
public class MKPBSwiftMotionModeEventsModel: NSObject, MKPBSwiftMotionModeEventsProtocol {

    public var fixOnStart: Bool = false

    public var fixInTrip: Bool = false

    public var fixOnEnd: Bool = false

    public var notifyEventOnStart: Bool = false

    public var notifyEventInTrip: Bool = false

    public var notifyEventOnEnd: Bool = false
}

/// Motion Mode 页数据模型（对应 OC `MKPBMotionModeModel`）
public class MKPBSwiftMotionModeModel: NSObject, MKLoRaSwiftMotionModePageProtocol {

    public var fixOnStart: Bool = false

    public var numberOfFixOnStart: String = ""

    /// 0:BLE  1:GPS  2:BLE&GPS
    public var posStrategyOnStart: Int = 0

    public var fixInTrip: Bool = false

    public var reportIntervalInTrip: String = ""

    /// 0:BLE  1:GPS  2:BLE&GPS
    public var posStrategyInTrip: Int = 0

    public var fixOnEnd: Bool = false

    public var fixOnStationary: Bool = false

    public var reportIntervalOnStationary: String = ""

    /// 0:BLE  1:GPS  2:BLE&GPS
    public var posStrategyOnStationary: Int = 0

    public var tripEndTimeout: String = ""

    public var numberOfFixOnEnd: String = ""

    public var reportIntervalOnEnd: String = ""

    /// 0:BLE  1:GPS  2:BLE&GPS
    public var posStrategyOnEnd: Int = 0

    public var notifyEventOnStart: Bool = false

    public var notifyEventInTrip: Bool = false

    public var notifyEventOnEnd: Bool = false

    public var posStrategyDataList: [String] {
        ["BLE", "GPS", "BLE&GPS"]
    }

    public var posStrategyInTripDataList: [String] {
        ["BLE", "GPS", "BLE&GPS"]
    }

    public var hideStationary: Bool {
        true
    }

    public var fixCountOnStartPlaceholder: String {
        "1~255"
    }

    public var tripEndTimeoutPlaceholder: String {
        "3~180"
    }

    public var numberOfFixOnEndPlaceholder: String {
        "1~255"
    }

    private let readQueue = DispatchQueue(label: "motionModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMotionModeEvents() {
                self.operationFailedBlock(with: "Read Motion Mode Events Error", block: failedBlock)
                return
            }

            if !self.readNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Read Number Of Fix On Start Error", block: failedBlock)
                return
            }

            if !self.readPosStrategyOnStart() {
                self.operationFailedBlock(with: "Read Pos-Strategy On Start Error", block: failedBlock)
                return
            }

            if !self.readReportIntervalInTrip() {
                self.operationFailedBlock(with: "Read Report Interval In Trip Error", block: failedBlock)
                return
            }

            if !self.readPosStrategyInTrip() {
                self.operationFailedBlock(with: "Read Pos-Strategy In Trip Error", block: failedBlock)
                return
            }

            if !self.readTripEndTimeout() {
                self.operationFailedBlock(with: "Read Trip End Timeout Error", block: failedBlock)
                return
            }

            if !self.readNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Read Number Of Fix On End Error", block: failedBlock)
                return
            }

            if !self.readReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Read Report Interval On End Error", block: failedBlock)
                return
            }

            if !self.readPosStrategyOnEnd() {
                self.operationFailedBlock(with: "Read Pos-Strategy On End Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configMotionModeEvents() {
                self.operationFailedBlock(with: "Config Motion Mode Events Error", block: failedBlock)
                return
            }

            if !self.configNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Config Number Of Fix On Start Error", block: failedBlock)
                return
            }

            if !self.configPosStrategyOnStart() {
                self.operationFailedBlock(with: "Config Pos-Strategy On Start Error", block: failedBlock)
                return
            }

            if !self.configReportIntervalInTrip() {
                self.operationFailedBlock(with: "Config Report Interval In Trip Error", block: failedBlock)
                return
            }

            if !self.configPosStrategyInTrip() {
                self.operationFailedBlock(with: "Config Pos-Strategy In Trip Error", block: failedBlock)
                return
            }

            if !self.configTripEndTimeout() {
                self.operationFailedBlock(with: "Config Trip End Timeout Error", block: failedBlock)
                return
            }

            if !self.configNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Config Number Of Fix On End Error", block: failedBlock)
                return
            }

            if !self.configReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Config Report Interval On End Error", block: failedBlock)
                return
            }

            if !self.configPosStrategyOnEnd() {
                self.operationFailedBlock(with: "Config Pos-Strategy On End Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readMotionModeEvents() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModeEvents(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.notifyEventOnStart = MKPBSwiftValue.bool(result?["notifyEventOnStart"])
            self.fixOnStart = MKPBSwiftValue.bool(result?["fixOnStart"])
            self.notifyEventInTrip = MKPBSwiftValue.bool(result?["notifyEventInTrip"])
            self.fixInTrip = MKPBSwiftValue.bool(result?["fixInTrip"])
            self.notifyEventOnEnd = MKPBSwiftValue.bool(result?["notifyEventOnEnd"])
            self.fixOnEnd = MKPBSwiftValue.bool(result?["fixOnEnd"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionModeEvents() -> Bool {
        var success = false
        let eventModel = MKPBSwiftMotionModeEventsModel()
        eventModel.notifyEventOnStart = notifyEventOnStart
        eventModel.fixOnStart = fixOnStart
        eventModel.notifyEventInTrip = notifyEventInTrip
        eventModel.fixInTrip = fixInTrip
        eventModel.notifyEventOnEnd = notifyEventOnEnd
        eventModel.fixOnEnd = fixOnEnd
        MKPBSwiftInterface.pb_configMotionModeEvents(eventModel, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModeNumberOfFixOnStart(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.numberOfFixOnStart = MKPBSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configMotionModeNumberOfFixOnStart(Int(numberOfFixOnStart) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnStart() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModePosStrategyOnStart(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyOnStart = MKPBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnStart() -> Bool {
        var success = false
        let strategy = MKPBSwiftPositioningStrategy(rawValue: posStrategyOnStart) ?? .ble
        MKPBSwiftInterface.pb_configMotionModePosStrategyOnStart(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalInTrip() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModeReportIntervalInTrip(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reportIntervalInTrip = MKPBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalInTrip() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configMotionModeReportIntervalInTrip(Int64(reportIntervalInTrip) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyInTrip() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModePosStrategyInTrip(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyInTrip = MKPBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyInTrip() -> Bool {
        var success = false
        let strategy = MKPBSwiftPositioningStrategy(rawValue: posStrategyInTrip) ?? .ble
        MKPBSwiftInterface.pb_configMotionModePosStrategyInTrip(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTripEndTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModeTripEndTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.tripEndTimeout = MKPBSwiftValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTripEndTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configMotionModeTripEndTimeout(Int(tripEndTimeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModeNumberOfFixOnEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.numberOfFixOnEnd = MKPBSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configMotionModeNumberOfFixOnEnd(Int(numberOfFixOnEnd) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalOnEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModeReportIntervalOnEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reportIntervalOnEnd = MKPBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalOnEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configMotionModeReportIntervalOnEnd(Int(reportIntervalOnEnd) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnEnd() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotionModePosStrategyOnEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyOnEnd = MKPBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnEnd() -> Bool {
        var success = false
        let strategy = MKPBSwiftPositioningStrategy(rawValue: posStrategyOnEnd) ?? .ble
        MKPBSwiftInterface.pb_configMotionModePosStrategyOnEnd(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "motionModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if numberOfFixOnStart.isEmpty || (Int(numberOfFixOnStart) ?? 0) < 1 || (Int(numberOfFixOnStart) ?? 0) > 255 {
            return false
        }
        if reportIntervalInTrip.isEmpty || (Int(reportIntervalInTrip) ?? 0) < 10 || (Int(reportIntervalInTrip) ?? 0) > 86400 {
            return false
        }
        if tripEndTimeout.isEmpty || (Int(tripEndTimeout) ?? 0) < 3 || (Int(tripEndTimeout) ?? 0) > 180 {
            return false
        }
        if numberOfFixOnEnd.isEmpty || (Int(numberOfFixOnEnd) ?? 0) < 1 || (Int(numberOfFixOnEnd) ?? 0) > 255 {
            return false
        }
        if reportIntervalOnEnd.isEmpty || (Int(reportIntervalOnEnd) ?? 0) < 10 || (Int(reportIntervalOnEnd) ?? 0) > 300 {
            return false
        }
        return true
    }
}
