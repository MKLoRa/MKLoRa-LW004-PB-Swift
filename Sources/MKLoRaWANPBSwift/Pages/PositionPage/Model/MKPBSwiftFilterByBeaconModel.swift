//
//  MKPBSwiftFilterByBeaconModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// iBeacon / MKiBeacon / MKiBeacon&ACC 过滤页数据模型（对应 OC `MKPBFilterByBeaconModel`，
/// 页面类型枚举对应 OC `MKPBFilterByBeaconDefines.h` 的 `mk_pb_filterByBeaconPageType`）
public class MKPBSwiftFilterByBeaconModel: NSObject, MKLoRaSwiftFilterByBeaconPageProtocol {

    public var pageTitle: String = ""

    public var pageType: MKLoRaSwiftFilterByBeaconPageType = .beacon

    public var isOn: Bool = false

    public var uuid: String = ""

    public var minMajor: String = ""

    public var maxMajor: String = ""

    public var minMinor: String = ""

    public var maxMinor: String = ""

    private let readQueue = DispatchQueue(label: "filterBeaconQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        if pageType == .beacon {
            readBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeacon {
            readMKBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeaconAcc {
            readMKBeaconAccData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        DispatchQueue.main.async {
            sucBlock()
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        if pageType == .beacon {
            configBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeacon {
            configMKBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeaconAcc {
            configMKBeaconAccData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        DispatchQueue.main.async {
            sucBlock()
        }
    }

    // MARK: - iBeacon

    private func readBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBeaconFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterMajor() {
                self.operationFailedBlock(with: "Read Beacon Major Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterMinor() {
                self.operationFailedBlock(with: "Read Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterUUID() {
                self.operationFailedBlock(with: "Read Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configBeaconFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterMajor() {
                self.operationFailedBlock(with: "Config Beacon Major Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterMinor() {
                self.operationFailedBlock(with: "Config Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterUUID() {
                self.operationFailedBlock(with: "Config Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readBeaconFilterStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByBeaconStatus(sucBlock: { returnData in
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

    private func configBeaconFilterStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configFilterByBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterMajor() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByBeaconMajorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if MKPBSwiftValue.bool(result?["isOn"]) {
                self.minMajor = MKPBSwiftValue.string(result?["minValue"])
                self.maxMajor = MKPBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterMajor() -> Bool {
        var success = false
        let isOn = !minMajor.isEmpty
        let minValue = Int(minMajor) ?? 0
        let maxValue = Int(maxMajor) ?? 0
        MKPBSwiftInterface.pb_configFilterByBeaconMajor(isOn, minValue: minValue, maxValue: maxValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterMinor() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByBeaconMinorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if MKPBSwiftValue.bool(result?["isOn"]) {
                self.minMinor = MKPBSwiftValue.string(result?["minValue"])
                self.maxMinor = MKPBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterMinor() -> Bool {
        var success = false
        let isOn = !minMinor.isEmpty
        let minValue = Int(minMinor) ?? 0
        let maxValue = Int(maxMinor) ?? 0
        MKPBSwiftInterface.pb_configFilterByBeaconMinor(isOn, minValue: minValue, maxValue: maxValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterUUID() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByBeaconUUID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.uuid = MKPBSwiftValue.string(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterUUID() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configFilterByBeaconUUID(uuid, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - MKiBeacon

    private func readMKBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMKBeaconFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readMKBeaconFilterMajor() {
                self.operationFailedBlock(with: "Read Beacon Major Error", block: failedBlock)
                return
            }

            if !self.readMKBeaconFilterMinor() {
                self.operationFailedBlock(with: "Read Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.readMKBeaconFilterUUID() {
                self.operationFailedBlock(with: "Read Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configMKBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configMKBeaconFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configMKBeaconFilterMajor() {
                self.operationFailedBlock(with: "Config Beacon Major Error", block: failedBlock)
                return
            }

            if !self.configMKBeaconFilterMinor() {
                self.operationFailedBlock(with: "Config Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.configMKBeaconFilterUUID() {
                self.operationFailedBlock(with: "Config Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readMKBeaconFilterStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByMKBeaconStatus(sucBlock: { returnData in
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

    private func configMKBeaconFilterStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configFilterByMKBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMKBeaconFilterMajor() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByMKBeaconMajorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if MKPBSwiftValue.bool(result?["isOn"]) {
                self.minMajor = MKPBSwiftValue.string(result?["minValue"])
                self.maxMajor = MKPBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMKBeaconFilterMajor() -> Bool {
        var success = false
        let isOn = !minMajor.isEmpty
        let minValue = Int(minMajor) ?? 0
        let maxValue = Int(maxMajor) ?? 0
        MKPBSwiftInterface.pb_configFilterByMKBeaconMajor(isOn, minValue: minValue, maxValue: maxValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMKBeaconFilterMinor() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByMKBeaconMinorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if MKPBSwiftValue.bool(result?["isOn"]) {
                self.minMinor = MKPBSwiftValue.string(result?["minValue"])
                self.maxMinor = MKPBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMKBeaconFilterMinor() -> Bool {
        var success = false
        let isOn = !minMinor.isEmpty
        let minValue = Int(minMinor) ?? 0
        let maxValue = Int(maxMinor) ?? 0
        MKPBSwiftInterface.pb_configFilterByMKBeaconMinor(isOn, minValue: minValue, maxValue: maxValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMKBeaconFilterUUID() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByMKBeaconUUID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.uuid = MKPBSwiftValue.string(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMKBeaconFilterUUID() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configFilterByMKBeaconUUID(uuid, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - MKiBeacon&ACC

    private func readMKBeaconAccData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMKBeaconAccFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readMKBeaconAccFilterMajor() {
                self.operationFailedBlock(with: "Read Beacon Major Error", block: failedBlock)
                return
            }

            if !self.readMKBeaconAccFilterMinor() {
                self.operationFailedBlock(with: "Read Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.readMKBeaconAccFilterUUID() {
                self.operationFailedBlock(with: "Read Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configMKBeaconAccData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configMKBeaconAccFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configMKBeaconAccFilterMajor() {
                self.operationFailedBlock(with: "Config Beacon Major Error", block: failedBlock)
                return
            }

            if !self.configMKBeaconAccFilterMinor() {
                self.operationFailedBlock(with: "Config Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.configMKBeaconAccFilterUUID() {
                self.operationFailedBlock(with: "Config Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readMKBeaconAccFilterStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByMKBeaconAccStatus(sucBlock: { returnData in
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

    private func configMKBeaconAccFilterStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configFilterByMKBeaconAccStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMKBeaconAccFilterMajor() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByMKBeaconAccMajorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if MKPBSwiftValue.bool(result?["isOn"]) {
                self.minMajor = MKPBSwiftValue.string(result?["minValue"])
                self.maxMajor = MKPBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMKBeaconAccFilterMajor() -> Bool {
        var success = false
        let isOn = !minMajor.isEmpty
        let minValue = Int(minMajor) ?? 0
        let maxValue = Int(maxMajor) ?? 0
        MKPBSwiftInterface.pb_configFilterByMKBeaconAccMajor(isOn, minValue: minValue, maxValue: maxValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMKBeaconAccFilterMinor() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByMKBeaconAccMinorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if MKPBSwiftValue.bool(result?["isOn"]) {
                self.minMinor = MKPBSwiftValue.string(result?["minValue"])
                self.maxMinor = MKPBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMKBeaconAccFilterMinor() -> Bool {
        var success = false
        let isOn = !minMinor.isEmpty
        let minValue = Int(minMinor) ?? 0
        let maxValue = Int(maxMinor) ?? 0
        MKPBSwiftInterface.pb_configFilterByMKBeaconAccMinor(isOn, minValue: minValue, maxValue: maxValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMKBeaconAccFilterUUID() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterByMKBeaconAccUUID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.uuid = MKPBSwiftValue.string(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMKBeaconAccFilterUUID() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_configFilterByMKBeaconAccUUID(uuid, sucBlock: {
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
            let error = NSError(domain: "filterBeaconParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if uuid.count > 32 || uuid.count % 2 != 0 {
            return false
        }
        if !minMinor.isEmpty && maxMinor.isEmpty {
            return false
        }
        if minMinor.isEmpty && !maxMinor.isEmpty {
            return false
        }
        if !minMinor.isEmpty && !maxMinor.isEmpty {
            if (Int(minMinor) ?? 0) < 0 || (Int(minMinor) ?? 0) > 65535 {
                return false
            }
            if (Int(maxMinor) ?? 0) < (Int(minMinor) ?? 0) || (Int(maxMinor) ?? 0) > 65535 {
                return false
            }
        }

        if !minMajor.isEmpty && maxMajor.isEmpty {
            return false
        }
        if minMajor.isEmpty && !maxMajor.isEmpty {
            return false
        }
        if !minMajor.isEmpty && !maxMajor.isEmpty {
            if (Int(minMajor) ?? 0) < 0 || (Int(minMajor) ?? 0) > 65535 {
                return false
            }
            if (Int(maxMajor) ?? 0) < (Int(minMajor) ?? 0) || (Int(maxMajor) ?? 0) > 65535 {
                return false
            }
        }

        return true
    }
}
