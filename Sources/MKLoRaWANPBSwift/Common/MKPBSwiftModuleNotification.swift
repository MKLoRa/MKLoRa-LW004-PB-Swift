//
//  MKPBSwiftModuleNotification.swift
//  MKLoRaWANPBSwift
//

import Foundation

/// PB 模块内部使用的通知名（SDK 层的通知名见 `MKPBSwiftDefines.swift`）
public extension Notification.Name {

    /// 返回扫描页面
    static let mk_pb_popToRootViewControllerNotification =
        Notification.Name("mk_pb_popToRootViewControllerNotification")

    /// DFU 升级完成后中央管理器被销毁
    static let mk_pb_centralDeallocNotification =
        Notification.Name("mk_pb_centralDeallocNotification")

    /// DFU 升级开始
    static let mk_pb_startDfuProcessNotification =
        Notification.Name("mk_pb_startDfuProcessNotification")

    /// 进入 Debugger 模式
    static let mk_pb_startDebuggerMode = Notification.Name("mk_pb_startDebuggerMode")

    /// 退出 Debugger 模式
    static let mk_pb_stopDebuggerMode = Notification.Name("mk_pb_stopDebuggerMode")

    /// 需要关闭当前弹窗
    static let mk_pb_needDismissAlert = Notification.Name("mk_pb_needDismissAlert")
}
