//
//  MKPBSwiftAlarmFunctionController.swift
//  MKLoRaWANPBSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Alarm Function 页（对应 OC `MKPBAlarmFunctionController`）
public class MKPBSwiftAlarmFunctionController: MKSwiftBaseViewController {

    private lazy var dataModel: MKPBSwiftAlarmFunctionModel = MKPBSwiftAlarmFunctionModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKPBSwiftExitAlarmTypeCellModel] = []

    private var section2List: [MKSwiftNormalTextCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveParamsToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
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

    private func saveParamsToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Alarm Type"
        cellModel.dataList = ["NO", "Alert", "SOS"]
        cellModel.dataListIndex = dataModel.alarmType
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKPBSwiftExitAlarmTypeCellModel()
        cellModel.index = 0
        cellModel.pressTime = dataModel.pressTime
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.showRightIcon = true
        cellModel1.leftMsg = "Alert Settings"
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "SOS Settings"
        section2List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Alarm Function"
        rightButton.setImage(MKPBSwiftResource.icon(name: "pb_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKPBSwiftAlarmFunctionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 2 && indexPath.row == 0 {
            // Alert Settings
            let vc = MKPBSwiftAlertSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 2 && indexPath.row == 1 {
            // SOS Settings
            let vc = MKPBSwiftSOSSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKPBSwiftAlarmFunctionController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        3
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKPBSwiftExitAlarmTypeCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
///   - value: dataList[dataListIndex]
extension MKPBSwiftAlarmFunctionController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Alarm Type
            dataModel.alarmType = dataListIndex
            let cellModel = section0List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}

// MARK: - MKPBSwiftExitAlarmTypeCellDelegate
extension MKPBSwiftAlarmFunctionController: MKPBSwiftExitAlarmTypeCellDelegate {

    public func pb_exitAlarmTypeTimeValueChanged(_ index: Int, value: String) {
        if index == 0 {
            // Exit Alarm Type
            dataModel.pressTime = value
            let cellModel = section1List[0]
            cellModel.pressTime = value
            return
        }
    }
}
