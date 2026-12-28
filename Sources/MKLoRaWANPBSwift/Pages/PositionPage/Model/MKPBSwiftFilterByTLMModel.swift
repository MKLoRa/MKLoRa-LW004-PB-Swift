//
//  MKPBSwiftFilterByTLMModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-TLM Filter 页数据模型（对应 OC `MKPBFilterByTLMModel`）
public class MKPBSwiftFilterByTLMModel: NSObject, MKLoRaSwiftFilterByTLMPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    /// 0:过滤所有TLM  1:过滤非加密类型TLM 2:过滤加密类型TLM
    public var tlm: Int = 0

    private let readQueue = DispatchQueue(label: "filterTLMQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readTLMVersion() {
                self.operationFailedBlock(with: "Read TLM Version Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configTLMVersion() {
                self.operationFailedBlock(with: "Config TLM Version Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configFilterStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        self.isOn = isOn
        readQueue.async {
            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configTLMVersion(_ version: Int,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (NSError) -> Void) {
        tlm = version
        readQueue.async {
            if !self.configTLMVersion() {
                self.operationFailedBlock(with: "Config TLM Version Error", block: failedBlock)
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
        MKPBSwiftInterface.pb_readFilterByTLMStatus(sucBlock: { returnData in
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
        MKPBSwiftInterface.pb_configFilterByTLMStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTLMVersion() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByTLMVersion(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.tlm = MKPBSwiftValue.int(result?["version"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTLMVersion() -> Bool {
        var success = false
        let version = MKPBSwiftFilterByTLMVersion(rawValue: tlm) ?? .null
        MKPBSwiftInterface.pb_configFilterByTLMVersion(version, sucBlock: {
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
            let error = NSError(domain: "filterTLMParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
