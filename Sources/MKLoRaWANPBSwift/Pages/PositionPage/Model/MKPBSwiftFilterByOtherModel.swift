//
//  MKPBSwiftFilterByOtherModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// Other 过滤条件模型（对应 OC `MKPBFilterRawAdvDataModel`）
public class MKPBSwiftFilterRawAdvDataModel: NSObject, MKPBSwiftBLEFilterRawDataProtocol {

    /// 过滤的数据类型，1 字节的 16 进制字符串
    public var dataType: String = ""

    /// 过滤数据的起始位置
    public var minIndex: Int = 0

    /// 过滤数据的结束位置
    public var maxIndex: Int = 0

    /// 过滤的内容
    public var rawData: String = ""

    public func update(with model: MKLoRaSwiftFilterRawAdvDataModel) {
        dataType = model.dataType
        minIndex = model.minIndex
        maxIndex = model.maxIndex
        rawData = model.rawData
    }

    public func validParams() -> Bool {
        if dataType.isEmpty {
            //新需求，DataType为空等同于00，
            dataType = "00"
        }
        if dataType == "00" {
            minIndex = 0
            maxIndex = 0
        }
        if dataType.isEmpty || dataType.count != 2 || !MKSwiftBleSDKAdopter.checkHexCharacter(dataType) {
            return false
        }
        if minIndex == 0 && maxIndex == 0 {
            if rawData.isEmpty || rawData.count > 58
                || !MKSwiftBleSDKAdopter.checkHexCharacter(rawData) || (rawData.count % 2 != 0) {
                return false
            }
            return true
        }
        if minIndex < 0 || minIndex > 29 || maxIndex < 0 || maxIndex > 29 {
            return false
        }
        if minIndex == 0 && maxIndex != 0 {
            return false
        }
        if maxIndex < minIndex {
            return false
        }
        if rawData.isEmpty || rawData.count > 58 || !MKSwiftBleSDKAdopter.checkHexCharacter(rawData) {
            return false
        }
        let totalLen = (maxIndex - minIndex + 1) * 2
        if totalLen > 58 || rawData.count != totalLen {
            return false
        }
        return true
    }
}

/// Other Type Filter 页数据模型（对应 OC `MKPBFilterByOtherModel`）
public class MKPBSwiftFilterByOtherModel: NSObject, MKLoRaSwiftFilterByOtherPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    /// 0:A  1:A & B  2:A | B  3:A & B & C  4:(A & B) | C  5:A | B | C
    public var relationship: Int = 0

    /// 当前过滤条件列表（对应设备返回的 conditionList，key: type/start/end/data）
    public var rawDataList: [[String: Any]] = []

    private let readQueue = DispatchQueue(label: "filterOtherQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readRelationship() {
                self.operationFailedBlock(with: "Read Relationship Error", block: failedBlock)
                return
            }

            if !self.readConditions() {
                self.operationFailedBlock(with: "Read Conditions Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configWithRawDataList(_ list: [MKLoRaSwiftFilterRawAdvDataModel],
                                      relationship: MKLoRaSwiftFilterByOtherType,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (NSError) -> Void) {
        var tempList: [MKPBSwiftFilterRawAdvDataModel] = []
        for model in list {
            let tempModel = MKPBSwiftFilterRawAdvDataModel()
            tempModel.update(with: model)
            tempList.append(tempModel)
        }
        configData(rawDataList: tempList,
                   relationship: MKPBSwiftFilterByOther(rawValue: relationship.rawValue) ?? .a,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    public func configData(rawDataList: [MKPBSwiftFilterRawAdvDataModel],
                           relationship: MKPBSwiftFilterByOther,
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configConditions(rawDataList) {
                self.operationFailedBlock(with: "Config Conditions Error", block: failedBlock)
                return
            }

            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configRelationship(relationship) {
                self.operationFailedBlock(with: "Config Relationship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByOtherStatus(sucBlock: { returnData in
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

    private func configFilterStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configFilterByOtherStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRelationship() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByOtherRelationship(sucBlock: { returnData in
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

    private func configRelationship(_ relationship: MKPBSwiftFilterByOther) -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configFilterByOtherRelationship(relationship, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readConditions() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByOtherConditions(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.rawDataList = result?["conditionList"] as? [[String: Any]] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configConditions(_ list: [MKPBSwiftFilterRawAdvDataModel]) -> Bool {
        var success = false
        var tempList: [MKPBSwiftBLEFilterRawDataProtocol] = []
        for model in list {
            let tempModel = MKPBSwiftFilterRawAdvDataModel()
            tempModel.dataType = model.dataType
            tempModel.minIndex = model.minIndex
            tempModel.maxIndex = model.maxIndex
            tempModel.rawData = model.rawData
            tempList.append(tempModel)
        }
        MKPBSwiftInterface.pb_configFilterByOtherConditions(tempList, sucBlock: {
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
            let error = NSError(domain: "filterOtherParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
