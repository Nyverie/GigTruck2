//
//  RegisterShiftViewModel.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import Foundation

protocol RegisterShiftViewModelDelegate: AnyObject {
    func didUpdateCalculations()
    func didSaveShift()
    func didFailValidation(message: String)
}

final class RegisterShiftViewModel {
    
    // MARK: - Dependencies
    private let persistence: ShiftPersistenceService
    
    // MARK: - Delegate
    weak var delegate: RegisterShiftViewModelDelegate?
    
    // MARK: - Input properties (el VC los actualiza)
    var selectedPlatform: Platform = .rappi
    var startTime: Date = Date()
    var endTime: Date = Calendar.current.date(byAdding: .hour, value: 6, to: Date()) ?? Date()
    var completedOrders: Int = 0
    var tipsEarned: Double = 0
    var platformPayment: Double = 0
    var expenses: Double = 0
    var notes: String = ""
    
    // MARK: - Outputs calculados (el VC solo los lee)
    private(set) var duration: String = "0h 0m"
    private(set) var grossIncome: Double = 0
    private(set) var netProfit: Double = 0
    private(set) var earningsPerHour: Double = 0
    
    var grossIncomeFormatted: String { String(format: "$%.2f", grossIncome) }
    var netProfitFormatted: String   { String(format: "$%.2f", netProfit)   }
    var earningsPerHourFormatted: String { String(format: "$%.2f /hr", earningsPerHour) }
    
    // MARK: - Init
    init(persistence: ShiftPersistenceService = .shared) {
        self.persistence = persistence
    }
    
    // MARK: - Métodos Públicos
    
    /// Llamado cada vez que el usuario modifica cualquier campo
    /// Recalcula todo en tiempo real
    func recalculate() {
        let hours = ShiftCalculator.calculateDurationHours(startTime: startTime, endTime: endTime)
        duration     = ShiftCalculator.formatDuration(hours: hours)
        grossIncome  = ShiftCalculator.calculateGrossIncome(platformPayment: platformPayment, tips: tipsEarned)
        netProfit    = ShiftCalculator.calculateNetProfit(platformPayment: platformPayment, tips: tipsEarned, expenses: expenses)
        earningsPerHour = ShiftCalculator.calculateEarningsPerHour(netProfit: netProfit, durationHours: hours)
        
        delegate?.didUpdateCalculations()
    }
    
    /// Valida y guarda el turno
    func saveShift() {
        // 1. Validar datos
        if let error = ShiftCalculator.validateShiftData(
            startTime: startTime,
            endTime: endTime,
            platformPayment: platformPayment,
            expenses: expenses
        ) {
            delegate?.didFailValidation(message: error)
            return
        }
        
        // 2. Crear el modelo
        let shift = Shift(
            platform: selectedPlatform,
            startTime: startTime,
            endTime: endTime,
            completedOrders: completedOrders,
            tipsEarned: tipsEarned,
            platformPayment: platformPayment,
            expenses: expenses,
            notes: notes
        )
        
        // 3. Persistir
        persistence.saveShift(shift)
        
        // 4. Notificar éxito
        delegate?.didSaveShift()
    }
    
    /// Reinicia el formulario a valores por defecto
    func resetForm() {
        selectedPlatform = .rappi
        startTime = Date()
        endTime = Calendar.current.date(byAdding: .hour, value: 6, to: Date()) ?? Date()
        completedOrders = 0
        tipsEarned = 0
        platformPayment = 0
        expenses = 0
        notes = ""
        recalculate()
    }
}

