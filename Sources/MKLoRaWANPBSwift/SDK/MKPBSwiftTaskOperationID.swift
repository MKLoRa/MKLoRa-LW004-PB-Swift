//
//  MKPBSwiftTaskOperationID.swift
//  MKLoRaWANPBSwift
//

import Foundation

/// 通信任务 ID（对应 OC `mk_pb_taskOperationID`）
public enum MKPBSwiftTaskOperationID: Int, Sendable {

    case `default` = 0


    // MARK: - Read
    case readDeviceModel // 读取产品型号
    case readFirmware // 读取固件版本
    case readHardware // 读取硬件类型
    case readSoftware // 读取软件版本
    case readManufacturer // 读取厂商信息
    case readDeviceType // 读取产品类型

    // MARK: - 密码特征
    case connectPassword // 连接设备时候发送密码

    // MARK: - 系统参数
    case readBatteryVoltage // 读取电池电压
    case readTurnOffDeviceByButtonStatus // 读取按键关机状态
    case readLowPowerPrompt // 读取低电档位
    case readLowPowerPayload // 读取低点上报状态
    case readDeviceName // 读取设备广播名称
    case readAdvInterval // 读取广播间隔
    case readTxPower // 读取发射功率
    case readBroadcastTimeout // 读取广播超时时长
    case readConnectationNeedPassword // 读取密码开关
    case readPassword // 读取设备连接密码
    case readTimeZone // 读取时区
    case readThreeAxisWakeupThreshold // 读取三轴唤醒触发阈值
    case readThreeAxisWakeupDuration // 读取三轴唤醒判断时间
    case readThreeAxisMotionThreshold // 读取三轴运动触发阈值
    case readThreeAxisMotionDuration // 读取三轴运动判断时间
    case readMotionModeTripEndTimeout // 读取运动结束时间
    case readMacAddress // 读取mac地址
    case readPCBAStatus // 读取产测状态
    case readSelftestStatus // 读取自检故障原因

    // MARK: - 工作模式
    case readShutDownPayloadStatus // 读取关机信息上报状态
    case readWorkMode // 读取工作模式
    case readHeartbeatInterval // 读取心跳包上报间隔
    case readPeriodicModeReportInterval // 读取定期模式定位数据上报间隔
    case readPeriodicModePositioningStrategy // 读取定期模式下定位策略
    case readTimingModeReportingTimePoint // 读取定时上报时间点
    case readTimingModePositioningStrategy // 读取定时模式下定位策略
    case readMotionModeEvents // 读取运动模式事件
    case readMotionModePosStrategyOnStart // 读取运动开始定位策略
    case readMotionModeNumberOfFixOnStart // 读取运动开始定位上报次数
    case readMotionModePosStrategyInTrip // 读取运动中定位策略
    case readMotionModeReportIntervalInTrip // 读取运动中定位间隔
    case readMotionModePosStrategyOnEnd // 读取运动结束定位策略
    case readMotionModeNumberOfFixOnEnd // 读取运动结束定位次数
    case readMotionModeReportIntervalOnEnd // 读取运动结束定位间隔

    // MARK: - 辅助功能
    case readDownlinkPositioningStrategy // 读取下行定位请求定位策略
    case readManDownDetection // 读取ManDown功能开关
    case readManDownPositioningStrategy // 读取ManDown定位策略
    case readManDownDetectionTimeout // 读取ManDown检测超时时间
    case readManDownReportInterval // 读取ManDown定位数据上报间隔
    case readNotifyEventOnManDownStart // 读取ManDown开始时间通知开关
    case readNotifyEventOnManDownEnd // 读取ManDown结束时间通知开关
    case readMotorVibrationIntensity // 读取马达震动强度
    case readAlarmType // 读取报警类型
    case readExitAlarmTypeLongPressTime // 读取退出报警按键触发时长
    case readNotifyEventOnSOSStart // 读取SOS开始事件通知
    case readNotifyEventOnSOSEnd // 读取SOS结束事件通知
    case readSOSPositioningStrategy // 读取SOS报警定位策略
    case readSOSReportInterval // 读取SOS报警定位数据上报间隔
    case readSOSTriggerMode // 读取SOS报警触发方式
    case readNotifyEventOnAlertStart // 读取Alert开始事件通知
    case readNotifyEventOnAlertEnd // 读取Alert结束事件通知
    case readAlertPositioningStrategy // 读取Alert报警定位策略
    case readAlertTriggerMode // 读取Alert报警触发方式

    // MARK: - 位置参数
    case readGpsPositioningTimeout // 读取GPS定位超时时间
    case readPDOPOfGps // 读取PDOP
    case readBlePositioningTimeout // 读取蓝牙定位超时时间
    case readBlePositioningNumberOfMac // 读取蓝牙定位MAC数量
    case readRssiFilterValue // 读取RSSI过滤规则
    case readFilterRelationship // 读取广播内容过滤逻辑
    case readFilterByMacPreciseMatch // 读取精准过滤MAC开关
    case readFilterByMacReverseFilter // 读取反向过滤MAC开关
    case readFilterMACAddressList // 读取MAC过滤列表
    case readFilterByAdvNamePreciseMatch // 读取精准过滤ADV Name开关
    case readFilterByAdvNameReverseFilter // 读取反向过滤ADV Name开关
    case readFilterAdvNameList // 读取ADV Name过滤列表
    case readFilterTypeStatus // 读取过滤设备类型开关
    case readFilterByBeaconStatus // 读取iBeacon类型过滤开关
    case readFilterByBeaconMajorRange // 读取iBeacon类型Major范围
    case readFilterByBeaconMinorRange // 读取iBeacon类型Minor范围
    case readFilterByBeaconUUID // 读取iBeacon类型UUID
    case readFilterByMKBeaconStatus // 读取MKiBeacon类型过滤开关
    case readFilterByMKBeaconMajorRange // 读取MKiBeacon类型Major范围
    case readFilterByMKBeaconMinorRange // 读取MKiBeacon类型Minor范围
    case readFilterByMKBeaconUUID // 读取MKiBeacon类型UUID
    case readFilterByMKBeaconAccStatus // 读取MKiBeacon&ACC类型过滤开关
    case readFilterByMKBeaconAccMajorRange // 读取MKiBeacon&ACC类型Major范围
    case readFilterByMKBeaconAccMinorRange // 读取MKiBeacon&ACC类型Minor范围
    case readFilterByMKBeaconAccUUID // 读取MKiBeacon&ACC类型UUID
    case readFilterByUIDStatus // 读取UID类型过滤开关
    case readFilterByUIDNamespaceID // 读取UID类型过滤的Namespace ID
    case readFilterByUIDInstanceID // 读取UID类型过滤的Instance ID
    case readFilterByURLStatus // 读取URL类型过滤开关
    case readFilterByURLContent // 读取URL过滤的内容
    case readFilterByTLMStatus // 读取TLM过滤开关
    case readFilterByTLMVersion // 读取TLM过滤类型
    case readBXPAccFilterStatus // 读取BeaconX Pro-ACC设备过滤开关
    case readBXPTHFilterStatus // 读取BeaconX Pro-T&H设备过滤开关
    case readFilterByOtherStatus // 读取Other过滤条件开关
    case readFilterByOtherRelationship // 读取Other过滤条件的逻辑关系
    case readFilterByOtherConditions // 读取Other的过滤条件列表

    // MARK: - 设备LoRa参数读取
    case readLorawanRegion // 读取LoRaWAN频段
    case readLorawanModem // 读取LoRaWAN入网类型
    case readLorawanNetworkStatus // 读取LoRaWAN网络状态
    case readLorawanDEVEUI // 读取LoRaWAN DEVEUI
    case readLorawanAPPEUI // 读取LoRaWAN APPEUI
    case readLorawanAPPKEY // 读取LoRaWAN APPKEY
    case readLorawanDEVADDR // 读取LoRaWAN DEVADDR
    case readLorawanAPPSKEY // 读取LoRaWAN APPSKEY
    case readLorawanNWKSKEY // 读取LoRaWAN NWKSKEY
    case readLorawanMessageType // 读取上行数据类型
    case readLorawanCH // 读取LoRaWAN CH
    case readLorawanDR // 读取LoRaWAN DR
    case readLorawanUplinkStrategy // 读取LoRaWAN数据发送策略
    case readLorawanDutyCycleStatus // 读取dutycyle
    case readLorawanDevTimeSyncInterval // 读取同步时间同步间隔
    case readLorawanNetworkCheckInterval // 读取网络确认间隔
    case readLorawanMaxRetransmissionTimes // 读取LoRaWAN重传次数
    case readLorawanADRACKLimit // 读取ADR_ACK_LIMIT
    case readLorawanADRACKDelay // 读取ADR_ACK_DELAY

    // MARK: - 设备控制参数配置
    case powerOff // 关机
    case restartDevice // 配置设备重新入网
    case factoryReset // 设备恢复出厂设置
    case configTurnOffDeviceByButtonStatus // 配置按键关机
    case configLowPowerPrompt // 配置低电百分比
    case configLowPowerPayload // 配置低电状态数据上报开关
    case configDeviceName // 配置设备广播名称
    case configAdvInterval // 配置广播间隔
    case configTxPower // 配置txPower
    case configBroadcastTimeout // 配置广播超时时长
    case configNeedPassword // 配置密码开关
    case configPassword // 配置密码
    case configTimeZone // 配置时区
    case configDeviceTime // 配置时间戳
    case configThreeAxisWakeupThreshold // 配置三轴唤醒触发阈值
    case configThreeAxisWakeupDuration // 配置三轴唤醒判断时间
    case configThreeAxisMotionThreshold // 配置三轴运动触发阈值
    case configThreeAxisMotionDuration // 配置三轴运动判断时间
    case configMotionModeTripEndTimeout // 配置运动结束判断时间

    // MARK: - 工作模式配置
    case configShutDownPayloadStatus // 配置关机信息上报状态
    case configWorkMode // 配置工作模式
    case configHeartbeatInterval // 配置心跳包上报间隔
    case configPeriodicModeReportInterval // 配置定期模式下定位数据上报间隔
    case configPeriodicModePositioningStrategy // 配置定期模式下定位策略
    case configTimingModeReportingTimePoint // 配置定时上报时间点
    case configTimingModePositioningStrategy // 配置定时模式下定位策略
    case configMotionModeEvents // 配置运动模式事件
    case configMotionModePosStrategyOnStart // 配置运动开始定位策略
    case configMotionModeNumberOfFixOnStart // 配置运动开始定位上报次数
    case configMotionModePosStrategyInTrip // 配置运动中定位策略
    case configMotionModeReportIntervalInTrip // 配置运动中定位间隔
    case configMotionModePosStrategyOnEnd // 配置运动结束定位策略
    case configMotionModeNumberOfFixOnEnd // 配置运动结束定位次数
    case configMotionModeReportIntervalOnEnd // 配置运动结束定位间隔

    // MARK: - 辅助功能参数配置
    case configDownlinkPositioningStrategy // 配置下行定位请求定位策略
    case configManDownDetection // 配置ManDown功能开关
    case configManDownPositioningStrategy // 配置ManDown定位策略
    case configManDownDetectionTimeout // 配置ManDown检测超时时间
    case configManDownReportInterval // 配置ManDown定位数据上报间隔
    case configNotifyEventOnManDownStart // 配置ManDown开始事件通知开关
    case configNotifyEventOnManDownEnd // 配置ManDown结束事件通知开关
    case configMotorVibrationIntensity // 配置马达震动强度
    case configAlarmType // 配置报警类型
    case configExitAlarmTypeLongPressTime // 配置退出报警按键触发时长
    case configNotifyEventOnSOSStart // 配置SOS开始事件通知
    case configNotifyEventOnSOSEnd // 配置SOS结束事件通知
    case configSOSPositioningStrategy // 配置SOS报警定位策略
    case configSOSReportInterval // 配置SOS报警定位数据上报间隔
    case configSOSTriggerMode // 配置SOS报警触发方式
    case configNotifyEventOnAlertStart // 配置Alert开始事件通知
    case configNotifyEventOnAlertEnd // 配置Alert结束事件通知
    case configAlertPositioningStrategy // 配置Alert报警定位策略
    case configAlertTriggerMode // 配置Alert报警触发方式

    // MARK: - 定位参数配置
    case configGpsPositioningTimeout // 配置GPS定位超时时间
    case configPDOPOfGps // 配置PDOP
    case configBlePositioningTimeout // 配置蓝牙定位超时时间
    case configBlePositioningNumberOfMac // 配置蓝牙定位mac数量
    case configRssiFilterValue // 配置rssi过滤规则
    case configFilterRelationship // 配置广播内容过滤逻辑
    case configFilterByMacPreciseMatch // 配置精准过滤MAC开关
    case configFilterByMacReverseFilter // 配置反向过滤MAC开关
    case configFilterMACAddressList // 配置MAC过滤规则
    case configFilterByAdvNamePreciseMatch // 配置精准过滤Adv Name开关
    case configFilterByAdvNameReverseFilter // 配置反向过滤Adv Name开关
    case configFilterAdvNameList // 配置Adv Name过滤规则
    case configFilterByBeaconStatus // 配置iBeacon类型过滤开关
    case configFilterByBeaconMajor // 配置iBeacon类型过滤的Major范围
    case configFilterByBeaconMinor // 配置iBeacon类型过滤的Minor范围
    case configFilterByBeaconUUID // 配置iBeacon类型过滤的UUID
    case configFilterByMKBeaconStatus // 配置MKiBeacon类型过滤开关
    case configFilterByMKBeaconMajor // 配置MKiBeacon类型过滤的Major范围
    case configFilterByMKBeaconMinor // 配置MKiBeacon类型过滤的Minor范围
    case configFilterByMKBeaconUUID // 配置MKiBeacon类型过滤的UUID
    case configFilterByMKBeaconAccStatus // 配置MKiBeacon&ACC类型过滤开关
    case configFilterByMKBeaconAccMajor // 配置iBeacon类型过滤的Major范围
    case configFilterByMKBeaconAccMinor // 配置iBeacon类型过滤的Minor范围
    case configFilterByMKBeaconAccUUID // 配置iBeacon类型过滤的UUID
    case configFilterByUIDStatus // 配置UID类型过滤的开关状态
    case configFilterByUIDNamespaceID // 配置UID类型过滤的Namespace ID
    case configFilterByUIDInstanceID // 配置UID类型过滤的Instance ID
    case configFilterByURLStatus // 配置URL类型过滤的开关状态
    case configFilterByURLContent // 配置URL类型过滤的内容
    case configFilterByTLMStatus // 配置TLM过滤开关
    case configFilterByTLMVersion // 配置TLM过滤数据类型
    case configBXPAccFilterStatus // 配置BeaconX Pro-ACC设备过滤开关
    case configBXPTHFilterStatus // 配置BeaconX Pro-TH设备过滤开关
    case configFilterByOtherStatus // 配置Other过滤关系开关
    case configFilterByOtherRelationship // 配置Other过滤条件逻辑关系
    case configFilterByOtherConditions // 配置Other过滤条件列表

    // MARK: - 设备LoRa参数配置
    case configRegion // 配置LoRaWAN的region
    case configModem // 配置LoRaWAN的入网类型
    case configDEVEUI // 配置LoRaWAN的devEUI
    case configAPPEUI // 配置LoRaWAN的appEUI
    case configAPPKEY // 配置LoRaWAN的appKey
    case configDEVADDR // 配置LoRaWAN的DevAddr
    case configAPPSKEY // 配置LoRaWAN的APPSKEY
    case configNWKSKEY // 配置LoRaWAN的NwkSKey
    case configMessageType // 配置LoRaWAN的message type
    case configCHValue // 配置LoRaWAN的CH值
    case configDRValue // 配置LoRaWAN的DR值
    case configUplinkStrategy // 配置LoRaWAN数据发送策略
    case configDutyCycleStatus // 配置LoRaWAN的duty cycle
    case configTimeSyncInterval // 配置LoRaWAN的同步指令间隔
    case configNetworkCheckInterval // 配置LoRaWAN的LinkCheckReq间隔
    case configMaxRetransmissionTimes // 配置LoRaWAN的重传次数
    case configLorawanADRACKLimit // 配置ADR_ACK_LIMIT
    case configLorawanADRACKDelay // 配置ADR_ACK_DELAY
}
