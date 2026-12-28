//
//  MKPBSwiftExitAlarmTypeCell.swift
//  MKLoRaWANPBSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// Exit Alarm Type 行模型（对应 OC `MKPBExitAlarmTypeCellModel`）
public class MKPBSwiftExitAlarmTypeCellModel {

    public var index: Int = 0

    public var pressTime: String = ""

    public init() {}
}

/// Exit Alarm Type 行代理（对应 OC `MKPBExitAlarmTypeCellDelegate`）
public protocol MKPBSwiftExitAlarmTypeCellDelegate: AnyObject {

    func pb_exitAlarmTypeTimeValueChanged(_ index: Int, value: String)
}

/// Exit Alarm Type 行（对应 OC `MKPBExitAlarmTypeCell`）
/// 公共库没有对应的 Cell，这里按 OC 的布局自绘
public class MKPBSwiftExitAlarmTypeCell: MKSwiftBaseCell {

    public var dataModel: MKPBSwiftExitAlarmTypeCellModel? {
        didSet {
            guard let dataModel = dataModel else { return }
            textField.text = dataModel.pressTime
        }
    }

    public weak var delegate: MKPBSwiftExitAlarmTypeCellDelegate?

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKPBSwiftExitAlarmTypeCell {
        let identifier = "MKPBSwiftExitAlarmTypeCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKPBSwiftExitAlarmTypeCell {
            return cell
        }

        return MKPBSwiftExitAlarmTypeCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Init

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(pressLabel)
        contentView.addSubview(textField)
        contentView.addSubview(unitLabel)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(textFieldHiddenKeyboard),
                                               name: Notification.Name("MKTextFieldNeedHiddenKeyboard"),
                                               object: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        unitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(20)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-5)
            make.width.equalTo(60)
            make.centerY.equalTo(contentView)
            make.height.equalTo(30)
        }
        pressLabel.snp.remakeConstraints { make in
            make.right.equalTo(textField.snp.left).offset(-5)
            make.width.equalTo(80)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(pressLabel.snp.left).offset(-10)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(14).lineHeight)
        }
    }

    // MARK: - note

    @objc private func textFieldHiddenKeyboard() {
        textField.resignFirstResponder()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(14))
        msgLabel.textAlignment = .left
        msgLabel.text = "Exit Alarm Type"
        return msgLabel
    }()

    private lazy var pressLabel: UILabel = {
        let pressLabel = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(13))
        pressLabel.textAlignment = .right
        pressLabel.text = "Long press"
        return pressLabel
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .realNumberOnly)
        textField.placeholder = "5~15"
        textField.maxLength = 2
        textField.font = MKFont.font(15)
        textField.textAlignment = .center
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            guard let dataModel = self.dataModel else { return }
            self.delegate?.pb_exitAlarmTypeTimeValueChanged(dataModel.index, value: text)
        }
        return textField
    }()

    private lazy var unitLabel: UILabel = {
        let unitLabel = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(12))
        unitLabel.textAlignment = .left
        unitLabel.text = "s"
        return unitLabel
    }()
}
