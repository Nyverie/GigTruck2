//
//  Shift.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//
import Foundation

struct Shift: Codable, Identifiable {
    
    // MARK: - Propiedades Base
    
    let id: UUID                    // Identificador único del turno
    var platform: Platform          // Plataforma donde trabajó
    var startTime: Date             // Hora de inicio
    var endTime: Date               // Hora de fin
    var completedOrders: Int        // Pedidos completados
    var tipsEarned: Double          // Propinas recibidas
    var platformPayment: Double     // Pago de la plataforma
    var expenses: Double            // Gastos (combustible, etc.)
    var notes: String               // Notas adicionales opcionales
    
    // MARK: - Inicializador
    
    init(
        id: UUID = UUID(),
        platform: Platform,
        startTime: Date,
        endTime: Date,
        completedOrders: Int = 0,
        tipsEarned: Double = 0,
        platformPayment: Double = 0,
        expenses: Double = 0,
        notes: String = ""
    ) {
        self.id = id
        self.platform = platform
        self.startTime = startTime
        self.endTime = endTime
        self.completedOrders = completedOrders
        self.tipsEarned = tipsEarned
        self.platformPayment = platformPayment
        self.expenses = expenses
        self.notes = notes
    }
    
    // MARK: - Propiedades Calculadas (solo lectura, sin lógica de negocio aquí)
    // La lógica real está en ShiftCalculator.swift
    
    /// Duración del turno en horas (Double)
    var durationHours: Double {
        return endTime.timeIntervalSince(startTime) / 3600
    }
    
    /// Duración formateada como "Xh Ym"
    var durationFormatted: String {
        let totalMinutes = Int(endTime.timeIntervalSince(startTime) / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        return "\(hours)h \(minutes)m"
    }
    
    /// Ganancia bruta = propinas + pago plataforma
    var grossIncome: Double {
        return tipsEarned + platformPayment
    }
    
    /// Ganancia neta = ganancia bruta - gastos
    var netProfit: Double {
        return grossIncome - expenses
    }
    
    /// Ganancia por hora
    var earningsPerHour: Double {
        guard durationHours > 0 else { return 0 }
        return netProfit / durationHours
    }
}

// MARK: - Shift + Helpers

extension Shift {
    
    /// Formatea la hora de inicio como "HH:mm"
    var startTimeFormatted: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: startTime)
    }
    
    /// Formatea la hora de fin como "HH:mm"
    var endTimeFormatted: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: endTime)
    }
    
    /// Fecha del turno formateada como "MMM dd, yyyy"
    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: startTime)
    }
    
    /// Comprueba si el turno es de hoy
    var isToday: Bool {
        return Calendar.current.isDateInToday(startTime)
    }
    
    /// Comprueba si el turno es de esta semana
    var isThisWeek: Bool {
        return Calendar.current.isDate(startTime, equalTo: Date(), toGranularity: .weekOfYear)
    }
}

