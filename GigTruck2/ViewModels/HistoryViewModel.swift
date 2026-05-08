//
//  HistoryViewModel.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
import Foundation

protocol HistoryViewModelDelegate: AnyObject {
    func didUpdateHistory()
}

final class HistoryViewModel {
    
    // MARK: - Dependencies
    private let persistence: ShiftPersistenceService
    private let statistics: StatisticsService
    
    // MARK: - Delegate
    weak var delegate: HistoryViewModelDelegate?
    
    // MARK: - State
    private var allWeekShifts: [Shift] = []
    private(set) var filteredShifts: [Shift] = []
    private(set) var weeklySummary: WeeklySummary = .empty
    var selectedFilter: Platform? = nil // nil = todas las plataformas
    
    // MARK: - Init
    init(
        persistence: ShiftPersistenceService = .shared,
        statistics: StatisticsService = .shared
    ) {
        self.persistence = persistence
        self.statistics = statistics
    }
    
    // MARK: - Métodos Públicos
    
    func loadData() {
        allWeekShifts = persistence.loadThisWeekShifts()
            .sorted { $0.startTime > $1.startTime } // Más reciente primero
        weeklySummary = statistics.generateWeeklySummary(from: allWeekShifts)
        applyFilter()
    }
    
    func applyFilter(platform: Platform? = nil) {
        selectedFilter = platform
        if let platform = platform {
            filteredShifts = allWeekShifts.filter { $0.platform == platform }
        } else {
            filteredShifts = allWeekShifts
        }
        delegate?.didUpdateHistory()
    }
    
    func deleteShift(at index: Int) {
        guard index < filteredShifts.count else { return }
        let shift = filteredShifts[index]
        persistence.deleteShift(withId: shift.id)
        loadData()
    }
    
    func shift(at index: Int) -> Shift? {
        guard index < filteredShifts.count else { return nil }
        return filteredShifts[index]
    }
    
    // Plataformas con al menos un turno (para los filtros)
    var availablePlatforms: [Platform] {
        let platforms = allWeekShifts.map { $0.platform }
        return Array(Set(platforms)).sorted { $0.displayName < $1.displayName }
    }
}


