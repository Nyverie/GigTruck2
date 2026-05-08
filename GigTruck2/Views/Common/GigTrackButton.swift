//
//  GigTrackButton.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//


import UIKit

class GigTrackButton: UIButton {
    
    enum Style {
        case primary    // Verde sólido
        case secondary  // Gris oscuro
        case outlined   // Solo borde verde
    }
    
    private var style: Style = .primary
    
    // MARK: - Configuración
    
    static func make(title: String, style: Style = .primary) -> GigTrackButton {
        let btn = GigTrackButton(type: .system)
        btn.configure(title: title, style: style)
        return btn
    }
    
    func configure(title: String, style: Style = .primary) {
        self.style = style
        setTitle(title, for: .normal)
        titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        layer.cornerRadius = 12
        layer.masksToBounds = true
        heightAnchor.constraint(equalToConstant: 52).isActive = true
        applyStyle()
    }
    
    private func applyStyle() {
        switch style {
        case .primary:
            backgroundColor = GigTrackColors.primary
            setTitleColor(.black, for: .normal)
        case .secondary:
            backgroundColor = GigTrackColors.cardSecondary
            setTitleColor(GigTrackColors.textPrimary, for: .normal)
        case .outlined:
            backgroundColor = .clear
            setTitleColor(GigTrackColors.primary, for: .normal)
            layer.borderWidth = 1.5
            layer.borderColor = GigTrackColors.primary.cgColor
        }
    }
    
    // Efecto de tap
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        UIView.animate(withDuration: 0.1) { self.alpha = 0.7 }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        UIView.animate(withDuration: 0.1) { self.alpha = 1.0 }
    }
}

