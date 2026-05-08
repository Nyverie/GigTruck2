//
//  ShiftCalculator.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import Foundation

final class ShiftCalculator {
    
    // MARK: - Cálculos de Ganancia
    
    /// Calcula la ganancia bruta de un turno
    /// - Parameters:
    ///   - platformPayment: Pago recibido por la plataforma
    ///   - tips: Propinas recibidas
    /// - Returns: Suma total de ingresos brutos
    static func calculateGrossIncome(platformPayment: Double, tips: Double) -> Double {
        return platformPayment + tips
    }
    
    /// Calcula la ganancia NETA de un turno
    /// FÓRMULA: (propinas + pagos plataforma) - gastos del día
    /// - Parameters:
    ///   - platformPayment: Pago de la plataforma
    ///   - tips: Propinas recibidas
    ///   - expenses: Gastos del turno (combustible, etc.)
    /// - Returns: Ganancia neta real
    static func calculateNetProfit(
        platformPayment: Double,
        tips: Double,
        expenses: Double
    ) -> Double {
        let gross = calculateGrossIncome(platformPayment: platformPayment, tips: tips)
        return gross - expenses
    }
    
    /// Calcula la ganancia por hora
    /// - Parameters:
    ///   - netProfit: Ganancia neta del turno
    ///   - durationHours: Duración del turno en horas
    /// - Returns: Ganancia por hora, o 0 si la duración es 0
    static func calculateEarningsPerHour(netProfit: Double, durationHours: Double) -> Double {
        guard durationHours > 0 else { return 0 }
        return netProfit / durationHours
    }
    
    // MARK: - Cálculos de Tiempo
    
    /// Calcula la duración en horas entre dos fechas
    static func calculateDurationHours(startTime: Date, endTime: Date) -> Double {
        guard endTime > startTime else { return 0 }
        return endTime.timeIntervalSince(startTime) / 3600
    }
    
    /// Formatea duración en horas a "Xh Ym"
    static func formatDuration(hours: Double) -> String {
        guard hours > 0 else { return "0h 0m" }
        let totalMinutes = Int(hours * 60)
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        return "\(h)h \(m)m"
    }
    
    // MARK: - Validaciones
    
    /// Valida que los datos de un turno son correctos antes de guardarlo
    /// - Returns: nil si es válido, o mensaje de error
    static func validateShiftData(
        startTime: Date,
        endTime: Date,
        platformPayment: Double,
        expenses: Double
    ) -> String? {
        if endTime <= startTime {
            return "La hora de fin debe ser posterior a la hora de inicio"
        }
        let duration = calculateDurationHours(startTime: startTime, endTime: endTime)
        if duration > 24 {
            return "La duración del turno no puede superar 24 horas"
        }
        if platformPayment < 0 {
            return "El pago de la plataforma no puede ser negativo"
        }
        if expenses < 0 {
            return "Los gastos no pueden ser negativos"
        }
        return nil // nil = sin errores
    }
    
    // MARK: - Eficiencia
    
    /// Calcula la eficiencia del turno en ganancia por milla/kilómetro (si aplica)
    static func calculateEfficiency(netProfit: Double, distance: Double) -> Double {
        guard distance > 0 else { return 0 }
        return netProfit / distance
    }
    
    /// Determina si la ganancia por hora es buena, regular o baja
    static func rateEarningsPerHour(_ earningsPerHour: Double) -> EarningRating {
        switch earningsPerHour {
        case let x where x >= 25: return .excellent
        case let x where x >= 15: return .good
        case let x where x >= 8:  return .average
        default:                   return .poor
        }
    }
}

// MARK: - EarningRating Enum

enum EarningRating {
    case excellent, good, average, poor
    
    var label: String {
        switch self {
        case .excellent: return "🔥 Excelente"
        case .good:      return "✅ Bueno"
        case .average:   return "⚡ Regular"
        case .poor:      return "⚠️ Bajo"
        }
    }
    
    var color: UIColor {
        switch self {
        case .excellent: return GigTrackColors.primary
        case .good:      return .systemGreen
        case .average:   return .systemYellow
        case .poor:      return .systemRed
        }
    }
}

