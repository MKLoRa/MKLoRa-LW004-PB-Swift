//
//  MKPBSwiftTaskAdopter.swift
//  MKLoRaWANPBSwift
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 协议数据解析（对应 OC `MKPBTaskAdopter`）
public enum MKPBSwiftTaskAdopter {

    // MARK: - Public method

    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        let readData = characteristic.value ?? Data()
        let uuid = characteristic.uuid
        if uuid == CBUUID(string: "2A24") {
            // 产品型号
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["modeID": tempString], operationID: .readDeviceModel)
        }
        if uuid == CBUUID(string: "2A26") {
            // firmware
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["firmware": tempString], operationID: .readFirmware)
        }
        if uuid == CBUUID(string: "2A27") {
            // hardware
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["hardware": tempString], operationID: .readHardware)
        }
        if uuid == CBUUID(string: "2A28") {
            // soft ware
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["software": tempString], operationID: .readSoftware)
        }
        if uuid == CBUUID(string: "2A29") {
            // manufacturer
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["manufacturer": tempString], operationID: .readManufacturer)
        }
        if uuid == CBUUID(string: "AA00") {
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            var state = ""
            if content.count == 10 {
                state = content.bleSubstring(from: 8, length: 2)
            }
            return dataParserGetDataSuccess(["state": state], operationID: .connectPassword)
        }
        if uuid == CBUUID(string: "AA04") {
            return parseCustomData(readData)
        }
        return [:]
    }

    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.count >= 2 else { return [:] }
        let headerString = readString.bleSubstring(from: 0, length: 2)
        if headerString == "ee" {
            // 分包协议
            return parsePacketData(readData)
        }
        guard headerString == "ed", readString.count >= 8 else { return [:] }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 6, length: 2))
        guard readData.count == dataLen + 4 else { return [:] }
        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        let content = readString.bleSubstring(from: 8, length: dataLen * 2)
        // 不分包协议
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    private static func parsePacketData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.count >= 10 else { return [:] }
        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        if flag == "00" {
            // 读取
            let totalNum = MKSwiftBleSDKAdopter.getDecimalStringWithHex(readString, range: NSRange(location: 6, length: 2))
            let index = MKSwiftBleSDKAdopter.getDecimalStringWithHex(readString, range: NSRange(location: 8, length: 2))
            let len = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 10, length: 2))
            if (Int(index) ?? 0) >= (Int(totalNum) ?? 0) {
                return [:]
            }
            if cmd == "5b" {
                // 读取 Adv Name 过滤规则
                guard readData.count >= 6 + len else { return [:] }
                let subData = readData.subdata(in: 6..<(6 + len))
                let resultDic: [String: Any] = [
                    MKPBSwiftTaskKey.totalNum: totalNum,
                    MKPBSwiftTaskKey.totalIndex: index,
                    MKPBSwiftTaskKey.content: subData,
                ]
                return dataParserGetDataSuccess(resultDic, operationID: .readFilterAdvNameList)
            }
        }
        if flag == "01" {
            // 配置
            var operationID: MKPBSwiftTaskOperationID = .default
            let content = readString.bleSubstring(from: 8, length: 2)
            let success = (content == "01")
            if cmd == "5b" {
                // 配置 Adv Name 过滤规则
                operationID = .configFilterAdvNameList
            }
            return dataParserGetDataSuccess(["success": success], operationID: operationID)
        }
        return [:]
    }

    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        var operationID: MKPBSwiftTaskOperationID = .default
        var resultDic: [String: Any] = [:]

        switch cmd {
        case "05":
            // 读取电池电压
            resultDic = ["voltage": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBatteryVoltage
        case "06":
            // 读取按键关机状态
            resultDic = ["isOn": (content == "01")]
            operationID = .readTurnOffDeviceByButtonStatus
        case "07":
            // 读取低电档位
            resultDic = ["value": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLowPowerPrompt
        case "08":
            // 读取低电上报状态
            resultDic = ["isOn": (content == "01")]
            operationID = .readLowPowerPayload
        case "09":
            // 读取设备广播名称
            let nameData = data.count >= 4 ? data.subdata(in: 4..<data.count) : Data()
            let deviceName = String(data: nameData, encoding: .utf8) ?? ""
            resultDic = ["deviceName": deviceName]
            operationID = .readDeviceName
        case "0a":
            // 读取广播间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readAdvInterval
        case "0b":
            // 读取设备 Tx Power
            resultDic = ["txPower": MKPBSwiftSDKDataAdopter.fetchTxPowerValueString(content)]
            operationID = .readTxPower
        case "0c":
            // 读取广播超时时长
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBroadcastTimeout
        case "0d":
            // 读取密码开关
            resultDic = ["need": (content == "01")]
            operationID = .readConnectationNeedPassword
        case "0e":
            // 读取密码
            let passwordData = data.count >= 4 ? data.subdata(in: 4..<data.count) : Data()
            let password = String(data: passwordData, encoding: .utf8) ?? ""
            resultDic = ["password": password]
            operationID = .readPassword
        case "0f":
            // 读取时区
            resultDic = ["timeZone": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))"]
            operationID = .readTimeZone
        case "11":
            // 读取三轴唤醒触发阈值
            resultDic = ["threshold": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readThreeAxisWakeupThreshold
        case "12":
            // 读取三轴唤醒判断时间
            resultDic = ["duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readThreeAxisWakeupDuration
        case "13":
            // 读取三轴运动触发阈值
            resultDic = ["threshold": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readThreeAxisMotionThreshold
        case "14":
            // 读取三轴运动判断时间
            resultDic = ["duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readThreeAxisMotionDuration
        case "15":
            // 读取运动结束判断时间
            resultDic = ["time": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeTripEndTimeout
        case "17":
            // 读取 MAC 地址
            let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                    content.bleSubstring(from: 0, length: 2), content.bleSubstring(from: 2, length: 2),
                                    content.bleSubstring(from: 4, length: 2), content.bleSubstring(from: 6, length: 2),
                                    content.bleSubstring(from: 8, length: 2), content.bleSubstring(from: 10, length: 2))
            resultDic = ["macAddress": macAddress.uppercased()]
            operationID = .readMacAddress
        case "1b":
            // 读取产测状态
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readPCBAStatus
        case "1c":
            // 读取自检故障原因
            resultDic = ["status": content]
            operationID = .readSelftestStatus
        case "20":
            // 读取关机信息上报状态
            resultDic = ["isOn": (content == "01")]
            operationID = .readShutDownPayloadStatus
        case "21":
            // 读取工作模式
            resultDic = ["mode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readWorkMode
        case "22":
            // 读取心跳包上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readHeartbeatInterval
        case "23":
            // 读取定期模式上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readPeriodicModeReportInterval
        case "24":
            // 读取定期模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readPeriodicModePositioningStrategy
        case "25":
            // 读取定时模式时间点
            resultDic = ["pointList": MKPBSwiftSDKDataAdopter.parseTimingModeReportingTimePoint(content)]
            operationID = .readTimingModeReportingTimePoint
        case "26":
            // 读取定时模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readTimingModePositioningStrategy
        case "27":
            // 读取运动模式事件
            let binaryHex = MKSwiftBleSDKAdopter.binaryByhex(content)
            let fixOnStart = binaryHex.bleSubstring(from: 7, length: 1) == "1"
            let fixInTrip = binaryHex.bleSubstring(from: 6, length: 1) == "1"
            let fixOnEnd = binaryHex.bleSubstring(from: 5, length: 1) == "1"
            let notifyEventOnStart = binaryHex.bleSubstring(from: 4, length: 1) == "1"
            let notifyEventInTrip = binaryHex.bleSubstring(from: 3, length: 1) == "1"
            let notifyEventOnEnd = binaryHex.bleSubstring(from: 2, length: 1) == "1"
            resultDic = [
                "fixOnStart": fixOnStart,
                "fixInTrip": fixInTrip,
                "fixOnEnd": fixOnEnd,
                "notifyEventOnStart": notifyEventOnStart,
                "notifyEventInTrip": notifyEventInTrip,
                "notifyEventOnEnd": notifyEventOnEnd,
            ]
            operationID = .readMotionModeEvents
        case "28":
            // 读取运动开始定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModePosStrategyOnStart
        case "29":
            // 读取运动开始定位上报次数
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeNumberOfFixOnStart
        case "2a":
            // 读取运动中定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModePosStrategyInTrip
        case "2b":
            // 读取运动中定位间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeReportIntervalInTrip
        case "2c":
            // 读取运动结束定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModePosStrategyOnEnd
        case "2d":
            // 读取运动结束定位次数
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeNumberOfFixOnEnd
        case "2e":
            // 读取运动结束定位间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeReportIntervalOnEnd
        case "30":
            // 读取下行定位请求定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readDownlinkPositioningStrategy
        case "31":
            // 读取 ManDown 功能开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readManDownDetection
        case "32":
            // 读取 ManDown 定位请求定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readManDownPositioningStrategy
        case "33":
            // 读取 ManDown 检测超时时间
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readManDownDetectionTimeout
        case "34":
            // 读取 ManDown 定位数据上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readManDownReportInterval
        case "35":
            // 读取 ManDown 开始时间通知开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readNotifyEventOnManDownStart
        case "36":
            // 读取 ManDown 结束时间通知开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readNotifyEventOnManDownEnd
        case "37":
            // 读取马达震动强度
            resultDic = ["intensity": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotorVibrationIntensity
        case "38":
            // 读取报警类型
            resultDic = ["alarmType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readAlarmType
        case "39":
            // 读取长按退出报警的时长
            resultDic = ["time": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readExitAlarmTypeLongPressTime
        case "3a":
            // 读取 SOS 开始事件通知
            resultDic = ["isOn": (content == "01")]
            operationID = .readNotifyEventOnSOSStart
        case "3b":
            // 读取 SOS 结束事件通知
            resultDic = ["isOn": (content == "01")]
            operationID = .readNotifyEventOnSOSEnd
        case "3c":
            // 读取 SOS 报警定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readSOSPositioningStrategy
        case "3d":
            // 读取 SOS 报警的定位数据上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readSOSReportInterval
        case "3e":
            // 读取 SOS 报警触发方式
            resultDic = ["triggerMode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readSOSTriggerMode
        case "3f":
            // 读取 Alert 开始事件通知
            resultDic = ["isOn": (content == "01")]
            operationID = .readNotifyEventOnAlertStart
        case "40":
            // 读取 Alert 结束事件通知
            resultDic = ["isOn": (content == "01")]
            operationID = .readNotifyEventOnAlertEnd
        case "41":
            // 读取 Alert 报警定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readAlertPositioningStrategy
        case "42":
            // 读取 Alert 报警触发方式
            resultDic = ["triggerMode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readAlertTriggerMode
        case "50":
            // 读取 GPS 定位超时时间
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readGpsPositioningTimeout
        case "51":
            // 读取 PDOP
            resultDic = ["pdop": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readPDOPOfGps
        case "52":
            // 读取蓝牙定位超时时间
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBlePositioningTimeout
        case "53":
            // 读取蓝牙定位 MAC 数量
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBlePositioningNumberOfMac
        case "54":
            // 读取 RSSI 过滤规则
            resultDic = ["rssi": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))"]
            operationID = .readRssiFilterValue
        case "55":
            // 读取广播内容过滤逻辑
            resultDic = ["relationship": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readFilterRelationship
        case "56":
            // 读取精准过滤 MAC 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByMacPreciseMatch
        case "57":
            // 读取反向过滤 MAC 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByMacReverseFilter
        case "58":
            // 读取 MAC 过滤列表
            resultDic = ["macList": MKPBSwiftSDKDataAdopter.parseFilterMacList(content)]
            operationID = .readFilterMACAddressList
        case "59":
            // 读取精准过滤 Adv Name 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByAdvNamePreciseMatch
        case "5a":
            // 读取反向过滤 Adv Name 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByAdvNameReverseFilter
        case "5c":
            // 读取过滤设备类型开关
            resultDic = [
                "unknown": content.bleSubstring(from: 0, length: 2) == "01",
                "iBeacon": content.bleSubstring(from: 2, length: 2) == "01",
                "uid": content.bleSubstring(from: 4, length: 2) == "01",
                "url": content.bleSubstring(from: 6, length: 2) == "01",
                "tlm": content.bleSubstring(from: 8, length: 2) == "01",
                "bxp_acc": content.bleSubstring(from: 10, length: 2) == "01",
                "bxp_th": content.bleSubstring(from: 12, length: 2) == "01",
                "mk_iBeacon": content.bleSubstring(from: 14, length: 2) == "01",
                "mk_iBeacon_acc": content.bleSubstring(from: 16, length: 2) == "01",
            ]
            operationID = .readFilterTypeStatus
        case "5d":
            // 读取 iBeacon 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByBeaconStatus
        case "5e":
            // 读取 iBeacon 类型过滤的 Major 范围
            resultDic = rangeResult(content)
            operationID = .readFilterByBeaconMajorRange
        case "5f":
            // 读取 iBeacon 类型过滤的 Minor 范围
            resultDic = rangeResult(content)
            operationID = .readFilterByBeaconMinorRange
        case "60":
            // 读取 iBeacon 类型过滤的 UUID
            resultDic = ["uuid": content]
            operationID = .readFilterByBeaconUUID
        case "61":
            // 读取 MKiBeacon 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByMKBeaconStatus
        case "62":
            // 读取 MKiBeacon 类型过滤的 Major 范围
            resultDic = rangeResult(content)
            operationID = .readFilterByMKBeaconMajorRange
        case "63":
            // 读取 MKiBeacon 类型过滤的 Minor 范围
            resultDic = rangeResult(content)
            operationID = .readFilterByMKBeaconMinorRange
        case "64":
            // 读取 MKiBeacon 类型过滤的 UUID
            resultDic = ["uuid": content]
            operationID = .readFilterByMKBeaconUUID
        case "65":
            // 读取 MKiBeacon&ACC 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByMKBeaconAccStatus
        case "66":
            // 读取 MKiBeacon&ACC 类型过滤的 Major 范围
            resultDic = rangeResult(content)
            operationID = .readFilterByMKBeaconAccMajorRange
        case "67":
            // 读取 MKiBeacon&ACC 类型过滤的 Minor 范围
            resultDic = rangeResult(content)
            operationID = .readFilterByMKBeaconAccMinorRange
        case "68":
            // 读取 MKiBeacon&ACC 类型过滤的 UUID
            resultDic = ["uuid": content]
            operationID = .readFilterByMKBeaconAccUUID
        case "69":
            // 读取 UID 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByUIDStatus
        case "6a":
            // 读取 UID 类型过滤的 Namespace ID
            resultDic = ["namespaceID": content]
            operationID = .readFilterByUIDNamespaceID
        case "6b":
            // 读取 UID 类型过滤的 Instance ID
            resultDic = ["instanceID": content]
            operationID = .readFilterByUIDInstanceID
        case "6c":
            // 读取 URL 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByURLStatus
        case "6d":
            // 读取 URL 类型过滤内容
            var url = ""
            if data.count > 5 {
                let urlData = data.subdata(in: 4..<data.count)
                url = String(data: urlData, encoding: .utf8) ?? ""
            }
            resultDic = ["url": url]
            operationID = .readFilterByURLContent
        case "6e":
            // 读取 TLM 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByTLMStatus
        case "6f":
            // 读取 TLM 过滤数据类型
            resultDic = ["version": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readFilterByTLMVersion
        case "70":
            // 读取 BeaconX Pro-ACC 设备过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readBXPAccFilterStatus
        case "71":
            // 读取 BeaconX Pro-T&H 设备过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readBXPTHFilterStatus
        case "72":
            // 读取 Other 过滤条件开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByOtherStatus
        case "73":
            // 读取 Other 过滤条件的逻辑关系
            resultDic = ["relationship": MKPBSwiftSDKDataAdopter.parseOtherRelationship(content)]
            operationID = .readFilterByOtherRelationship
        case "74":
            // 读取 Other 的过滤条件列表
            resultDic = ["conditionList": MKPBSwiftSDKDataAdopter.parseOtherFilterConditionList(content)]
            operationID = .readFilterByOtherConditions
        case "80":
            // 读取 LoRaWAN 频段
            resultDic = ["region": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanRegion
        case "81":
            // 读取 LoRaWAN 入网类型
            resultDic = ["modem": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanModem
        case "82":
            // 读取 LoRaWAN 网络状态
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanNetworkStatus
        case "83":
            // 读取 LoRaWAN DEVEUI
            resultDic = ["devEUI": content]
            operationID = .readLorawanDEVEUI
        case "84":
            // 读取 LoRaWAN APPEUI
            resultDic = ["appEUI": content]
            operationID = .readLorawanAPPEUI
        case "85":
            // 读取 LoRaWAN APPKEY
            resultDic = ["appKey": content]
            operationID = .readLorawanAPPKEY
        case "86":
            // 读取 LoRaWAN DEVADDR
            resultDic = ["devAddr": content]
            operationID = .readLorawanDEVADDR
        case "87":
            // 读取 LoRaWAN APPSKEY
            resultDic = ["appSkey": content]
            operationID = .readLorawanAPPSKEY
        case "88":
            // 读取 LoRaWAN nwkSkey
            resultDic = ["nwkSkey": content]
            operationID = .readLorawanNWKSKEY
        case "89":
            // 读取 LoRaWAN 上行数据类型
            resultDic = ["messageType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanMessageType
        case "8a":
            // 读取 LoRaWAN CH
            resultDic = [
                "CHL": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "CHH": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readLorawanCH
        case "8b":
            // 读取 LoRaWAN DR
            resultDic = ["DR": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanDR
        case "8c":
            // 读取 LoRaWAN 数据发送策略
            resultDic = [
                "isOn": content.bleSubstring(from: 0, length: 2) == "01",
                "transmissions": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
                "DRL": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 2)),
                "DRH": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 6, length: 2)),
            ]
            operationID = .readLorawanUplinkStrategy
        case "8d":
            // 读取 LoRaWAN duty cycle
            resultDic = ["isOn": (content == "01")]
            operationID = .readLorawanDutyCycleStatus
        case "8e":
            // 读取 LoRaWAN devtime 指令同步间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanDevTimeSyncInterval
        case "8f":
            // 读取 LoRaWAN LinkCheckReq 指令间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanNetworkCheckInterval
        case "90":
            // 读取 LoRaWAN 重传次数
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanMaxRetransmissionTimes
        case "91":
            // 读取 ADR_ACK_LIMIT
            resultDic = ["value": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanADRACKLimit
        case "92":
            // 读取 ADR_ACK_DELAY
            resultDic = ["value": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanADRACKDelay
        default:
            break
        }

        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func rangeResult(_ content: String) -> [String: Any] {
        [
            "isOn": content.bleSubstring(from: 0, length: 2) == "01",
            "maxValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 6, length: 4)),
            "minValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 4)),
        ]
    }

    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID: MKPBSwiftTaskOperationID = .default
        let success = (content == "01")

        switch cmd {
        case "01":
            operationID = .configModem
        case "02":
            operationID = .powerOff
        case "03":
            operationID = .restartDevice
        case "04":
            operationID = .factoryReset
        case "06":
            operationID = .configTurnOffDeviceByButtonStatus
        case "07":
            operationID = .configLowPowerPrompt
        case "08":
            operationID = .configLowPowerPayload
        case "09":
            operationID = .configDeviceName
        case "0a":
            operationID = .configAdvInterval
        case "0b":
            operationID = .configTxPower
        case "0c":
            operationID = .configBroadcastTimeout
        case "0d":
            operationID = .configNeedPassword
        case "0e":
            operationID = .configPassword
        case "0f":
            operationID = .configTimeZone
        case "10":
            operationID = .configDeviceTime
        case "11":
            operationID = .configThreeAxisWakeupThreshold
        case "12":
            operationID = .configThreeAxisWakeupDuration
        case "13":
            operationID = .configThreeAxisMotionThreshold
        case "14":
            operationID = .configThreeAxisMotionDuration
        case "15":
            operationID = .configMotionModeTripEndTimeout
        case "20":
            operationID = .configShutDownPayloadStatus
        case "21":
            operationID = .configWorkMode
        case "22":
            operationID = .configHeartbeatInterval
        case "23":
            operationID = .configPeriodicModeReportInterval
        case "24":
            operationID = .configPeriodicModePositioningStrategy
        case "25":
            operationID = .configTimingModeReportingTimePoint
        case "26":
            operationID = .configTimingModePositioningStrategy
        case "27":
            operationID = .configMotionModeEvents
        case "28":
            operationID = .configMotionModePosStrategyOnStart
        case "29":
            operationID = .configMotionModeNumberOfFixOnStart
        case "2a":
            operationID = .configMotionModePosStrategyInTrip
        case "2b":
            operationID = .configMotionModeReportIntervalInTrip
        case "2c":
            operationID = .configMotionModePosStrategyOnEnd
        case "2d":
            operationID = .configMotionModeNumberOfFixOnEnd
        case "2e":
            operationID = .configMotionModeReportIntervalOnEnd
        case "30":
            operationID = .configDownlinkPositioningStrategy
        case "31":
            operationID = .configManDownDetection
        case "32":
            operationID = .configManDownPositioningStrategy
        case "33":
            operationID = .configManDownDetectionTimeout
        case "34":
            operationID = .configManDownReportInterval
        case "35":
            operationID = .configNotifyEventOnManDownStart
        case "36":
            operationID = .configNotifyEventOnManDownEnd
        case "37":
            operationID = .configMotorVibrationIntensity
        case "38":
            operationID = .configAlarmType
        case "39":
            operationID = .configExitAlarmTypeLongPressTime
        case "3a":
            operationID = .configNotifyEventOnSOSStart
        case "3b":
            operationID = .configNotifyEventOnSOSEnd
        case "3c":
            operationID = .configSOSPositioningStrategy
        case "3d":
            operationID = .configSOSReportInterval
        case "3e":
            operationID = .configSOSTriggerMode
        case "3f":
            operationID = .configNotifyEventOnAlertStart
        case "40":
            operationID = .configNotifyEventOnAlertEnd
        case "41":
            operationID = .configAlertPositioningStrategy
        case "42":
            operationID = .configAlertTriggerMode
        case "50":
            operationID = .configGpsPositioningTimeout
        case "51":
            operationID = .configPDOPOfGps
        case "52":
            operationID = .configBlePositioningTimeout
        case "53":
            operationID = .configBlePositioningNumberOfMac
        case "54":
            operationID = .configRssiFilterValue
        case "55":
            operationID = .configFilterRelationship
        case "56":
            operationID = .configFilterByMacPreciseMatch
        case "57":
            operationID = .configFilterByMacReverseFilter
        case "58":
            operationID = .configFilterMACAddressList
        case "59":
            operationID = .configFilterByAdvNamePreciseMatch
        case "5a":
            operationID = .configFilterByAdvNameReverseFilter
        case "5d":
            operationID = .configFilterByBeaconStatus
        case "5e":
            operationID = .configFilterByBeaconMajor
        case "5f":
            operationID = .configFilterByBeaconMinor
        case "60":
            operationID = .configFilterByBeaconUUID
        case "61":
            operationID = .configFilterByMKBeaconStatus
        case "62":
            operationID = .configFilterByMKBeaconMajor
        case "63":
            operationID = .configFilterByMKBeaconMinor
        case "64":
            operationID = .configFilterByMKBeaconUUID
        case "65":
            operationID = .configFilterByMKBeaconAccStatus
        case "66":
            operationID = .configFilterByMKBeaconAccMajor
        case "67":
            operationID = .configFilterByMKBeaconAccMinor
        case "68":
            operationID = .configFilterByMKBeaconAccUUID
        case "69":
            operationID = .configFilterByUIDStatus
        case "6a":
            operationID = .configFilterByUIDNamespaceID
        case "6b":
            operationID = .configFilterByUIDInstanceID
        case "6c":
            operationID = .configFilterByURLStatus
        case "6d":
            operationID = .configFilterByURLContent
        case "6e":
            operationID = .configFilterByTLMStatus
        case "6f":
            operationID = .configFilterByTLMVersion
        case "70":
            operationID = .configBXPAccFilterStatus
        case "71":
            operationID = .configBXPTHFilterStatus
        case "72":
            operationID = .configFilterByOtherStatus
        case "73":
            operationID = .configFilterByOtherRelationship
        case "74":
            operationID = .configFilterByOtherConditions
        case "80":
            operationID = .configRegion
        case "81":
            operationID = .configModem
        case "83":
            operationID = .configDEVEUI
        case "84":
            operationID = .configAPPEUI
        case "85":
            operationID = .configAPPKEY
        case "86":
            operationID = .configDEVADDR
        case "87":
            operationID = .configAPPSKEY
        case "88":
            operationID = .configNWKSKEY
        case "89":
            operationID = .configMessageType
        case "8a":
            operationID = .configCHValue
        case "8b":
            operationID = .configDRValue
        case "8c":
            operationID = .configUplinkStrategy
        case "8d":
            operationID = .configDutyCycleStatus
        case "8e":
            operationID = .configTimeSyncInterval
        case "8f":
            operationID = .configNetworkCheckInterval
        case "90":
            operationID = .configMaxRetransmissionTimes
        case "91":
            operationID = .configLorawanADRACKLimit
        case "92":
            operationID = .configLorawanADRACKDelay
        default:
            break
        }

        return dataParserGetDataSuccess(["success": success], operationID: operationID)
    }

    // MARK: - Private method

    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                operationID: MKPBSwiftTaskOperationID) -> [String: Any] {
        ["returnData": returnData, "operationID": operationID.rawValue]
    }
}
