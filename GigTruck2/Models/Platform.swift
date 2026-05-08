//
//  Platform.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//
import UIKit

enum Platform: String, CaseIterable, Codable {
    case rappi      = "Rappi"
    case uberEats   = "Uber Eats"
    case pedidosYa  = "PedidosYa"
    case inDrive    = "InDrive"
    case uber       = "Uber X"
    case lyft       = "Lyft"
    case doorDash   = "DoorDash"
    case other      = "Otro"
    
    // Nombre legible para mostrar en la UI
    var displayName: String { return self.rawValue }
    
    // Color representativo de cada plataforma
    var color: UIColor {
        switch self {
        case .rappi:     return UIColor(hex: "#FF441B")
        case .uberEats:  return UIColor(hex: "#06C167")
        case .pedidosYa: return UIColor(hex: "#FF6900")
        case .inDrive:   return UIColor(hex: "#FFDD00")
        case .uber:      return UIColor(hex: "#000000")
        case .lyft:      return UIColor(hex: "#FF00BF")
        case .doorDash:  return UIColor(hex: "#FF3008")
        case .other:     return UIColor(hex: "#8E8E93")
        }
    }
    
    // Emoji/símbolo para identificar la plataforma visualmente
    var icon: String {
        switch self {
        case .rappi:     return "🛵"
        case .uberEats:  return "🍔"
        case .pedidosYa: return "🟡"
        case .inDrive:   return "🚗"
        case .uber:      return "⬛"
        case .lyft:      return "🩷"
        case .doorDash:  return "🔴"
        case .other:     return "📦"
        }
    }
}

