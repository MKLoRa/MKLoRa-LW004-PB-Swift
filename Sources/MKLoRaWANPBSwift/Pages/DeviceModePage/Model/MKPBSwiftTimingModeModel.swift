//
//  MKPBSwiftTimingModeModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 定时模式上报时间点模型（对应 OC `MKPBTimingModeTimePointModel`）
public typealias MKPBSwiftTimingModeTimePointModel = MKLoRaSwiftTimingModeTimePointModel

extension MKLoRaSwiftTimingModeTimePointModel: MKPBSwiftTimingModeReportingTimePointProtocol {}

/// Timing Mode 页数据模型（对应 OC `MKPBTimingModeModel`）
public class MKPBSwiftTimingModeModel: NSObject, MKLoRaSwiftTimingModePageProtocol {

    /// 0:BLE  1:GPS  2:BLE&GPS
    public var strategy: Int = 0

    public var pointList: [MKLoRaSwiftTimingModeTimePointModel] = []

    public var maxPointList: Int = 10

    private let readQueue = DispatchQueue(label: "timingModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }

            if !self.readReportingTimePoint() {
                self.operationFailedBlock(with: "Read Reporting Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftTimingModeTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }

            if !self.configReportingTimePoint(pointList) {
                self.operationFailedBlock(with: "Config Reporting Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - MKLoRaSwiftTimingModePageProtocol

    public var timePointMinuteGearList: [String]? {
        ["00", "15", "30", "45"]
    }

    public var strategyDataList: [String] {
        ["BLE", "GPS", "BLE&GPS"]
    }

    // MARK: - Private method

    private func readStrategy() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readTimingModePositioningStrategy(sucBlock: { returnData in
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
        let strategy = MKPBSwiftPositioningStrategy(rawValue: self.strategy) ?? .ble
        MKPBSwiftInterface.pb_configTimingModePositioningStrategy(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportingTimePoint() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readTimingModeReportingTimePoint(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimingModeTimePointModel] = []
            for params in pointList {
                let pointModel = MKPBSwiftTimingModeTimePointModel()
                pointModel.hour = MKPBSwiftValue.int(params["hour"])
                pointModel.minuteGear = MKPBSwiftValue.int(params["minuteGear"])
                tempList.append(pointModel)
            }
            self.pointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportingTimePoint(_ pointList: [MKLoRaSwiftTimingModeTimePointModel]) -> Bool {
        var localList: [MKPBSwiftTimingModeReportingTimePointProtocol] = []
        for point in pointList {
            let localPoint = MKPBSwiftTimingModeTimePointModel()
            localPoint.hour = point.hour
            localPoint.minuteGear = point.minuteGear
            localList.append(localPoint)
        }
        var success = false
        MKPBSwiftInterface.pb_configTimingModeReportingTimePoint(localList, sucBlock: {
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
            let error = NSError(domain: "timingModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
