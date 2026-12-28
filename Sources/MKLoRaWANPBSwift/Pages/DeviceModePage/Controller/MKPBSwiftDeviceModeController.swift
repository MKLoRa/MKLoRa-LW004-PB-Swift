//
//  MKPBSwiftDeviceModeController.swift
//  MKLoRaWANPBSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Device Mode 页（对应 OC `MKPBDeviceModeController`）
public class MKPBSwiftDeviceModeController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
        readDataFromDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        MKPBSwiftInterface.pb_readWorkMode(sucBlock: { [weak self] returnData in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let result = returnData["result"] as? [String: Any]
            self.updateDeviceMode(MKPBSwiftValue.int(result?["mode"]))
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveWorkModeToDevice(_ mode: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        let deviceMode = MKPBSwiftDeviceMode(rawValue: mode) ?? .standbyMode
        MKPBSwiftInterface.pb_configWorkMode(deviceMode, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section0List[0]
            cellModel.dataListIndex = mode
            self.tableView.reloadSections(IndexSet(integer: 0), with: .none)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadSections(IndexSet(integer: 0), with: .none)
        })
    }

    // MARK: - updateCellValues

    private func updateDeviceMode(_ mode: Int) {
        let cellModel = section0List[0]
        cellModel.dataListIndex = mode
        tableView.reloadSections(IndexSet(integer: 0), with: .none)
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Device Mode"
        cellModel.dataList = ["Standby Mode", "Timing Mode", "Periodic Mode", "Motion Mode"]
        cellModel.dataListIndex = 2
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.leftMsg = "Timing Mode"
        cellModel1.showRightIcon = true
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.leftMsg = "Periodic Mode"
        cellModel2.showRightIcon = true
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.leftMsg = "Motion Mode"
        cellModel3.showRightIcon = true
        section1List.append(cellModel3)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Mode"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKPBSwiftDeviceModeController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 1 && indexPath.row == 0 {
            //Timing Mode
            let vc = MKLoRaSwiftTimingModeController()
            vc.pageProtocol = MKPBSwiftTimingModeModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 1 {
            //Periodic Mode
            let vc = MKLoRaSwiftPeriodicModeController()
            vc.pageProtocol = MKPBSwiftPeriodicModeModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 2 {
            //Motion Mode
            let vc = MKLoRaSwiftMotionModeController()
            vc.pageProtocol = MKPBSwiftMotionModeModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKPBSwiftDeviceModeController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        2
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        return section1List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKPBSwiftDeviceModeController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前 cell 所在的 index
    ///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            //Device Mode
            saveWorkModeToDevice(dataListIndex)
            return
        }
    }
}
