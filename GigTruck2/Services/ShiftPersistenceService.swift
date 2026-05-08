//
//  ShiftPersistenceService.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import Foundation

final class ShiftPersistenceService {
    
    // MARK: - Singleton
    static let shared = ShiftPersistenceService()
    private init() {} // Privado para forzar uso del singleton
    
    // MARK: - Keys
    private enum Keys {
        static let shifts = "gigtrack_shifts_v1"
    }
    
    // MARK: - CRUD Operations
    
    /// Guarda un nuevo turno
    func saveShift(_ shift: Shift) {
        var allShifts = loadAllShifts()
        allShifts.append(shift)
        persist(allShifts)
    }
    
    /// Carga todos los turnos guardados
    func loadAllShifts() -> [Shift] {
        guard let data = UserDefaults.standard.data(forKey: Keys.shifts) else {
            return []
        }
        do {
            let decoder = JSONDecoder()
            return try decoder.decode([Shift].self, from: data)
        } catch {
            print("❌ Error decodificando turnos: \(error)")
            return []
        }
    }
    
    /// Carga solo los turnos de hoy
    func loadTodayShifts() -> [Shift] {
        return loadAllShifts().filter { $0.isToday }
    }
    
    /// Carga turnos de la semana actual
    func loadThisWeekShifts() -> [Shift] {
        return loadAllShifts().filter { $0.isThisWeek }
    }
    
    /// Carga turnos filtrados por plataforma
    func loadShifts(for platform: Platform) -> [Shift] {
        return loadAllShifts().filter { $0.platform == platform }
    }
    
    /// Elimina un turno por ID
    func deleteShift(withId id: UUID) {
        var allShifts = loadAllShifts()
        allShifts.removeAll { $0.id == id }
        persist(allShifts)
    }
    
    /// Actualiza un turno existente
    func updateShift(_ updatedShift: Shift) {
        var allShifts = loadAllShifts()
        if let index = allShifts.firstIndex(where: { $0.id == updatedShift.id }) {
            allShifts[index] = updatedShift
            persist(allShifts)
        }
    }
    
    /// Elimina TODOS los datos (útil para pruebas)
    func clearAllData() {
        UserDefaults.standard.removeObject(forKey: Keys.shifts)
    }
    
    // MARK: - Private
    
    private func persist(_ shifts: [Shift]) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(shifts)
            UserDefaults.standard.set(data, forKey: Keys.shifts)
        } catch {
            print("❌ Error guardando turnos: \(error)")
        }
    }
}

