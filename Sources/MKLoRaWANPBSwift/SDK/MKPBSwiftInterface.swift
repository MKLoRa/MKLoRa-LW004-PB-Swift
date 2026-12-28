//
//  MKPBSwiftInterface.swift
//  MKLoRaWANPBSwift
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 设备读写接口（对应 OC `MKPBInterface`）
public enum MKPBSwiftInterface {

    /// Read product model
    public static func pb_readDeviceModel(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKPBSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                         characteristic: MKPBSwiftCentralManager.shared.peripheral()?.pb_deviceModel,
                                                         successBlock: sucBlock,
                                                         failureBlock: failedBlock)
    }

    /// Read device firmware information
    public static func pb_readFirmware(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKPBSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                         characteristic: MKPBSwiftCentralManager.shared.peripheral()?.pb_firmware,
                                                         successBlock: sucBlock,
                                                         failureBlock: failedBlock)
    }

    /// Read device hardware information
    public static func pb_readHardware(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKPBSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                         characteristic: MKPBSwiftCentralManager.shared.peripheral()?.pb_hardware,
                                                         successBlock: sucBlock,
                                                         failureBlock: failedBlock)
    }

    /// Read device software information
    public static func pb_readSoftware(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKPBSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                         characteristic: MKPBSwiftCentralManager.shared.peripheral()?.pb_software,
                                                         successBlock: sucBlock,
                                                         failureBlock: failedBlock)
    }

    /// Read device manufacturer information
    public static func pb_readManufacturer(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKPBSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                         characteristic: MKPBSwiftCentralManager.shared.peripheral()?.pb_manufacturer,
                                                         successBlock: sucBlock,
                                                         failureBlock: failedBlock)
    }

    /// Read battery voltage.
    /// }
    public static func pb_readBatteryVoltage(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBatteryVoltage, cmdFlag: "05", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Turn off Device by button.
    /// }
    public static func pb_readTurnOffDeviceByButtonStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTurnOffDeviceByButtonStatus, cmdFlag: "06", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Low Power Prompt.
    /// }
    public static func pb_readLowPowerPrompt(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPrompt, cmdFlag: "07", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Low Power Payload.
    /// }
    public static func pb_readLowPowerPayload(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPayload, cmdFlag: "08", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the broadcast name of the device.
    /// }
    public static func pb_readDeviceName(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readDeviceName, cmdFlag: "09", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read device broadcast time interval.(Unit:100ms)
    /// }
    public static func pb_readAdvInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAdvInterval, cmdFlag: "0a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the txPower of device.
    /// }
    public static func pb_readTxPower(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTxPower, cmdFlag: "0b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the broadcast timeout time in Bluetooth configuration mode.
    /// }
    public static func pb_readBroadcastTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBroadcastTimeout, cmdFlag: "0c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Is a password required when the device is connected.
    /// }
    public static func pb_readConnectationNeedPassword(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readConnectationNeedPassword, cmdFlag: "0d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// When the connected device requires a password, read the current connection password.
    /// }
    public static func pb_readPassword(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPassword, cmdFlag: "0e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readTimeZone(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimeZone, cmdFlag: "0f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Wakeup Threshold Of 3-Axis.
    /// }
    public static func pb_readThreeAxisWakeupThreshold(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readThreeAxisWakeupThreshold, cmdFlag: "11", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Wakeup Duration Of 3-Axis.
    /// }
    public static func pb_readThreeAxisWakeupDuration(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readThreeAxisWakeupDuration, cmdFlag: "12", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Motion Threshold Of 3-Axis.
    /// }
    public static func pb_readThreeAxisMotionThreshold(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readThreeAxisMotionThreshold, cmdFlag: "13", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Motion Duration Of 3-Axis.
    /// }
    public static func pb_readThreeAxisMotionDuration(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readThreeAxisMotionDuration, cmdFlag: "14", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Motion Mode Trip End Timeout.(Unit:10s)
    /// }
    public static func pb_readMotionModeTripEndTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeTripEndTimeout, cmdFlag: "15", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the mac address of the device.
    public static func pb_readMacAddress(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMacAddress, cmdFlag: "17", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the PCBA Status of the device.
    public static func pb_readPCBAStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPCBAStatus, cmdFlag: "1b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the Selftest Status of the device.
    public static func pb_readSelftestStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSelftestStatus, cmdFlag: "1c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Shut-Down Payload.
    /// }
    public static func pb_readShutDownPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readShutDownPayloadStatus, cmdFlag: "20", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readWorkMode(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readWorkMode, cmdFlag: "21", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    /// }
    public static func pb_readHeartbeatInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readHeartbeatInterval, cmdFlag: "22", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Periodic Mode reporting interval.
    /// }
    public static func pb_readPeriodicModeReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPeriodicModeReportInterval, cmdFlag: "23", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readPeriodicModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPeriodicModePositioningStrategy, cmdFlag: "24", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readTimingModeReportingTimePoint(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimingModeReportingTimePoint, cmdFlag: "25", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readTimingModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimingModePositioningStrategy, cmdFlag: "26", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Motion Mode Events.
    /// };
    public static func pb_readMotionModeEvents(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEvents, cmdFlag: "27", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readMotionModePosStrategyOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyOnStart, cmdFlag: "28", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On Start.
    /// }
    public static func pb_readMotionModeNumberOfFixOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeNumberOfFixOnStart, cmdFlag: "29", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readMotionModePosStrategyInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyInTrip, cmdFlag: "2a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval In Trip.
    /// }
    public static func pb_readMotionModeReportIntervalInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeReportIntervalInTrip, cmdFlag: "2b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readMotionModePosStrategyOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyOnEnd, cmdFlag: "2c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On End.
    /// }
    public static func pb_readMotionModeNumberOfFixOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeNumberOfFixOnEnd, cmdFlag: "2d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval On End.
    /// }
    public static func pb_readMotionModeReportIntervalOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeReportIntervalOnEnd, cmdFlag: "2e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readDownlinkPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readDownlinkPositioningStrategy, cmdFlag: "30", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Status Of Man Down Detection .
    /// }
    public static func pb_readManDownDetection(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownDetection, cmdFlag: "31", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readManDownPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownPositioningStrategy, cmdFlag: "32", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Timeout Of ManDown Detection.
    /// }
    public static func pb_readManDownDetectionTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownDetectionTimeout, cmdFlag: "33", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Report Interval Of ManDown Detection.
    /// }
    public static func pb_readManDownReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownReportInterval, cmdFlag: "34", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Notify Event On Man Down Start.
    /// }
    public static func pb_readNotifyEventOnManDownStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readNotifyEventOnManDownStart, cmdFlag: "35", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Notify Event On Man Down End.
    /// }
    public static func pb_readNotifyEventOnManDownEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readNotifyEventOnManDownEnd, cmdFlag: "36", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the vibration intensity of the motor.
    /// }
    public static func pb_readMotorVibrationIntensity(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotorVibrationIntensity, cmdFlag: "37", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Alarm Type.
    /// }
    public static func pb_readAlarmType(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAlarmType, cmdFlag: "38", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// How many seconds long press the button to make the device exit the alarm.
    /// }
    public static func pb_readExitAlarmTypeLongPressTime(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readExitAlarmTypeLongPressTime, cmdFlag: "39", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Notify Event On SOS Start.
    /// }
    public static func pb_readNotifyEventOnSOSStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readNotifyEventOnSOSStart, cmdFlag: "3a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Notify Event On SOS End.
    /// }
    public static func pb_readNotifyEventOnSOSEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readNotifyEventOnSOSEnd, cmdFlag: "3b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readSOSPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSOSPositioningStrategy, cmdFlag: "3c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Report Interval Of SOS.
    /// }
    public static func pb_readSOSReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSOSReportInterval, cmdFlag: "3d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Trigger Mode Of SOS.
    /// }
    public static func pb_readSOSTriggerMode(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSOSTriggerMode, cmdFlag: "3e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Notify Event On Alert Start.
    /// }
    public static func pb_readNotifyEventOnAlertStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readNotifyEventOnAlertStart, cmdFlag: "3f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Notify Event On Alert End.
    /// }
    public static func pb_readNotifyEventOnAlertEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readNotifyEventOnAlertEnd, cmdFlag: "40", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readAlertPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAlertPositioningStrategy, cmdFlag: "41", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Trigger Mode Of Alert.
    /// }
    public static func pb_readAlertTriggerMode(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAlertTriggerMode, cmdFlag: "42", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Positioning Timeout Of Ble.
    /// }
    public static func pb_readGpsPositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGpsPositioningTimeout, cmdFlag: "50", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// PDOP Of Gps Fix.
    /// }
    public static func pb_readPDOPOfGps(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPDOPOfGps, cmdFlag: "51", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Positioning Timeout Of Ble.
    /// }
    public static func pb_readBlePositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBlePositioningTimeout, cmdFlag: "52", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// The number of MACs for Bluetooth positioning.
    /// }
    public static func pb_readBlePositioningNumberOfMac(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBlePositioningNumberOfMac, cmdFlag: "53", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// The device will uplink valid ADV data with RSSI no less than xx dBm.
    /// }
    public static func pb_readRssiFilterValue(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readRssiFilterValue, cmdFlag: "54", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Broadcast content filtering logic.
    /// }
    public static func pb_readFilterRelationship(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterRelationship, cmdFlag: "55", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// A switch to accurately filter Mac addresses.
    /// }
    public static func pb_readFilterByMacPreciseMatch(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMacPreciseMatch, cmdFlag: "56", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of MAC addresses.
    /// }
    public static func pb_readFilterByMacReverseFilter(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMacReverseFilter, cmdFlag: "57", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// }
    public static func pb_readFilterMACAddressList(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterMACAddressList, cmdFlag: "58", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// A switch to accurately filter Adv Name.
    /// }
    public static func pb_readFilterByAdvNamePreciseMatch(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByAdvNamePreciseMatch, cmdFlag: "59", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of Adv Name.
    /// }
    public static func pb_readFilterByAdvNameReverseFilter(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByAdvNameReverseFilter, cmdFlag: "5a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// }
    public static func pb_readFilterAdvNameList(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKPBSwiftCentralManager.shared.addTaskWithTaskID(.readFilterAdvNameList,
                                                       characteristic: MKPBSwiftCentralManager.shared.peripheral()?.pb_custom,
                                                       commandData: "ee005b00",
                                                       successBlock: { returnData in
            let content = returnData["result"] as? [Data] ?? []
            let advList = MKPBSwiftSDKDataAdopter.parseFilterAdvNameList(content)
            let resultDic: [String: Any] = ["msg": "success",
                                            "code": "1",
                                            "result": ["nameList": advList]]
            DispatchQueue.main.async {
                sucBlock(resultDic)
            }
        }, failureBlock: failedBlock)
    }

    /// Read switch status of filtered device types.
    /// }
    public static func pb_readFilterTypeStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterTypeStatus, cmdFlag: "5c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch status of filter by iBeacon.
    /// }
    public static func pb_readFilterByBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconStatus, cmdFlag: "5d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Major filter range of iBeacon.
    /// }
    public static func pb_readFilterByBeaconMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconMajorRange, cmdFlag: "5e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Minor filter range of iBeacon.
    /// }
    public static func pb_readFilterByBeaconMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconMinorRange, cmdFlag: "5f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// UUID status of filter by iBeacon.
    /// }
    public static func pb_readFilterByBeaconUUID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconUUID, cmdFlag: "60", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch status of filter by MKiBeacon.
    /// }
    public static func pb_readFilterByMKBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMKBeaconStatus, cmdFlag: "61", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Major filter range of MKiBeacon.
    /// }
    public static func pb_readFilterByMKBeaconMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMKBeaconMajorRange, cmdFlag: "62", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Minor filter range of MKiBeacon.
    /// }
    public static func pb_readFilterByMKBeaconMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMKBeaconMinorRange, cmdFlag: "63", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// UUID status of filter by MKiBeacon.
    /// }
    public static func pb_readFilterByMKBeaconUUID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMKBeaconUUID, cmdFlag: "64", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch status of filter by MKiBeacon&ACC.
    /// }
    public static func pb_readFilterByMKBeaconAccStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMKBeaconAccStatus, cmdFlag: "65", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Major filter range of MKiBeacon&ACC.
    /// }
    public static func pb_readFilterByMKBeaconAccMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMKBeaconAccMajorRange, cmdFlag: "66", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Minor filter range of MKiBeacon&ACC.
    /// }
    public static func pb_readFilterByMKBeaconAccMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMKBeaconAccMinorRange, cmdFlag: "67", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// UUID status of filter by iBeacon.
    /// }
    public static func pb_readFilterByMKBeaconAccUUID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMKBeaconAccUUID, cmdFlag: "68", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch status of filter by UID.
    /// }
    public static func pb_readFilterByUIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDStatus, cmdFlag: "69", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Namespace ID of filter by UID.
    /// }
    public static func pb_readFilterByUIDNamespaceID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDNamespaceID, cmdFlag: "6a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Instance ID of filter by UID.
    /// }
    public static func pb_readFilterByUIDInstanceID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDInstanceID, cmdFlag: "6b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch status of filter by URL.
    /// }
    public static func pb_readFilterByURLStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByURLStatus, cmdFlag: "6c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Content of filter by URL.
    /// }
    public static func pb_readFilterByURLContent(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByURLContent, cmdFlag: "6d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch status of filter by TLM.
    /// }
    public static func pb_readFilterByTLMStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByTLMStatus, cmdFlag: "6e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// TLM Version of filter by TLM.
    /// }
    public static func pb_readFilterByTLMVersion(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByTLMVersion, cmdFlag: "6f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the filter status of the BeaconX Pro-ACC device.
    /// }
    public static func pb_readBXPAccFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPAccFilterStatus, cmdFlag: "70", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the filter status of the BeaconX Pro-T&H device.
    /// }
    public static func pb_readBXPTHFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPTHFilterStatus, cmdFlag: "71", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Switch status of filter by Other.
    /// }
    public static func pb_readFilterByOtherStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherStatus, cmdFlag: "72", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readFilterByOtherRelationship(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherRelationship, cmdFlag: "73", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// }
    /// }
    public static func pb_readFilterByOtherConditions(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherConditions, cmdFlag: "74", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readLorawanRegion(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanRegion, cmdFlag: "80", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readLorawanModem(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanModem, cmdFlag: "81", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readLorawanNetworkStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNetworkStatus, cmdFlag: "82", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the DEVEUI of LoRaWAN.
    public static func pb_readLorawanDEVEUI(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDEVEUI, cmdFlag: "83", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the APPEUI of LoRaWAN.
    public static func pb_readLorawanAPPEUI(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPEUI, cmdFlag: "84", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the APPKEY of LoRaWAN.
    public static func pb_readLorawanAPPKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPKEY, cmdFlag: "85", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the DEVADDR of LoRaWAN.
    public static func pb_readLorawanDEVADDR(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDEVADDR, cmdFlag: "86", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the APPSKEY of LoRaWAN.
    public static func pb_readLorawanAPPSKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPSKEY, cmdFlag: "87", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read the NWKSKEY of LoRaWAN.
    public static func pb_readLorawanNWKSKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNWKSKEY, cmdFlag: "88", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func pb_readLorawanMessageType(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanMessageType, cmdFlag: "89", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read lorawan CH.It is only used for US915,AU915,CN470.
    /// }
    public static func pb_readLorawanCH(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanCH, cmdFlag: "8a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read lorawan DR.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    /// }
    public static func pb_readLorawanDR(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDR, cmdFlag: "8b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Uplink Strategy  Of Lorawan.
    /// }
    public static func pb_readLorawanUplinkStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanUplinkStrategy, cmdFlag: "8c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read lorawan duty cycle status.It is only used for EU868,CN779, EU433 and RU864.
    public static func pb_readLorawanDutyCycleStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDutyCycleStatus, cmdFlag: "8d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read lorawan devtime command synchronization interval.(Hour)
    public static func pb_readLorawanTimeSyncInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDevTimeSyncInterval, cmdFlag: "8e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read Network Check Interval Of Lorawan.(Hour)
    public static func pb_readLorawanNetworkCheckInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNetworkCheckInterval, cmdFlag: "8f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read The Max retransmission times  Of Lorawan.(Only for the message type is confirmed.)
    /// }
    public static func pb_readLorawanMaxRetransmissionTimes(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanMaxRetransmissionTimes, cmdFlag: "90", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read The ADR ACK LIMIT Of Lorawan.
    public static func pb_readLorawanADRACKLimit(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanADRACKLimit, cmdFlag: "91", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// Read The ADR ACK DELAY Of Lorawan.
    public static func pb_readLorawanADRACKDelay(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanADRACKDelay, cmdFlag: "92", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - Private method

    private static func readData(with operationID: MKPBSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKPBSwiftCentralManager.shared.addTaskWithTaskID(operationID,
                                                       characteristic: MKPBSwiftCentralManager.shared.peripheral()?.pb_custom,
                                                       commandData: commandString,
                                                       successBlock: sucBlock,
                                                       failureBlock: failedBlock)
    }
}
