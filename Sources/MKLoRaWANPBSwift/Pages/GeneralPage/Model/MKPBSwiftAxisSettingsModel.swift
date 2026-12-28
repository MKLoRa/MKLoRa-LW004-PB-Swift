//
//  MKPBSwiftAxisSettingsModel.swift
//  MKLoRaWANPBSwift
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 3-Axis Settings 页数据模型（对应 OC `MKPBAxisSettingsModel`）
public class MKPBSwiftAxisSettingsModel: NSObject, MKLoRaSwiftAxisSettingPageProtocol {

    /// Motion Wakeup Threshold
    public var wakeupThreshold: String = ""

    /// Motion Wakeup Duration
    public var wakeupDuration: String = ""

    /// Motion Threshold
    public var motionThreshold: String = ""

    /// Motion Duration
    public var motionDuration: String = ""

    private let readQueue = DispatchQueue(label: "AxisSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftAxisSettingPageProtocol

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readWakeupThreshold() {
                self.operationFailedBlock(with: "Read Wakeup Threshold Errro", block: failedBlock)
                return
            }
            if !self.readWakeupDuration() {
                self.operationFailedBlock(with: "Read Wakeup Duration Error", block: failedBlock)
                return
            }
            if !self.readMotionThreshold() {
                self.operationFailedBlock(with: "Read Motion Threshold Error", block: failedBlock)
                return
            }
            if !self.readMotionDuration() {
                self.operationFailedBlock(with: "Read Motion Duration Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configWakeupThreshold() {
                self.operationFailedBlock(with: "Config Wakeup Threshold Errro", block: failedBlock)
                return
            }
            if !self.configWakeupDuration() {
                self.operationFailedBlock(with: "Config Wakeup Duration Error", block: failedBlock)
                return
            }
            if !self.configMotionThreshold() {
                self.operationFailedBlock(with: "Config Motion Threshold Error", block: failedBlock)
                return
            }
            if !self.configMotionDuration() {
                self.operationFailedBlock(with: "Config Motion Duration Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readWakeupThreshold() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readThreeAxisWakeupThreshold(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.wakeupThreshold = MKPBSwiftValue.string(result?["threshold"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configWakeupThreshold() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configThreeAxisWakeupThreshold(Int(wakeupThreshold) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readWakeupDuration() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readThreeAxisWakeupDuration(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.wakeupDuration = MKPBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configWakeupDuration() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configThreeAxisWakeupDuration(Int(wakeupDuration) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMotionThreshold() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readThreeAxisMotionThreshold(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.motionThreshold = MKPBSwiftValue.string(result?["threshold"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionThreshold() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configThreeAxisMotionThreshold(Int(motionThreshold) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMotionDuration() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readThreeAxisMotionDuration(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.motionDuration = MKPBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionDuration() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configThreeAxisMotionDuration(Int(motionDuration) ?? 0, sucBlock: {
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
            let error = NSError(domain: "AxisSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        guard MKValid.isStringValid(wakeupThreshold),
              let wakeupThresholdValue = Int(wakeupThreshold),
              wakeupThresholdValue >= 1,
              wakeupThresholdValue <= 20 else {
            return false
        }
        guard MKValid.isStringValid(wakeupDuration),
              let wakeupDurationValue = Int(wakeupDuration),
              wakeupDurationValue >= 1,
              wakeupDurationValue <= 10 else {
            return false
        }
        guard MKValid.isStringValid(motionThreshold),
              let motionThresholdValue = Int(motionThreshold),
              motionThresholdValue >= 10,
              motionThresholdValue <= 250 else {
            return false
        }
        guard MKValid.isStringValid(motionDuration),
              let motionDurationValue = Int(motionDuration),
              motionDurationValue >= 1,
              motionDurationValue <= 50 else {
            return false
        }
        return true
    }
}
