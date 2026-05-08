//
//  DashboardViewModel.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import Foundation

// Protocolo para notificar cambios al ViewController
protocol DashboardViewModelDelegate: AnyObject {
    func didUpdateDashboard()
}

final class DashboardViewModel {
    
    // MARK: - Dependencies
    private let persistence: ShiftPersistenceService
    private let statistics: StatisticsService
    
    // MARK: - Delegate
    weak var delegate: DashboardViewModelDelegate?
    
    // MARK: - Datos expuestos (read-only para la View)
    private(set) var totalEarnings: Double = 0
    private(set) var netProfit: Double = 0
    private(set) var expenses: Double = 0
    private(set) var hoursWorked: Double = 0
    private(set) var completedOrders: Int = 0
    private(set) var earningsPerHour: Double = 0
    private(set) var isActiveShift: Bool = false
    
    // Strings formateados listos para mostrar en pantalla
    var totalEarningsFormatted: String {
        return String(format: "$%.2f", totalEarnings)
    }
    var netProfitFormatted: String {
        return String(format: "$%.2f", netProfit)
    }
    var expensesFormatted: String {
        return String(format: "-$%.2f", expenses)
    }
    var hoursWorkedFormatted: String {
        return ShiftCalculator.formatDuration(hours: hoursWorked)
    }
    var earningsPerHourFormatted: String {
        return String(format: "$%.2f /hr", earningsPerHour)
    }
    var completedOrdersFormatted: String {
        return "\(completedOrders) deliveries"
    }
    
    // MARK: - Init
    init(
        persistence: ShiftPersistenceService = .shared,
        statistics: StatisticsService = .shared
    ) {
        self.persistence = persistence
        self.statistics = statistics
    }
    
    // MARK: - Public Methods
    
    /// Recarga los datos del día desde la persistencia
    func loadDashboardData() {
        let todayShifts = persistence.loadTodayShifts()
        let summary = statistics.generateDailySummary(from: todayShifts)
        
        totalEarnings  = summary.totalEarnings
        netProfit      = summary.netProfit
        expenses       = summary.expenses
        hoursWorked    = summary.hoursWorked
        completedOrders = summary.completedOrders
        earningsPerHour = summary.earningsPerHour
        
        delegate?.didUpdateDashboard()
    }
    
    /// Obtiene el rating de las ganancias por hora
    func earningsRating() -> EarningRating {
        return ShiftCalculator.rateEarningsPerHour(earningsPerHour)
    }
}


