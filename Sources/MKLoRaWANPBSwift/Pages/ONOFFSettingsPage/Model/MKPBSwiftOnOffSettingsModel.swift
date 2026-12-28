//
//  MKPBSwiftOnOffSettingsModel.swift
//  MKLoRaWANPBSwift
//

import Foundation

import MKBaseSwiftModule

/// ON/OFF Settings 页数据模型（对应 OC `MKPBOnOffSettingsModel`）
public class MKPBSwiftOnOffSettingsModel: NSObject {

    /// Shut-Down Payload
    public var payload: Bool = false

    /// OFF by Button
    public var button: Bool = false

    private let readQueue = DispatchQueue(label: "OnOffSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readShutDownPayload() {
                self.operationFailedBlock(with: "Read Shut-Down Payload Error", block: failedBlock)
                return
            }
            if !self.readOffByButton() {
                self.operationFailedBlock(with: "Read OFF by Button Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readShutDownPayload() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readShutDownPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.payload = MKPBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOffByButton() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readTurnOffDeviceByButtonStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.button = MKPBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "OnOffSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
