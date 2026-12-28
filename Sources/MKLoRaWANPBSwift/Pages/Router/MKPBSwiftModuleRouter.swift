//
//  MKPBSwiftModuleRouter.swift
//  MKLoRaWANPBSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// 模块页面路由（替代 OC CTMediator 的 `Target_LoRaWANPB_Module`）
@MainActor
public enum MKPBSwiftModuleRouter {

    /// 扫描页面
    public static func scanController() -> UIViewController {
        MKPBSwiftScanController()
    }

    /// 关于页面
    public static func aboutController() -> UIViewController {
        let vc = MKLoRaSwiftAboutController()
        vc.pageProtocol = MKPBSwiftAboutModel()
        return vc
    }
}
