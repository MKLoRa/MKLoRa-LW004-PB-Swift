//
//  MKPBSwiftFilterByRawDataModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter by Raw Data 页数据模型（对应 OC `MKPBFilterByRawDataModel`）
public class MKPBSwiftFilterByRawDataModel: NSObject, MKLoRaSwiftFilterByRawDataPageProtocol {

    public var pageTitle: String? = "Filter by Raw Data"

    public var iBeacon: Bool = false

    public var uid: Bool = false

    public var url: Bool = false

    public var tlm: Bool = false

    /// PB 的 MKiBeacon 即共享页面的 BXP-iBeacon
    public var mk_iBeacon: Bool = false

    /// PB 的 MKiBeacon&ACC
    public var mk_iBeaconAcc: Bool = false

    public var bxpAcc: Bool = false

    public var bxpTH: Bool = false

    public var other: Bool = false

    /// PB 硬件没有 BXP-Device Info 过滤类型
    public var bxpDeviceInfo: Bool = false

    public var bxpBeacon: Bool {
        get {
            mk_iBeacon
        }
        set {
            mk_iBeacon = newValue
        }
    }

    public var bxpButton: Bool = false

    public var bxpTag: Bool = false

    public var pir: Bool = false

    public var tof: Bool = false

    public var nanoBeacon: Bool = false

    private let readQueue = DispatchQueue(label: "FilterByRawDataQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func supportedRawDataTypesForSection2() -> [MKLoRaSwiftFilterByRawDataType] {
        [.other]
    }

    public func pushFilterController(forRawType rawType: MKLoRaSwiftFilterByRawDataType,
                                     navController: UINavigationController?) {
        switch rawType {
        case .iBeacon:
            let vc = MKLoRaSwiftFilterByBeaconController()
            let model = MKPBSwiftFilterByBeaconModel()
            model.pageType = .beacon
            model.pageTitle = "iBeacon Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneUID:
            let vc = MKLoRaSwiftFilterByUIDController()
            let model = MKPBSwiftFilterByUIDModel()
            model.pageTitle = "Eddystone-UID Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneURL:
            let vc = MKLoRaSwiftFilterByURLController()
            let model = MKPBSwiftFilterByURLModel()
            model.pageTitle = "Eddystone-URL Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneTLM:
            let vc = MKLoRaSwiftFilterByTLMController()
            let model = MKPBSwiftFilterByTLMModel()
            model.pageTitle = "Eddystone-TLM Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .bxpBeacon:
            let vc = MKLoRaSwiftFilterByBeaconController()
            let model = MKPBSwiftFilterByBeaconModel()
            model.pageType = .bxpBeacon
            model.pageTitle = "MKiBeacon Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .other:
            let vc = MKLoRaSwiftFilterByOtherController()
            let model = MKPBSwiftFilterByOtherModel()
            model.pageTitle = "Other Type Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        default:
            return
        }
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterByRawDataStatus() {
                self.operationFailedBlock(with: "Read Data Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 配置 BXP-Device Info 过滤开关，PB 硬件不支持该过滤类型
    public func configBXPDeviceInfoStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (NSError) -> Void) {
        failedBlock(NSError(domain: "FilterByRawDataParams",
                            code: -999,
                            userInfo: ["errorInfo": "BXP-Device Info filter is not supported."]))
    }

    /// 配置 BXP-ACC 过滤开关
    public func configBXPAccStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKPBSwiftInterface.pb_configBXPAccFilterStatus(isOn, sucBlock: {
            self.bxpAcc = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    /// 配置 BXP-T&H 过滤开关
    public func configBXPTHStatus(_ isOn: Bool,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (NSError) -> Void) {
        MKPBSwiftInterface.pb_configBXPTHFilterStatus(isOn, sucBlock: {
            self.bxpTH = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    // MARK: - Private method

    private func readFilterByRawDataStatus() -> Bool {
        var success = false
        MKPBSwiftInterface.pb_readFilterTypeStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.other = MKPBSwiftValue.bool(result?["unknown"])
            self.iBeacon = MKPBSwiftValue.bool(result?["iBeacon"])
            self.uid = MKPBSwiftValue.bool(result?["uid"])
            self.url = MKPBSwiftValue.bool(result?["url"])
            self.tlm = MKPBSwiftValue.bool(result?["tlm"])
            self.bxpAcc = MKPBSwiftValue.bool(result?["bxp_acc"])
            self.bxpTH = MKPBSwiftValue.bool(result?["bxp_th"])
            self.mk_iBeacon = MKPBSwiftValue.bool(result?["mk_iBeacon"])
            self.mk_iBeaconAcc = MKPBSwiftValue.bool(result?["mk_iBeacon_acc"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "FilterByRawDataParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
