//
//  MKPBSwiftAlarmFunctionModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule

/// Alarm Function 页数据模型（对应 OC `MKPBAlarmFunctionModel`）
public class MKPBSwiftAlarmFunctionModel: NSObject {

    /// 0: NO, 1:Alert 2:SOS
    public var alarmType: Int = 0

    /// 长按退出报警的时长，5~15
    public var pressTime: String = ""

    private let readQueue = DispatchQueue(label: "AlarmFunctionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAlarmType() {
                self.operationFailedBlock(with: "Read Alarm Type Error", block: failedBlock)
                return
            }
            if !self.readPressTime() {
                self.operationFailedBlock(with: "Read Press Time Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAlarmType() {
                self.operationFailedBlock(with: "Config Alarm Type Error", block: failedBlock)
                return
            }
            if !self.configPressTime() {
                self.operationFailedBlock(with: "Config Press Time Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readAlarmType() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readAlarmType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.alarmType = MKPBSwiftValue.int(result?["alarmType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAlarmType() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configAlarmType(MKPBSwiftAlarmType(rawValue: alarmType) ?? .no, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPressTime() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readExitAlarmTypeLongPressTime(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.pressTime = MKPBSwiftValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPressTime() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configExitAlarmTypeLongPressTime(Int(pressTime) ?? 0, sucBlock: {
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
            let error = NSError(domain: "AlarmFunctionParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(pressTime) || (Int(pressTime) ?? 0) < 5 || (Int(pressTime) ?? 0) > 15 {
            return false
        }
        return true
    }
}
