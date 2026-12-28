//
//  MKPBSwiftOnOffSettingsController.swift
//  MKLoRaWANPBSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// ON/OFF Settings 页（对应 OC `MKPBOnOffSettingsController`）
public class MKPBSwiftOnOffSettingsController: MKSwiftBaseViewController {

    private lazy var dataModel: MKPBSwiftOnOffSettingsModel = MKPBSwiftOnOffSettingsModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftTextSwitchCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - 关机

    private func powerOff() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            let cellModel = self.dataList[2]
            cellModel.isOn = false
            self.tableView.mk_reloadRow(2, inSection: 0, with: .none)
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendPowerOffCommandToDevice()
        })

        let msg = "Are you sure to turn off the device? Please make sure the device has a button to turn on!"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!",
                            message: msg,
                            notificationName: Notification.Name.mk_pb_needDismissAlert.rawValue)
    }

    private func sendPowerOffCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKPBSwiftInterface.pb_powerOff(sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(2, inSection: 0, with: .none)
        })
    }

    private func shutDownPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKPBSwiftInterface.pb_configShutDownPayloadStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
            let cellModel = self.dataList[0]
            cellModel.isOn = isOn
            self.dataModel.payload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(0, inSection: 0, with: .none)
        })
    }

    private func turnOffDeviceByButton(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKPBSwiftInterface.pb_configTurnOffDeviceByButtonStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
            let cellModel = self.dataList[1]
            cellModel.isOn = isOn
            self.dataModel.button = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(1, inSection: 0, with: .none)
        })
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        dataList.removeAll()

        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Shut-Down Payload"
        cellModel1.isOn = dataModel.payload
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "OFF by Button"
        cellModel2.isOn = dataModel.button
        dataList.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Power Off"
        dataList.append(cellModel3)

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "ON/OFF Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKPBSwiftOnOffSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }
}

// MARK: - UITableViewDataSource
extension MKPBSwiftOnOffSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKPBSwiftOnOffSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Shut-Down Payload
            shutDownPayload(isOn)
            return
        }
        if index == 1 {
            // OFF by Button
            turnOffDeviceByButton(isOn)
            return
        }
        if index == 2 {
            // Power Off
            powerOff()
            return
        }
    }
}
