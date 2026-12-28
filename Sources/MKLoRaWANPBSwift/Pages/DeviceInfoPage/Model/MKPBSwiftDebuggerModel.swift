//
//  MKPBSwiftDebuggerModel.swift
//  MKLoRaWANPBSwift
//

import Foundation

import MKLoRaSwiftCommonModule

/// Debugger Mode 页面数据模型（对应 OC `MKPBDebuggerModel`）
public class MKPBSwiftDebuggerModel: NSObject, MKLoRaSwiftDebuggerPageProtocol {

    /// 设备mac地址，由控制器赋值
    public var macAddress = ""

    private var logBlock: ((String) -> Void)?

    private let databaseName = "MKPBLogDB"

    private let tableName = "MKPBLogDataTable"

    // MARK: - MKLoRaSwiftDebuggerPageProtocol

    /// 设备连接状态，由 CentralManager 实时提供
    public var isDeviceConnected: Bool {
        MKPBSwiftCentralManager.shared.connectStatus == .connected
    }

    public func fetchLogData(sucBlock: @escaping ([[String: Any]]) -> Void,
                             failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.readLocalLogs(macAddress: macAddress,
                                                    databaseName: databaseName,
                                                    tableName: tableName,
                                                    sucBlock: { logList in
                                                        sucBlock(logList.map { $0 as [String: Any] })
                                                    },
                                                    failedBlock: failedBlock)
    }

    public func deleteAllLogs(sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.deleteDatas(macAddress: macAddress,
                                                  databaseName: databaseName,
                                                  tableName: tableName,
                                                  sucBlock: sucBlock,
                                                  failedBlock: failedBlock)
    }

    public func insertLogDatas(_ logList: [[String: Any]],
                               macAddress: String,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.insertLogDatas(logList,
                                                     macAddress: macAddress,
                                                     databaseName: databaseName,
                                                     tableName: tableName,
                                                     sucBlock: sucBlock,
                                                     failedBlock: failedBlock)
    }

    public func startDebuggerMode(logBlock: @escaping (String) -> Void) {
        self.logBlock = logBlock
        MKPBSwiftCentralManager.shared.logDelegate = self
        _ = MKPBSwiftCentralManager.shared.notifyLogData(true)
    }

    public func stopDebuggerMode() {
        logBlock = nil
        _ = MKPBSwiftCentralManager.shared.notifyLogData(false)
    }

    // MARK: - MKLoRaSwiftDebuggerPageProtocol optional

    public func debuggerModeStartNotificationName() -> String? {
        Notification.Name.mk_pb_startDebuggerMode.rawValue
    }

    public func debuggerModeStopNotificationName() -> String? {
        Notification.Name.mk_pb_stopDebuggerMode.rawValue
    }

    public func popToRootViewControllerNotificationName() -> String? {
        Notification.Name.mk_pb_popToRootViewControllerNotification.rawValue
    }

    public func peripheralConnectStateChangedNotificationName() -> String? {
        Notification.Name.mk_pb_peripheralConnectStateChangedNotification.rawValue
    }
}

// MARK: - MKPBSwiftCentralManagerLogDelegate
extension MKPBSwiftDebuggerModel: MKPBSwiftCentralManagerLogDelegate {

    public func mk_pb_receiveLog(_ deviceLog: String) {
        guard let logBlock = logBlock, !deviceLog.isEmpty else { return }
        logBlock(deviceLog)
    }
}
