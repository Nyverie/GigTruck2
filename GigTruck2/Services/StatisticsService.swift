//
//  StatisticsService.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import Foundation

final class StatisticsService {
    
    static let shared = StatisticsService()
    private init() {}
    
    // MARK: - Resumen Semanal
    
    /// Genera un WeeklySummary a partir de una lista de turnos
    func generateWeeklySummary(from shifts: [Shift]) -> WeeklySummary {
        guard !shifts.isEmpty else { return .empty }
        
        let totalNet    = shifts.reduce(0) { $0 + $1.netProfit }
        let totalGross  = shifts.reduce(0) { $0 + $1.grossIncome }
        let totalExp    = shifts.reduce(0) { $0 + $1.expenses }
        let totalHours  = shifts.reduce(0) { $0 + $1.durationHours }
        let totalOrders = shifts.reduce(0) { $0 + $1.completedOrders }
        let avgPerHour  = totalHours > 0 ? totalNet / totalHours : 0
        
        let bestPlatform = findMostProfitablePlatform(from: shifts)
        let byDay        = earningsByDayOfWeek(from: shifts)
        
        // Calcular rango de la semana
        let weekDates = currentWeekRange()
        
        return WeeklySummary(
            totalNetEarnings: totalNet,
            totalGrossEarnings: totalGross,
            totalExpenses: totalExp,
            totalHoursWorked: totalHours,
            totalOrders: totalOrders,
            averageEarningsPerHour: avgPerHour,
            mostProfitablePlatform: bestPlatform,
            shiftsCount: shifts.count,
            weekStartDate: weekDates.start,
            weekEndDate: weekDates.end,
            earningsByDay: byDay
        )
    }
    
    // MARK: - Resumen del Día
    
    struct DailySummary {
        let totalEarnings: Double
        let netProfit: Double
        let hoursWorked: Double
        let completedOrders: Int
        let pendingOrders: Int
        let earningsPerHour: Double
        let expenses: Double
    }
    
    func generateDailySummary(from shifts: [Shift]) -> DailySummary {
        let todayShifts = shifts.filter { $0.isToday }
        let totalNet    = todayShifts.reduce(0) { $0 + $1.netProfit }
        let totalGross  = todayShifts.reduce(0) { $0 + $1.grossIncome }
        let totalHours  = todayShifts.reduce(0) { $0 + $1.durationHours }
        let totalOrders = todayShifts.reduce(0) { $0 + $1.completedOrders }
        let totalExp    = todayShifts.reduce(0) { $0 + $1.expenses }
        let avgPerHour  = totalHours > 0 ? totalNet / totalHours : 0
        
        return DailySummary(
            totalEarnings: totalGross,
            netProfit: totalNet,
            hoursWorked: totalHours,
            completedOrders: totalOrders,
            pendingOrders: 0,
            earningsPerHour: avgPerHour,
            expenses: totalExp
        )
    }
    
    // MARK: - Helpers Privados
    
    /// Encuentra la plataforma con mayor ganancia neta total
    private func findMostProfitablePlatform(from shifts: [Shift]) -> Platform? {
        var earningsByPlatform: [Platform: Double] = [:]
        for shift in shifts {
            earningsByPlatform[shift.platform, default: 0] += shift.netProfit
        }
        return earningsByPlatform.max(by: { $0.value < $1.value })?.key
    }
    
    /// Agrupa ganancias por día de la semana [Lun=0 ... Dom=6]
    private func earningsByDayOfWeek(from shifts: [Shift]) -> [Double] {
        var result = Array(repeating: 0.0, count: 7)
        let calendar = Calendar.current
        for shift in shifts {
            // weekday: 1=Dom, 2=Lun ... 7=Sáb → convertimos a 0=Lun
            let weekday = calendar.component(.weekday, from: shift.startTime)
            let index = (weekday + 5) % 7 // Convierte a lunes=0
            if index < 7 {
                result[index] += shift.netProfit
            }
        }
        return result
    }
    
    /// Rango de la semana actual (lunes a domingo)
    private func currentWeekRange() -> (start: Date, end: Date) {
        let calendar = Calendar.current
        let today = Date()
        let start = calendar.date(from: calendar.dateComponents(
            [.yearForWeekOfYear, .weekOfYear], from: today
        )) ?? today
        let end = calendar.date(byAdding: .day, value: 6, to: start) ?? today
        return (start, end)
    }
}

