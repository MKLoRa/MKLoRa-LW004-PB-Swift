//
//  MKPBSwiftBleTxPowerCell.swift
//  MKLoRaWANPBSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// Tx Power 行模型（对应 OC `MKPBBleTxPowerCellModel`）
public class MKPBSwiftBleTxPowerCellModel {

    /// 0:-40dBm 1:-20dBm 2:-16dBm 3:-12dBm 4:-8dBm 5:-4dBm 6:0dBm 7:3dBm 8:4dBm
    public var txPower: Int = 0

    public init() {}
}

/// Tx Power 行代理（对应 OC `MKPBBleTxPowerCellDelegate`）
public protocol MKPBSwiftBleTxPowerCellDelegate: AnyObject {

    func mk_pb_txPowerValueChanged(_ txPower: MKPBSwiftTxPower)
}

/// Tx Power 行（对应 OC `MKPBBleTxPowerCell`）
/// 公共库没有对应的 Cell，这里按 OC 的布局自绘
public class MKPBSwiftBleTxPowerCell: MKSwiftBaseCell {

    public var dataModel: MKPBSwiftBleTxPowerCellModel? {
        didSet {
            guard let dataModel = dataModel else { return }
            txPowerSlider.value = Float(dataModel.txPower)
            txPowerValueLabel.text = txPowerValueText(Float(dataModel.txPower))
        }
    }

    public weak var delegate: MKPBSwiftBleTxPowerCellDelegate?

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKPBSwiftBleTxPowerCell {
        let identifier = "MKPBSwiftBleTxPowerCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKPBSwiftBleTxPowerCell {
            return cell
        }

        return MKPBSwiftBleTxPowerCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Init

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(txPowerMsgLabel)
        contentView.addSubview(txPowerSlider)
        contentView.addSubview(txPowerValueLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        txPowerMsgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.top.equalTo(10)
            make.right.equalTo(-15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        txPowerSlider.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(txPowerValueLabel.snp.left).offset(-5)
            make.top.equalTo(txPowerMsgLabel.snp.bottom).offset(15)
            make.height.equalTo(10)
        }
        txPowerValueLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(txPowerSlider)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    // MARK: - event method

    @objc private func txPowerSliderValueChanged() {
        txPowerValueLabel.text = txPowerValueText(txPowerSlider.value)
        let value = Int(txPowerSlider.value)
        delegate?.mk_pb_txPowerValueChanged(MKPBSwiftTxPower(rawValue: value) ?? .neg40dBm)
    }

    // MARK: - private method

    private func txPowerValueText(_ sliderValue: Float) -> String {
        if sliderValue >= 0 && sliderValue < 1 {
            return "-40dBm"
        }
        if sliderValue >= 1 && sliderValue < 2 {
            return "-20dBm"
        }
        if sliderValue >= 2 && sliderValue < 3 {
            return "-16dBm"
        }
        if sliderValue >= 3 && sliderValue < 4 {
            return "-12dBm"
        }
        if sliderValue >= 4 && sliderValue < 5 {
            return "-8dBm"
        }
        if sliderValue >= 5 && sliderValue < 6 {
            return "-4dBm"
        }
        if sliderValue >= 6 && sliderValue < 7 {
            return "0dBm"
        }
        if sliderValue >= 7 && sliderValue < 8 {
            return "3dBm"
        }
        return "4dBm"
    }

    // MARK: - getter

    private lazy var txPowerMsgLabel: UILabel = {
        let txPowerMsgLabel = UILabel()
        txPowerMsgLabel.textAlignment = .left
        txPowerMsgLabel.numberOfLines = 0
        txPowerMsgLabel.attributedText = MKSwiftUIAdaptor.createAttributedString(strings: ["Tx Power", "   (-40,-20,-16,-12,-8,-4,0,+3,+4)"],
                                                                                 fonts: [MKFont.font(15), MKFont.font(13)],
                                                                                 colors: [MKColor.defaultText, MKColor.rgb(223, 223, 223)])
        return txPowerMsgLabel
    }()

    private lazy var txPowerSlider: UISlider = {
        let txPowerSlider = UISlider()
        txPowerSlider.maximumValue = 8
        txPowerSlider.minimumValue = 0
        txPowerSlider.value = 0
        txPowerSlider.addTarget(self, action: #selector(txPowerSliderValueChanged), for: .valueChanged)
        return txPowerSlider
    }()

    private lazy var txPowerValueLabel: UILabel = {
        let txPowerValueLabel = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(11))
        txPowerValueLabel.textAlignment = .left
        txPowerValueLabel.text = "-12dBm"
        return txPowerValueLabel
    }()
}
