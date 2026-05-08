//
//  GigTrackTextField.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//


import UIKit

class GigTrackTextField: UITextField {
    
    private let padding = UIEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor    = GigTrackColors.cardSecondary
        textColor          = GigTrackColors.textPrimary
        tintColor          = GigTrackColors.primary
        layer.cornerRadius = 10
        layer.borderWidth  = 1
        layer.borderColor  = GigTrackColors.separator.cgColor
        font = UIFont.systemFont(ofSize: 15)
        attributedPlaceholder = NSAttributedString(
            string: placeholder ?? "",
            attributes: [.foregroundColor: GigTrackColors.textTertiary]
        )
        heightAnchor.constraint(equalToConstant: 48).isActive = true
    }
    
    // Añade padding interno
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: padding)
    }
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: padding)
    }
}

