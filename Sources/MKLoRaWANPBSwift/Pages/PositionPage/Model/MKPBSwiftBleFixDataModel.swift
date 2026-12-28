//
//  MKPBSwiftBleFixDataModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Bluetooth Fix 页数据模型（对应 OC `MKPBBleFixDataModel`）
public class MKPBSwiftBleFixDataModel: NSObject, MKLoRaSwiftBleFixPageProtocol {

    /// 导航栏标题
    public var pageTitle: String? = "Bluetooth Fix"

    /// 1~10
    public var timeout: String = ""

    /// 1~15
    public var number: String = ""

    /// -127~0
    public var rssi: Int = 0

    /// 0:Null 1:Only MAC 2:Only ADV Name 3:Only Raw Data
    /// 4:ADV Name & Raw Data 5:MAC & ADV Name & Raw Data 6:ADV Name | Raw Data
    public var relationship: Int = 0

    private let readQueue = DispatchQueue(label: "BleFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func timeoutTextFieldValueChanged(_ value: String) {
        timeout = value
    }

    public func numberOfMACTextFieldValueChanged(_ value: String) {
        number = value
    }

    public func rssiSliderValueChanged(_ value: Int) {
        rssi = value
    }

    public func relationshipDataList() -> [String] {
        ["Null",
         "Only MAC",
         "Only ADV Name",
         "Only Raw Data",
         "ADV Name & Raw Data",
         "MAC & ADV Name & Raw Data",
         "ADV Name | Raw Data"]
    }

    public func relationshipChanged(_ dataListIndex: Int) {
        relationship = dataListIndex
    }

    public func bleFixPagePushFilterByMac(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByMacController()
        let model = MKPBSwiftFilterByMacModel()
        model.pageTitle = "Filter by MAC"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func bleFixPagePushFilterByAdvName(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByAdvNameController()
        let model = MKPBSwiftFilterByAdvNameModel()
        model.pageTitle = "Filter by ADV Name"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func bleFixPagePushFilterByRawData(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByRawDataController()
        vc.pageProtocol = MKPBSwiftFilterByRawDataModel()
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - 核心 read / config

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBlePositioningTimeout() {
                self.operationFailedBlock(with: "Read Timeout Error", block: failedBlock)
                return
            }

            if !self.readBlePositioningMac() {
                self.operationFailedBlock(with: "Read Number Error", block: failedBlock)
                return
            }

            if !self.readFilterRssi() {
                self.operationFailedBlock(with: "Read Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.readFilterRelationship() {
                self.operationFailedBlock(with: "Read Filter Relationship Error", block: failedBlock)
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

            if !self.configBlePositioningTimeout() {
                self.operationFailedBlock(with: "Config Timeout Error", block: failedBlock)
                return
            }

            if !self.configBlePositioningMac() {
                self.operationFailedBlock(with: "Config Number Error", block: failedBlock)
                return
            }

            if !self.configFilterRssi() {
                self.operationFailedBlock(with: "Config Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.configFilterRelationship() {
                self.operationFailedBlock(with: "Config Filter Relationship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readBlePositioningTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readBlePositioningTimeout(sucBlock: { returnData in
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

    private func configBlePositioningTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configBlePositioningTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBlePositioningMac() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readBlePositioningNumberOfMac(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.number = MKPBSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBlePositioningMac() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configBlePositioningNumberOfMac(Int(number) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterRssi() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readRssiFilterValue(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.rssi = MKPBSwiftValue.int(result?["rssi"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRssi() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configRssiFilterValue(rssi, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterRelationship() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterRelationship(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.relationship = MKPBSwiftValue.int(result?["relationship"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRelationship() -> Bool {
        var success = false
        let filterRelationship = MKPBSwiftFilterRelationship(rawValue: relationship) ?? .null
        MKPBSwiftInterface.pb_configFilterRelationship(filterRelationship, sucBlock: {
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
            let error = NSError(domain: "BleFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if timeout.isEmpty || (Int(timeout) ?? 0) < 1 || (Int(timeout) ?? 0) > 10 {
            return false
        }
        if number.isEmpty || (Int(number) ?? 0) < 1 || (Int(number) ?? 0) > 15 {
            return false
        }
        if rssi < -127 || rssi > 0 {
            return false
        }
        return true
    }
}
