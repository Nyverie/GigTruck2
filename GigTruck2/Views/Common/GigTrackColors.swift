//
//  GigTrackColors.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//
import UIKit

struct GigTrackColors {
    static let primary          = UIColor(hex: "#34C759")  // Verde principal
    static let primaryDark      = UIColor(hex: "#248A3D")  // Verde oscuro
    static let background       = UIColor(hex: "#000000")  // Fondo negro
    static let cardBackground   = UIColor(hex: "#1C1C1E")  // Tarjetas oscuras
    static let cardSecondary    = UIColor(hex: "#2C2C2E")  // Tarjetas secundarias
    static let textPrimary      = UIColor.white
    static let textSecondary    = UIColor(hex: "#8E8E93")
    static let textTertiary     = UIColor(hex: "#636366")
    static let positive         = UIColor(hex: "#34C759")
    static let negative         = UIColor(hex: "#FF453A")
    static let warning          = UIColor(hex: "#FF9F0A")
    static let separator        = UIColor(hex: "#38383A")
}

// MARK: - UIColor Hex Extension
extension UIColor {
    /// Inicializa UIColor desde un string hexadecimal "#RRGGBB"
    convenience init(hex: String) {
        var hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hex = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        
        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8)  / 255.0
        let b = CGFloat(rgb & 0x0000FF)          / 255.0
        
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}

