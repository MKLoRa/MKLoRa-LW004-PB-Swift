//
//  MKPBSwiftDownlinkForPositionModel.swift
//  MKLoRaWANPBSwift
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Downlink For Position 页数据模型（对应 OC `MKPBDownlinkForPositionModel`）
public class MKPBSwiftDownlinkForPositionModel: NSObject, MKLoRaSwiftDownlinkPageProtocol {

    /*
     0:BLE
     1:GPS
     2:GPS+BLE
     */
    public var positioningStrategy: Int = 0

    /// Positioning Strategy 下拉列表（与 OC 一致）
    public var strategyDataList: [String] {
        ["BLE", "GPS", "BLE&GPS"]
    }

    private let readQueue = DispatchQueue(label: "DownlinkQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftDownlinkPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readStrategy() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readDownlinkPositioningStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.positioningStrategy = MKPBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        let strategy = MKPBSwiftPositioningStrategy(rawValue: positioningStrategy) ?? .ble
        MKPBSwiftInterface.pb_configDownlinkPositioningStrategy(strategy, sucBlock: {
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
            let error = NSError(domain: "DownlinkParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
