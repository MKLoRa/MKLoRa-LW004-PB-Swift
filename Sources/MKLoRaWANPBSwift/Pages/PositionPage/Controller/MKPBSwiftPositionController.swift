//
//  MKPBSwiftPositionController.swift
//  MKLoRaWANPBSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Positioning Strategy 页（对应 OC `MKPBPositionController`）
public class MKPBSwiftPositionController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSections()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_pb_popToRootViewControllerNotification, object: nil)
    }

    // MARK: - loadSections

    private func loadSections() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.showRightIcon = true
        cellModel1.leftMsg = "Bluetooth Fix"
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "GPS Fix"
        dataList.append(cellModel2)

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Positioning Strategy"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKPBSwiftPositionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            //Bluetooth Fix
            let vc = MKLoRaSwiftBleFixController()
            vc.pageProtocol = MKPBSwiftBleFixDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.row == 1 {
            //GPS Fix
            let vc = MKLoRaSwiftLCGpsFixController()
            vc.pageProtocol = MKPBSwiftGpsFixDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKPBSwiftPositionController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        return cell
    }
}
