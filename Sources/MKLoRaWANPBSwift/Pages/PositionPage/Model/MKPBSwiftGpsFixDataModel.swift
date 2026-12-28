//
//  MKPBSwiftGpsFixDataModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// GPS Fix 页数据模型（对应 OC `MKPBGpsFixDataModel`）
public class MKPBSwiftGpsFixDataModel: NSObject, MKLoRaSwiftLCGpsFixPageProtocol {

    public var timeout: String = ""

    public var pdop: String = ""

    public var timeoutRangeText: String {
        "60 ~ 600"
    }

    public var pdopRangeText: String {
        "25~100"
    }

    private let readQueue = DispatchQueue(label: "GpsFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readGpsPositioningTimeout() {
                self.operationFailedBlock(with: "Read Timeout Error", block: failedBlock)
                return
            }

            if !self.readPDOP() {
                self.operationFailedBlock(with: "Read PDOP Error", block: failedBlock)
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

            if !self.configGpsPositioningTimeout() {
                self.operationFailedBlock(with: "Config Timeout Error", block: failedBlock)
                return
            }

            if !self.configPDOP() {
                self.operationFailedBlock(with: "Config PDOP Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readGpsPositioningTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readGpsPositioningTimeout(sucBlock: { returnData in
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

    private func configGpsPositioningTimeout() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configGpsPositioningTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPDOP() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readPDOPOfGps(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.pdop = MKPBSwiftValue.string(result?["pdop"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPDOP() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configPDOPOfGps(Int(pdop) ?? 0, sucBlock: {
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
            let error = NSError(domain: "GpsFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if timeout.isEmpty || (Int(timeout) ?? 0) < 60 || (Int(timeout) ?? 0) > 600 {
            return false
        }
        if pdop.isEmpty || (Int(pdop) ?? 0) < 25 || (Int(pdop) ?? 0) > 100 {
            return false
        }
        return true
    }
}
