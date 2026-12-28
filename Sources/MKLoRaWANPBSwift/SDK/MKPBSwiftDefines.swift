//
//  MKPBSwiftDefines.swift
//  MKLoRaWANPBSwift
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_pb_peripheralConnectStateChangedNotification =
        Notification.Name("mk_pb_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_pb_centralManagerStateChangedNotification =
        Notification.Name("mk_pb_centralManagerStateChangedNotification")

    /// 设备断开连接的类型通知
    static let mk_pb_deviceDisconnectTypeNotification =
        Notification.Name("mk_pb_deviceDisconnectTypeNotification")
}

// MARK: - 枚举

/// 设备连接状态（对应 OC `mk_pb_centralConnectStatus`）
public enum MKPBSwiftCentralConnectStatus: Int, Sendable {
    /// 未知状态
    case unknow = 0
    /// 正在连接
    case connecting
    /// 连接成功
    case connected
    /// 连接失败
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_pb_centralManagerStatus`）
public enum MKPBSwiftCentralManagerStatus: Int, Sendable {
    /// 不可用
    case unable = 0
    /// 可用状态
    case enable
}

/// 设备工作模式（对应 OC `mk_pb_deviceMode`）
public enum MKPBSwiftDeviceMode: Int, Sendable {
    /// Standby mode
    case standbyMode = 0
    /// Timing mode
    case timingMode
    /// Periodic mode
    case periodicMode
    /// Motion Mode
    case motionMode
}

/// 定位策略（对应 OC `mk_pb_positioningStrategy`）
public enum MKPBSwiftPositioningStrategy: Int, Sendable {
    case ble = 0
    case gps
    case bleAndGps
}

/// 报警类型（对应 OC `mk_pb_alarmType`）
public enum MKPBSwiftAlarmType: Int, Sendable {
    case no = 0
    case alert
    case sos
}

/// SOS 触发方式（对应 OC `mk_pb_sosTriggerMode`）
public enum MKPBSwiftSOSTriggerMode: Int, Sendable {
    case doubleClick = 0
    case tripleClick
    case longPressOneSec
    case longPressTwoSec
    case longPressThreeSec
    case longPressFourSec
    case longPressFiveSec
}

/// Alert 触发方式（对应 OC `mk_pb_alertTriggerMode`）
public enum MKPBSwiftAlertTriggerMode: Int, Sendable {
    case singleClick = 0
    case doubleClick
    case longPressOneSec
    case longPressTwoSec
    case longPressThreeSec
    case longPressFourSec
    case longPressFiveSec
}

/// 两种蓝牙过滤规则之间的关系（对应 OC `mk_pb_filterRelationship`）
public enum MKPBSwiftFilterRelationship: Int, Sendable {
    case null = 0
    case mac
    case advName
    case rawData
    case advNameAndRawData
    case macAndadvNameAndRawData
    case advNameOrRawData
}

/// TLM 过滤类型（对应 OC `mk_pb_filterByTLMVersion`）
public enum MKPBSwiftFilterByTLMVersion: Int, Sendable {
    /// Do not filter data.
    case null = 0
    /// Unencrypted TLM data.
    case version0
    /// Encrypted TLM data.
    case version1
}

/// Other 过滤条件关系（对应 OC `mk_pb_filterByOther`）
public enum MKPBSwiftFilterByOther: Int, Sendable {
    /// Filter by A condition.
    case a = 0
    /// Filter by A & B condition.
    case ab
    /// Filter by A | B condition.
    case aOrB
    /// Filter by A & B & C condition.
    case abc
    /// Filter by (A & B) | C condition.
    case abOrC
    /// Filter by A | B | C condition.
    case aOrBOrC
}

/// LoRaWAN 频段（对应 OC `mk_pb_loraWanRegion`）
public enum MKPBSwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case cn470
    case cn779
    case eu433
    case eu868
    case kr920
    case in865
    case us915
    case ru864
}

/// LoRaWAN 入网方式（对应 OC `mk_pb_loraWanModem`）
public enum MKPBSwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN 消息类型（对应 OC `mk_pb_loraWanMessageType`）
public enum MKPBSwiftLoRaWANMessageType: Int, Sendable {
    /// Non-acknowledgement frame.
    case unconfirmMessage = 0
    /// Confirm the frame.
    case confirmMessage
}

/// 蓝牙发射功率（对应 OC `mk_pb_txPower`）
public enum MKPBSwiftTxPower: Int, Sendable {
    /// -40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
}

// MARK: - 协议

/// BLE 过滤原始数据（对应 OC `mk_pb_BLEFilterRawDataProtocol`）
public protocol MKPBSwiftBLEFilterRawDataProtocol: AnyObject {
    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the
    /// International Bluetooth Organization, 1 byte of hexadecimal data
    var dataType: String { get set }
    /// Data location to start filtering.
    var minIndex: Int { get set }
    /// Data location to end filtering.
    var maxIndex: Int { get set }
    /// The currently filtered content. If minIndex==0,maxIndex must be 0.The data length should be
    /// maxIndex-minIndex, if maxIndex=0&&minIndex==0, the item length is not checked whether it meets
    /// the requirements.MAX length:29 Bytes
    var rawData: String { get set }
}

/// 定时模式上报时间点（对应 OC `mk_pb_timingModeReportingTimePointProtocol`）
public protocol MKPBSwiftTimingModeReportingTimePointProtocol: AnyObject {
    /// 0~23
    var hour: Int { get set }
    /// 0:00   1:15   2:30   3:45
    var minuteGear: Int { get set }
}

/// 运动模式事件（对应 OC `mk_pb_motionModeEventsProtocol`）
public protocol MKPBSwiftMotionModeEventsProtocol: AnyObject {
    var notifyEventOnStart: Bool { get set }
    var fixOnStart: Bool { get set }
    var notifyEventInTrip: Bool { get set }
    var fixInTrip: Bool { get set }
    var notifyEventOnEnd: Bool { get set }
    var fixOnEnd: Bool { get set }
}

// MARK: - Delegate

/// 扫描代理（对应 OC `mk_pb_centralManagerScanDelegate`）
public protocol MKPBSwiftCentralManagerScanDelegate: AnyObject {

    /// 扫描到新设备
    ///
    /// ```
    /// [
    ///   "rssi": -55,
    ///   "peripheral": CBPeripheral,
    ///   "deviceName": "LW004-PB",
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "voltage": "3.333",        // V
    ///   "battery": "100",          // battery power
    ///   "needPassword": false,
    ///   "deviceMode": "1",         // 1:Standby mode 2:Timing Mode 3:Periodic mode
    ///   "deviceState": "1",        // 1:Alert 2:SOS 3:ManDown 4:Downlink request positioning.
    ///   "connectable": true,
    ///   "txPower": -4
    /// ]
    /// ```
    func mk_pb_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKPBSwiftCentralManagerScanDelegate {

    /// 开始扫描
    func mk_pb_startScan() {}

    /// 停止扫描
    func mk_pb_stopScan() {}
}

/// 日志代理（对应 OC `mk_pb_centralManagerLogDelegate`）
public protocol MKPBSwiftCentralManagerLogDelegate: AnyObject {
    func mk_pb_receiveLog(_ deviceLog: String)
}

// MARK: - 错误构造

public enum MKPBSwiftError {

    /// 中心管理器错误（domain: com.moko.PBCentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.PBCentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务超时错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}

// MARK: - 分帧数据 key（对应 OC `mk_pb_totalNumKey` 等）

enum MKPBSwiftTaskKey {
    static let totalNum = "mk_pb_totalNumKey"
    static let totalIndex = "mk_pb_totalIndexKey"
    static let content = "mk_pb_contentKey"
}
