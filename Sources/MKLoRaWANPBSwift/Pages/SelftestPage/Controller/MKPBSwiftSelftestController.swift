//
//  MKPBSwiftSelftestController.swift
//  MKLoRaWANPBSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// Selftest Interface 页（对应 OC `MKPBSelftestController`）
public class MKPBSwiftSelftestController: MKSwiftBaseViewController {

    private lazy var dataModel: MKPBSwiftSelftestModel = MKPBSwiftSelftestModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// Selftest Status
    private var section0List: [MKPBSwiftSelftestCellModel] = []

    /// PCBA Status
    private var section1List: [MKPBSwiftPCBAStatusCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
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

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKPBSwiftSelftestCellModel()
        cellModel.value0 = (MKPBSwiftValue.int(dataModel.bit0) == 0 && MKPBSwiftValue.int(dataModel.bit1) == 0) ? "0" : ""
        cellModel.value1 = MKPBSwiftValue.int(dataModel.bit0) == 1 ? "1" : ""
        cellModel.value2 = MKPBSwiftValue.int(dataModel.bit1) == 1 ? "2" : ""
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKPBSwiftPCBAStatusCellModel()
        cellModel.value0 = MKPBSwiftValue.int(dataModel.pcbaStatus) == 0 ? "0" : ""
        cellModel.value1 = MKPBSwiftValue.int(dataModel.pcbaStatus) == 1 ? "1" : ""
        cellModel.value2 = MKPBSwiftValue.int(dataModel.pcbaStatus) == 2 ? "2" : ""
        section1List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Selftest Interface"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKPBSwiftSelftestController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 60
        }
        return 44
    }
}

// MARK: - UITableViewDataSource
extension MKPBSwiftSelftestController: UITableViewDataSource {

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
            let cell = MKPBSwiftSelftestCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        let cell = MKPBSwiftPCBAStatusCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        return cell
    }
}
