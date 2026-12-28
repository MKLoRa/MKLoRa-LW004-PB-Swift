//
//  MKPBSwiftAboutModel.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKPBAboutModel`）
public class MKPBSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW004-PB"
        // 与 OC 一致：App 版本号写死在模型里
        appVersionLabel = "APP Version:1.0.2"
        firmwareLabel = "FW Version:V3.1"
    }

    public var aboutIcon: UIImage? {
        MKPBSwiftResource.icon(name: "pb_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKPBSwiftResource.icon(name: "pb_aboutBottomIcon")
    }
}
