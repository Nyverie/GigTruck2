//
//  ShiftDetailViewModel.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import Foundation

final class ShiftDetailViewModel {
    
    private let shift: Shift
    
    init(shift: Shift) {
        self.shift = shift
    }
    
    var platformName: String    { shift.platform.displayName }
    var platformIcon: String    { shift.platform.icon }
    var dateFormatted: String   { shift.dateFormatted }
    var timeRange: String       { "\(shift.startTimeFormatted) - \(shift.endTimeFormatted)" }
    var duration: String        { shift.durationFormatted }
    var grossIncome: String     { String(format: "$%.2f", shift.grossIncome) }
    var netProfit: String       { String(format: "$%.2f", shift.netProfit) }
    var expenses: String        { String(format: "-$%.2f", shift.expenses) }
    var tips: String            { String(format: "$%.2f", shift.tipsEarned) }
    var platformPay: String     { String(format: "$%.2f", shift.platformPayment) }
    var tripsCompleted: String  { "\(shift.completedOrders) trips" }
    var earningsPerHour: String { String(format: "+$%.2f/hr avg", shift.earningsPerHour) }
    var notes: String           { shift.notes }
    var isCompleted: Bool       { shift.endTime <= Date() }
    
    var earningRating: EarningRating {
        return ShiftCalculator.rateEarningsPerHour(shift.earningsPerHour)
    }
}

