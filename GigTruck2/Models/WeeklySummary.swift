//
//  WeeklySummary.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import Foundation

struct WeeklySummary {
    let totalNetEarnings: Double        // Ganancia neta acumulada
    let totalGrossEarnings: Double      // Ganancia bruta acumulada
    let totalExpenses: Double           // Gastos totales
    let totalHoursWorked: Double        // Horas trabajadas totales
    let totalOrders: Int                // Pedidos totales
    let averageEarningsPerHour: Double  // Promedio de ganancia por hora
    let mostProfitablePlatform: Platform? // Plataforma más rentable
    let shiftsCount: Int                // Número de turnos
    let weekStartDate: Date             // Inicio de la semana
    let weekEndDate: Date               // Fin de la semana
    
    // Ganancia por día de la semana [0=Lun ... 6=Dom]
    let earningsByDay: [Double]
    
    // Horas formateadas "34h 15m"
    var hoursFormatted: String {
        let hours = Int(totalHoursWorked)
        let minutes = Int((totalHoursWorked - Double(hours)) * 60)
        return "\(hours)h \(minutes)m"
    }
    
    // Resumen vacío cuando no hay datos
    static var empty: WeeklySummary {
        return WeeklySummary(
            totalNetEarnings: 0,
            totalGrossEarnings: 0,
            totalExpenses: 0,
            totalHoursWorked: 0,
            totalOrders: 0,
            averageEarningsPerHour: 0,
            mostProfitablePlatform: nil,
            shiftsCount: 0,
            weekStartDate: Date(),
            weekEndDate: Date(),
            earningsByDay: Array(repeating: 0, count: 7)
        )
    }
}

