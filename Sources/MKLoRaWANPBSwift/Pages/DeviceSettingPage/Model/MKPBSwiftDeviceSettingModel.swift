//
//  MKPBSwiftDeviceSettingModel.swift
//  MKLoRaWANPBSwift
//

import Foundation

/// Device Settings 页面数据模型（对应 OC `MKPBDeviceSettingModel`）
public class MKPBSwiftDeviceSettingModel: NSObject {

    /// Current Time Zone
    public var timeZone = 0

    /// 0:10%  1:20%   2:30%   3:40%   4:50%   5:60%
    public var lowPowerPrompt = 0

    /// Low Power Payload
    public var payload = false

    /// 0:No  1:Low  2:Medium  3:High
    public var vibrationIntensity = 0

    private let readQueue = DispatchQueue(label: "DeviceSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeZone() {
                self.operationFailedBlock(with: "Read Time Zone Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPrompt() {
                self.operationFailedBlock(with: "Read Low Power Prompt Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayload() {
                self.operationFailedBlock(with: "Read Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.readVibrationIntensity() {
                self.operationFailedBlock(with: "Read Vibration Intensity Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTimeZone() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readTimeZone(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeZone = MKPBSwiftValue.int(result?["timeZone"]) + 24
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPrompt() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readLowPowerPrompt(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let value = MKPBSwiftValue.int(result?["value"])
            if value > 0 && value <= 10 {
                self.lowPowerPrompt = 0
            } else if value > 10 && value <= 20 {
                self.lowPowerPrompt = 1
            } else if value > 20 && value <= 30 {
                self.lowPowerPrompt = 2
            } else if value > 30 && value <= 40 {
                self.lowPowerPrompt = 3
            } else if value > 40 && value <= 50 {
                self.lowPowerPrompt = 4
            } else if value > 50 && value <= 60 {
                self.lowPowerPrompt = 5
            } else {
                self.lowPowerPrompt = 0
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readLowPowerPayload(sucBlock: { returnData in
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

    private func readVibrationIntensity() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readMotorVibrationIntensity(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let intensity = MKPBSwiftValue.int(result?["intensity"])
            if intensity > 0 && intensity < 10 {
                self.vibrationIntensity = 0
            } else if intensity >= 10 && intensity < 50 {
                self.vibrationIntensity = 1
            } else if intensity >= 50 && intensity < 80 {
                self.vibrationIntensity = 2
            } else if intensity >= 80 && intensity < 100 {
                self.vibrationIntensity = 3
            } else {
                self.vibrationIntensity = 0
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "DeviceSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
