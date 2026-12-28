//
//  MKPBSwiftInterface+Config.swift
//  MKLoRaWANPBSwift
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 多帧指令（过滤的广播名称列表）每一帧的最大字节数
private let maxDataLen = 100

// MARK: - 设备配置接口（对应 OC `MKPBInterface (MKPBConfig)`）

public extension MKPBSwiftInterface {

    // MARK: - System

    /// Device shutdown.
    static func pb_powerOff(sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .powerOff,
                   data: "ed010200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Restart the device.
    static func pb_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice,
                   data: "ed010300",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reset.
    static func pb_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset,
                   data: "ed010400",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Turn off Device by button.
    static func pb_configTurnOffDeviceByButtonStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01060101" : "ed01060100")
        configData(withTaskID: .configTurnOffDeviceByButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Low Power Prompt.
    /// - Parameters:
    ///   - prompt: 10%~60%
    static func pb_configLowPowerPrompt(_ prompt: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if prompt < 10 || prompt > 60 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt), byteLen: 1)
        configData(withTaskID: .configLowPowerPrompt,
                   data: "ed010701" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Low Power Payload.
    static func pb_configLowPowerPayload(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01080101" : "ed01080100")
        configData(withTaskID: .configLowPowerPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the broadcast name of the device.
    /// - Parameters:
    ///   - deviceName: 0~16 ascii characters
    static func pb_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.count > 16 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for char in deviceName.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        var lenString = String(format: "%1lx", deviceName.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed0109" + lenString + tempString
        configData(withTaskID: .configDeviceName,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure beacon broadcast time interval.
    /// - Parameters:
    ///   - interval: 1 x 100ms ~ 100 x 100ms
    static func pb_configAdvInterval(_ interval: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configAdvInterval,
                   data: "ed010a01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the txPower of device.
    static func pb_configTxPower(_ txPower: MKPBSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let value = MKPBSwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower,
                   data: "ed010b01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the broadcast timeout time in Bluetooth configuration mode.
    /// - Parameters:
    ///   - timeout: 1Min~60Mins
    static func pb_configBroadcastTimeout(_ timeout: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 60 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configBroadcastTimeout,
                   data: "ed010c01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Do you need a password when configuring the device connection.
    static func pb_configNeedPassword(_ need: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (need ? "ed010d0101" : "ed010d0100")
        configData(withTaskID: .configNeedPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the connection password of device.
    /// - Parameters:
    ///   - password: 8-character ascii code
    static func pb_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if password.isEmpty || password.count != 8 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        var commandData = ""
        for char in password.utf16 {
            commandData += String(format: "%1lx", UInt(char))
        }
        configData(withTaskID: .configPassword,
                   data: "ed010e08" + commandData,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the time zone of the device.
    /// - Parameters:
    ///   - timeZone: -24~28  //(The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00)
    static func pb_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if timeZone < -24 || timeZone > 28 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        configData(withTaskID: .configTimeZone,
                   data: "ed010f01" + zoneString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Sync device time.
    /// - Parameters:
    ///   - timestamp: UTC
    static func pb_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        configData(withTaskID: .configDeviceTime,
                   data: "ed011004" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Wakeup Threshold Of 3-Axis.
    /// - Parameters:
    ///   - threshold: 1 ~ 20 (Unit:16mg).
    static func pb_configThreeAxisWakeupThreshold(_ threshold: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if threshold < 1 || threshold > 20 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        configData(withTaskID: .configThreeAxisWakeupThreshold,
                   data: "ed011101" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Wakeup Duration Of 3-Axis.
    /// - Parameters:
    ///   - duration: 1~10.(Unit:10ms)
    static func pb_configThreeAxisWakeupDuration(_ duration: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if duration < 1 || duration > 10 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        configData(withTaskID: .configThreeAxisWakeupDuration,
                   data: "ed011201" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Threshold Of 3-Axis.
    /// - Parameters:
    ///   - threshold: 10 ~ 250 (Unit:2mg).
    static func pb_configThreeAxisMotionThreshold(_ threshold: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 250 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        configData(withTaskID: .configThreeAxisMotionThreshold,
                   data: "ed011301" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Duration Of 3-Axis.
    /// - Parameters:
    ///   - duration: 1~50.(Unit:5ms)
    static func pb_configThreeAxisMotionDuration(_ duration: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if duration < 1 || duration > 50 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        configData(withTaskID: .configThreeAxisMotionDuration,
                   data: "ed011401" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Trip End Timeout.
    /// - Parameters:
    ///   - time: 3~180(Unit:10s)
    static func pb_configMotionModeTripEndTimeout(_ time: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if time < 3 || time > 180 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        configData(withTaskID: .configMotionModeTripEndTimeout,
                   data: "ed011501" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Work Mode

    /// Shut-Down Payload.
    static func pb_configShutDownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01200101" : "ed01200100")
        configData(withTaskID: .configShutDownPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the working mode of the device.
    static func pb_configWorkMode(_ deviceMode: MKPBSwiftDeviceMode,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        let value = MKPBSwiftSDKDataAdopter.fetchDeviceModeValue(deviceMode)
        configData(withTaskID: .configWorkMode,
                   data: "ed012101" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    /// - Parameters:
    ///   - interval: 1Min~14400Mins
    static func pb_configHeartbeatInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configHeartbeatInterval,
                   data: "ed012202" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Periodic Mode reporting interval.
    /// - Parameters:
    ///   - interval: 1s~14400s
    static func pb_configPeriodicModeReportInterval(_ interval: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configPeriodicModeReportInterval,
                   data: "ed012302" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Periodic Mode positioning strategy.
    static func pb_configPeriodicModePositioningStrategy(_ strategy: MKPBSwiftPositioningStrategy,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configPeriodicModePositioningStrategy,
                   data: "ed012401" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Timing Mode Reporting Time Point.
    /// - Parameters:
    ///   - dataList: up to 10 groups of filters.
    static func pb_configTimingModeReportingTimePoint(_ dataList: [MKPBSwiftTimingModeReportingTimePointProtocol],
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let dataString = MKPBSwiftSDKDataAdopter.fetchTimingModeReportingTimePoint(dataList)
        if dataString.isEmpty {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configTimingModeReportingTimePoint,
                   data: "ed0125" + dataString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Timing Mode positioning strategy.
    static func pb_configTimingModePositioningStrategy(_ strategy: MKPBSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configTimingModePositioningStrategy,
                   data: "ed012601" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Events.
    static func pb_configMotionModeEvents(_ `protocol`: MKPBSwiftMotionModeEventsProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let fixOnStartValue = (`protocol`.fixOnStart ? "1" : "0")
        let fixInTripValue = (`protocol`.fixInTrip ? "1" : "0")
        let fixOnEndValue = (`protocol`.fixOnEnd ? "1" : "0")
        let notifyEventOnStartValue = (`protocol`.notifyEventOnStart ? "1" : "0")
        let notifyEventInTripValue = (`protocol`.notifyEventInTrip ? "1" : "0")
        let notifyEventOnEndValue = (`protocol`.notifyEventOnEnd ? "1" : "0")
        let resultValue = "00" + notifyEventOnEndValue + notifyEventInTripValue + notifyEventOnStartValue
            + fixOnEndValue + fixInTripValue + fixOnStartValue
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        configData(withTaskID: .configMotionModeEvents,
                   data: "ed012701" + cmdValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy On Start.
    static func pb_configMotionModePosStrategyOnStart(_ strategy: MKPBSwiftPositioningStrategy,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyOnStart,
                   data: "ed012801" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Number Of Fix On Start.
    /// - Parameters:
    ///   - number: 1~255
    static func pb_configMotionModeNumberOfFixOnStart(_ number: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 255 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configMotionModeNumberOfFixOnStart,
                   data: "ed012901" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy In Trip.
    static func pb_configMotionModePosStrategyInTrip(_ strategy: MKPBSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyInTrip,
                   data: "ed012a01" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Report Interval In Trip.
    /// - Parameters:
    ///   - interval: 10s~86400s
    static func pb_configMotionModeReportIntervalInTrip(_ interval: Int64,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 86400 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        configData(withTaskID: .configMotionModeReportIntervalInTrip,
                   data: "ed012b04" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy On End.
    static func pb_configMotionModePosStrategyOnEnd(_ strategy: MKPBSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyOnEnd,
                   data: "ed012c01" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Number Of Fix On End.
    /// - Parameters:
    ///   - number: 1~255
    static func pb_configMotionModeNumberOfFixOnEnd(_ number: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 255 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configMotionModeNumberOfFixOnEnd,
                   data: "ed012d01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Report Interval On End.
    /// - Parameters:
    ///   - interval: 10s~300s
    static func pb_configMotionModeReportIntervalOnEnd(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 300 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configMotionModeReportIntervalOnEnd,
                   data: "ed012e02" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Auxiliary

    /// Configure the Positioning Strategy Downlink  For Position.
    static func pb_configDownlinkPositioningStrategy(_ strategy: MKPBSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configDownlinkPositioningStrategy,
                   data: "ed013001" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Status Of Man Down Detection .
    static func pb_configManDownDetection(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01310101" : "ed01310100")
        configData(withTaskID: .configManDownDetection,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the Positioning Strategy Of Man Down.
    static func pb_configManDownPositioningStrategy(_ strategy: MKPBSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configManDownPositioningStrategy,
                   data: "ed013201" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Timeout Of ManDown Detection.
    /// - Parameters:
    ///   - timeout: 1Min~120Mins.
    static func pb_configManDownDetectionTimeout(_ timeout: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 120 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configManDownDetectionTimeout,
                   data: "ed013301" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Report Interval Of ManDown Detection.
    /// - Parameters:
    ///   - interval: 10s~600s.
    static func pb_configManDownReportInterval(_ interval: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configManDownReportInterval,
                   data: "ed013402" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On Man Down Start.
    static func pb_configNotifyEventOnManDownStart(_ isOn: Bool,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01350101" : "ed01350100")
        configData(withTaskID: .configNotifyEventOnManDownStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On Man Down End.
    static func pb_configNotifyEventOnManDownEnd(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01360101" : "ed01360100")
        configData(withTaskID: .configNotifyEventOnManDownEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the vibration intensity of the motor.
    /// - Parameters:
    ///   - intensity: 0~100.If set to 0, it means to turn off motor vibration
    static func pb_configMotorVibrationIntensity(_ intensity: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if intensity < 0 || intensity > 100 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(intensity), byteLen: 1)
        configData(withTaskID: .configMotorVibrationIntensity,
                   data: "ed013701" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm Type.
    static func pb_configAlarmType(_ alarmType: MKPBSwiftAlarmType,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        let value = MKPBSwiftSDKDataAdopter.fetchAlarmTypeCommand(alarmType)
        configData(withTaskID: .configAlarmType,
                   data: "ed013801" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// How many seconds long press the button to make the device exit the alarm.
    /// - Parameters:
    ///   - pressTime: 5s~15s
    static func pb_configExitAlarmTypeLongPressTime(_ pressTime: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if pressTime < 5 || pressTime > 15 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(pressTime), byteLen: 1)
        configData(withTaskID: .configExitAlarmTypeLongPressTime,
                   data: "ed013901" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On SOS Start.
    static func pb_configNotifyEventOnSOSStart(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed013a0101" : "ed013a0100")
        configData(withTaskID: .configNotifyEventOnSOSStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On SOS End.
    static func pb_configNotifyEventOnSOSEnd(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed013b0101" : "ed013b0100")
        configData(withTaskID: .configNotifyEventOnSOSEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the Positioning Strategy Of SOS.
    static func pb_configSOSPositioningStrategy(_ strategy: MKPBSwiftPositioningStrategy,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configSOSPositioningStrategy,
                   data: "ed013c01" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Report Interval Of SOS.
    /// - Parameters:
    ///   - interval: 10s~600s
    static func pb_configSOSReportInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configSOSReportInterval,
                   data: "ed013d02" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Trigger Mode Of SOS.
    static func pb_configSOSTriggerMode(_ triggerMode: MKPBSwiftSOSTriggerMode,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let mode = MKPBSwiftSDKDataAdopter.fetchSOSTriggerModeCommand(triggerMode)
        configData(withTaskID: .configSOSTriggerMode,
                   data: "ed013e01" + mode,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On Alert Start.
    static func pb_configNotifyEventOnAlertStart(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed013f0101" : "ed013f0100")
        configData(withTaskID: .configNotifyEventOnAlertStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On Alert End.
    static func pb_configNotifyEventOnAlertEnd(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01400101" : "ed01400100")
        configData(withTaskID: .configNotifyEventOnAlertEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the Positioning Strategy Of Alert.
    static func pb_configAlertPositioningStrategy(_ strategy: MKPBSwiftPositioningStrategy,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKPBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configAlertPositioningStrategy,
                   data: "ed014101" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Trigger Mode Of Alert.
    static func pb_configAlertTriggerMode(_ triggerMode: MKPBSwiftAlertTriggerMode,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let mode = MKPBSwiftSDKDataAdopter.fetchAlertTriggerModeCommand(triggerMode)
        configData(withTaskID: .configAlertTriggerMode,
                   data: "ed014201" + mode,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Position

    /// Positioning Timeout Of GPS.
    /// - Parameters:
    ///   - timeout: 60s~600s
    static func pb_configGpsPositioningTimeout(_ timeout: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if timeout < 60 || timeout > 600 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 2)
        configData(withTaskID: .configGpsPositioningTimeout,
                   data: "ed015002" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// PDOP Of Gps Fix.
    /// - Parameters:
    ///   - pdop: 25~100(Unit:100ms)
    static func pb_configPDOPOfGps(_ pdop: Int,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        if pdop < 25 || pdop > 100 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(pdop), byteLen: 1)
        configData(withTaskID: .configPDOPOfGps,
                   data: "ed015101" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Positioning Timeout Of Ble.
    /// - Parameters:
    ///   - timeout: 1s~10s
    static func pb_configBlePositioningTimeout(_ timeout: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 10 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configBlePositioningTimeout,
                   data: "ed015201" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The number of MACs for Bluetooth positioning.
    /// - Parameters:
    ///   - number: 1~15
    static func pb_configBlePositioningNumberOfMac(_ number: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 15 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configBlePositioningNumberOfMac,
                   data: "ed015301" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The device will uplink valid ADV data with RSSI no less than rssi dBm.
    /// - Parameters:
    ///   - rssi: -127 dBm ~ 0 dBm.
    static func pb_configRssiFilterValue(_ rssi: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if rssi < -127 || rssi > 0 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        configData(withTaskID: .configRssiFilterValue,
                   data: "ed015401" + rssiValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Broadcast content filtering logic.
    static func pb_configFilterRelationship(_ relationship: MKPBSwiftFilterRelationship,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterRelationship,
                   data: "ed015501" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// A switch to accurately filter Mac addresses.
    static func pb_configFilterByMacPreciseMatch(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01560101" : "ed01560100")
        configData(withTaskID: .configFilterByMacPreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of MAC addresses.
    static func pb_configFilterByMacReverseFilter(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01570101" : "ed01570100")
        configData(withTaskID: .configFilterByMacReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of mac addresses.
    /// - Parameters:
    ///   - macList: You can set up to 10 filters.1-6 Bytes.
    static func pb_configFilterMACAddressList(_ macList: [String],
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if macList.count > 10 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        var macString = ""
        if !macList.isEmpty {
            for mac in macList {
                if mac.count % 2 != 0
                    || mac.isEmpty
                    || mac.count > 12
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(mac) {
                    failedBlock(MKPBSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mac.count / 2), byteLen: 1)
                macString += (tempLen + mac)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(macString.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterMACAddressList,
                   data: "ed0158" + dataLen + macString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// A switch to accurately filter Adv Name.
    static func pb_configFilterByAdvNamePreciseMatch(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01590101" : "ed01590100")
        configData(withTaskID: .configFilterByAdvNamePreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of Adv Name.
    static func pb_configFilterByAdvNameReverseFilter(_ isOn: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed015a0101" : "ed015a0100")
        configData(withTaskID: .configFilterByAdvNameReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of Adv Name.
    /// - Parameters:
    ///   - nameList: You can set up to 10 filters.1-20 Characters.
    static func pb_configFilterAdvNameList(_ nameList: [String],
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if nameList.count > 10 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        if nameList.isEmpty {
            // 无列表
            configData(withTaskID: .configFilterAdvNameList,
                       data: "ee015b010000",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var nameString = ""
        for name in nameList {
            guard !name.isEmpty, name.count <= 20, MKSwiftBleSDKAdopter.asciiString(name) else {
                failedBlock(MKPBSwiftError.operation("Params error"))
                return
            }
            var nameAscii = ""
            for char in name.utf16 {
                nameAscii += String(format: "%1lx", UInt(char))
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(nameAscii.count / 2), byteLen: 1)
            nameString += (tempLen + nameAscii)
        }
        let totalLen = nameString.count / 2
        var totalNum = totalLen / maxDataLen
        if totalLen % maxDataLen != 0 {
            totalNum += 1
        }
        var commandList: [String] = []
        for i in 0..<totalNum {
            if i == totalNum - 1 {
                // 最后一帧
                let start = nameString.index(nameString.startIndex, offsetBy: i * 2 * maxDataLen)
                commandList.append(String(nameString[start...]))
            } else {
                let start = nameString.index(nameString.startIndex, offsetBy: i * 2 * maxDataLen)
                let end = nameString.index(start, offsetBy: 2 * maxDataLen)
                commandList.append(String(nameString[start..<end]))
            }
        }
        let totalNumberHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(totalNum), byteLen: 1)

        let dataQueue = DispatchQueue(label: "filterNameListQueue")
        let timer = DispatchSource.makeTimerSource(queue: dataQueue)
        nonisolated(unsafe) var commandIndex = 0
        timer.schedule(deadline: .now(), repeating: .milliseconds(50))
        timer.setEventHandler {
            if commandIndex >= commandList.count {
                // 停止
                timer.cancel()
                let operation = MKPBSwiftOperation(operationID: .configFilterAdvNameList, commandBlock: {
                }, completeBlock: { _, returnData in
                    let resultDic = returnData as? [String: Any]
                    let success = (resultDic?["success"] as? Bool) ?? false
                    if !success {
                        MKPBSwiftCentralManager.shared.operationFailed(MKPBSwiftError.operation("Set params error"),
                                                                       block: failedBlock)
                        return
                    }
                    MKPBSwiftCentralManager.shared.dispatchMainSafe {
                        sucBlock()
                    }
                })
                MKPBSwiftCentralManager.shared.addOperation(operation)
                return
            }
            let tempCommandString = commandList[commandIndex]
            let indexHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(commandIndex), byteLen: 1)
            let totalLenHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tempCommandString.count / 2), byteLen: 1)
            let commandString = "ee015b" + totalNumberHex + indexHex + totalLenHex + tempCommandString
            MKPBSwiftCentralManager.shared.saveToLogData(commandString, appToDevice: true)
            if let customCharacteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.pb_custom {
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandString,
                                                                         characteristic: customCharacteristic,
                                                                         type: .withResponse)
            }
            commandIndex += 1
        }
        timer.resume()
    }

    /// Switch status of filter by iBeacon.
    static func pb_configFilterByBeaconStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed015d0101" : "ed015d0100")
        configData(withTaskID: .configFilterByBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    static func pb_configFilterByBeaconMajor(_ isOn: Bool,
                                             minValue: Int,
                                             maxValue: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed015e05" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    static func pb_configFilterByBeaconMinor(_ isOn: Bool,
                                             minValue: Int,
                                             maxValue: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed015f05" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// UUID status of filter by iBeacon.
    /// - Parameters:
    ///   - uuid: 0~16 Bytes.
    static func pb_configFilterByBeaconUUID(_ uuid: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        if !uuid.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKPBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByBeaconUUID,
                   data: "ed0160" + lenString + uuid,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by MKiBeacon.
    static func pb_configFilterByMKBeaconStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01610101" : "ed01610100")
        configData(withTaskID: .configFilterByMKBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of MKiBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    static func pb_configFilterByMKBeaconMajor(_ isOn: Bool,
                                               minValue: Int,
                                               maxValue: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed016205" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByMKBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of MKiBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    static func pb_configFilterByMKBeaconMinor(_ isOn: Bool,
                                               minValue: Int,
                                               maxValue: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed016305" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByMKBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// UUID status of filter by MKiBeacon.
    /// - Parameters:
    ///   - uuid: 0~16 Bytes.
    static func pb_configFilterByMKBeaconUUID(_ uuid: String,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        if !uuid.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKPBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByMKBeaconUUID,
                   data: "ed0164" + lenString + uuid,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by MKiBeacon&ACC.
    static func pb_configFilterByMKBeaconAccStatus(_ isOn: Bool,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01650101" : "ed01650100")
        configData(withTaskID: .configFilterByMKBeaconAccStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of MKiBeacon&ACC.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    static func pb_configFilterByMKBeaconAccMajor(_ isOn: Bool,
                                                  minValue: Int,
                                                  maxValue: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed016605" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByMKBeaconAccMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of MKiBeacon&ACC.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    static func pb_configFilterByMKBeaconAccMinor(_ isOn: Bool,
                                                  minValue: Int,
                                                  maxValue: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed016705" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByMKBeaconAccMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// UUID status of filter by MKiBeacon&ACC.
    /// - Parameters:
    ///   - uuid: 0~16 Bytes.
    static func pb_configFilterByMKBeaconAccUUID(_ uuid: String,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        if !uuid.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKPBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByMKBeaconAccUUID,
                   data: "ed0168" + lenString + uuid,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by UID.
    static func pb_configFilterByUIDStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01690101" : "ed01690100")
        configData(withTaskID: .configFilterByUIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Namespace ID of filter by UID.
    /// - Parameters:
    ///   - namespaceID: 0~10 Bytes
    static func pb_configFilterByUIDNamespaceID(_ namespaceID: String,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if namespaceID.count > 20 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        if !namespaceID.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(namespaceID) || namespaceID.count % 2 != 0 {
                failedBlock(MKPBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(namespaceID.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByUIDNamespaceID,
                   data: "ed016a" + lenString + namespaceID,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Instance ID of filter by UID.
    /// - Parameters:
    ///   - instanceID: 0~6 Bytes
    static func pb_configFilterByUIDInstanceID(_ instanceID: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if instanceID.count > 12 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        if !instanceID.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(instanceID) || instanceID.count % 2 != 0 {
                failedBlock(MKPBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(instanceID.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByUIDInstanceID,
                   data: "ed016b" + lenString + instanceID,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by URL.
    static func pb_configFilterByURLStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed016c0101" : "ed016c0100")
        configData(withTaskID: .configFilterByURLStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content of filter by URL.
    /// - Parameters:
    ///   - content: 0~29 Characters.
    static func pb_configFilterByURLContent(_ content: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if content.count > 29 || !MKSwiftBleSDKAdopter.asciiString(content) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for char in content.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count), byteLen: 1)
        configData(withTaskID: .configFilterByURLContent,
                   data: "ed016d" + lenString + tempString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by TLM.
    static func pb_configFilterByTLMStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed016e0101" : "ed016e0100")
        configData(withTaskID: .configFilterByTLMStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// TLM Version of filter by TLM.
    static func pb_configFilterByTLMVersion(_ version: MKPBSwiftFilterByTLMVersion,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        var versionString = "00"
        if version == .version0 {
            versionString = "01"
        } else if version == .version1 {
            versionString = "02"
        }
        configData(withTaskID: .configFilterByTLMVersion,
                   data: "ed016f01" + versionString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The filter status of the BeaconX Pro-ACC device.
    static func pb_configBXPAccFilterStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01700101" : "ed01700100")
        configData(withTaskID: .configBXPAccFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The filter status of the BeaconX Pro-T&H device.
    static func pb_configBXPTHFilterStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01710101" : "ed01710100")
        configData(withTaskID: .configBXPTHFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by Other.
    static func pb_configFilterByOtherStatus(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01720101" : "ed01720100")
        configData(withTaskID: .configFilterByOtherStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Add logical relationships for up to three sets of filter conditions.
    static func pb_configFilterByOtherRelationship(_ relationship: MKPBSwiftFilterByOther,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let type = MKPBSwiftSDKDataAdopter.parseOtherRelationshipToCmd(relationship)
        configData(withTaskID: .configFilterByOtherRelationship,
                   data: "ed017301" + type,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Current filter conditions.
    static func pb_configFilterByOtherConditions(_ conditions: [MKPBSwiftBLEFilterRawDataProtocol],
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if conditions.count > 3 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        var dataContent = ""
        for `protocol` in conditions {
            if !MKPBSwiftSDKDataAdopter.isConfirmRawFilterProtocol(`protocol`) {
                failedBlock(MKPBSwiftError.operation("Params error"))
                return
            }
            let start = MKSwiftBleSDKAdopter.fetchHexValue(UInt(`protocol`.minIndex), byteLen: 1)
            let end = MKSwiftBleSDKAdopter.fetchHexValue(UInt(`protocol`.maxIndex), byteLen: 1)
            let content = `protocol`.dataType + start + end + `protocol`.rawData
            let tempLenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
            dataContent += (tempLenString + content)
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataContent.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByOtherConditions,
                   data: "ed0174" + lenString + dataContent,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - LoRaWAN

    /// Configure the region information of LoRaWAN.
    static func pb_configRegion(_ region: MKPBSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .configRegion,
                   data: "ed018001" + MKPBSwiftSDKDataAdopter.lorawanRegionString(region),
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN network access type.
    static func pb_configModem(_ modem: MKPBSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed01810101" : "ed01810102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - devEUI: Hexadecimal characters, length must be 16.
    static func pb_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if devEUI.isEmpty || devEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configDEVEUI,
                   data: "ed018308" + devEUI,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - appEUI: Hexadecimal characters, length must be 16.
    static func pb_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appEUI.isEmpty || appEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configAPPEUI,
                   data: "ed018408" + appEUI,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - appKey: Hexadecimal characters, length must be 32.
    static func pb_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appKey.isEmpty || appKey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configAPPKEY,
                   data: "ed018510" + appKey,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - devAddr: Hexadecimal characters, length must be 8.
    static func pb_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if devAddr.isEmpty || devAddr.count != 8 || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configDEVADDR,
                   data: "ed018604" + devAddr,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - appSkey: Hexadecimal characters, length must be 32.
    static func pb_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if appSkey.isEmpty || appSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configAPPSKEY,
                   data: "ed018710" + appSkey,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - nwkSkey: Hexadecimal characters, length must be 32.
    static func pb_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if nwkSkey.isEmpty || nwkSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configNWKSKEY,
                   data: "ed018810" + nwkSkey,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the message type of LoRaWAN.
    static func pb_configMessageType(_ messageType: MKPBSwiftLoRaWANMessageType,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (messageType == .unconfirmMessage) ? "ed01890100" : "ed01890101"
        configData(withTaskID: .configMessageType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the CH of LoRaWAN.It is only used for US915,AU915,CN470.
    /// - Parameters:
    ///   - chlValue: Minimum value of CH.0 ~ 95
    ///   - chhValue: Maximum value of CH. chlValue ~ 95
    static func pb_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        configData(withTaskID: .configCHValue,
                   data: "ed018a02" + lowValue + highValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DR of LoRaWAN.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    /// - Parameters:
    ///   - drValue: 0~5
    static func pb_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 5 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        configData(withTaskID: .configDRValue,
                   data: "ed018b01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN uplink data sending strategy.
    /// - Parameters:
    ///   - isOn: ADR is on.
    ///   - transmissions: 1/2
    ///   - DRL: When the ADR switch is off, the range is 0~6.
    ///   - DRH: When the ADR switch is off, the range is DRL~6
    static func pb_configUplinkStrategy(_ isOn: Bool,
                                        transmissions: Int,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn && (DRL < 0 || DRL > 6 || DRH < DRL || DRH > 6 || transmissions < 1 || transmissions > 2) {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let transmissionsValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(transmissions), byteLen: 1)
        let commandString = "ed018c04" + (isOn ? "01" : "00") + transmissionsValue + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// It is only used for EU868,CN779, EU433 and RU864.
    static func pb_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed018d0101" : "ed018d0100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Time Sync Interval.
    /// - Parameters:
    ///   - interval: 0h~255h.
    static func pb_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configTimeSyncInterval,
                   data: "ed018e01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Network Check Interval Of Lorawan.
    /// - Parameters:
    ///   - interval: 0h~255h.
    static func pb_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configNetworkCheckInterval,
                   data: "ed018f01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure The Max retransmission times  Of Lorawan.(Only for the message type is confirmed.)
    /// - Parameters:
    ///   - times: 1~8
    static func pb_configLorawanMaxRetransmissionTimes(_ times: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 8 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configMaxRetransmissionTimes,
                   data: "ed019001" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The ADR ACK LIMIT Of Lorawan.
    /// - Parameters:
    ///   - value: 1~255
    static func pb_configLorawanADRACKLimit(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        configData(withTaskID: .configLorawanADRACKLimit,
                   data: "ed019101" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The ADR ACK DELAY Of Lorawan.
    /// - Parameters:
    ///   - value: 1~255
    static func pb_configLorawanADRACKDelay(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKPBSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        configData(withTaskID: .configLorawanADRACKDelay,
                   data: "ed019201" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Private method

    private static func configData(withTaskID taskID: MKPBSwiftTaskOperationID,
                                   data: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKPBSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKPBSwiftCentralManager.shared.peripheral()?.pb_custom,
                                                         commandData: data,
                                                         successBlock: { returnData in
                                                             let resultDic = returnData["result"] as? [String: Any]
                                                             let success = (resultDic?["success"] as? Bool) ?? false
                                                             if !success {
                                                                 failedBlock(MKPBSwiftError.operation("Set params error"))
                                                                 return
                                                             }
                                                             sucBlock()
                                                         },
                                                         failureBlock: failedBlock)
    }
}
