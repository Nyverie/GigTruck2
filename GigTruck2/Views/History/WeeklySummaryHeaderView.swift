//
//  WeeklySummaryHeaderView.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import UIKit

class WeeklySummaryHeaderView: UIView {
    
    // MARK: - UI
    private let summaryCard: UIView = {
        let v = UIView()
        v.backgroundColor = GigTrackColors.cardBackground
        v.layer.cornerRadius = 16
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let earningsLabel: UILabel = makeValueLabel(size: 28)
    private let hoursLabel: UILabel    = makeValueLabel(size: 22)
    private let expensesLabel: UILabel = makeValueLabel(size: 18)
    private let platformLabel: UILabel = makeValueLabel(size: 16)
    
    private let earningsTitleL = makeSmallTitle("NET EARNINGS")
    private let hoursTitleL    = makeSmallTitle("ACTIVE HOURS")
    private let expensesTitleL = makeSmallTitle("EXPENSES")
    private let platformTitleL = makeSmallTitle("TOP PLATFORM")
    
    // Gráfico de barras simple
    private let chartView: SimpleBarChartView = {
        let v = SimpleBarChartView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        addSubview(summaryCard)
        
        let topRow = makeHStack([
            makeStatPair(titleLabel: earningsTitleL, valueLabel: earningsLabel),
            makeStatPair(titleLabel: hoursTitleL, valueLabel: hoursLabel)
        ])
        let midRow = makeHStack([
            makeStatPair(titleLabel: expensesTitleL, valueLabel: expensesLabel),
            makeStatPair(titleLabel: platformTitleL, valueLabel: platformLabel)
        ])
        
        let chartTitleLabel = makeSmallTitle("Daily Income Flow")
        chartTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        [topRow, midRow, chartTitleLabel, chartView].forEach { summaryCard.addSubview($0) }
        
        NSLayoutConstraint.activate([
            summaryCard.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            summaryCard.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            summaryCard.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            summaryCard.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            
            topRow.topAnchor.constraint(equalTo: summaryCard.topAnchor, constant: 20),
            topRow.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 20),
            topRow.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -20),
            
            midRow.topAnchor.constraint(equalTo: topRow.bottomAnchor, constant: 16),
            midRow.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 20),
            midRow.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -20),
            
            chartTitleLabel.topAnchor.constraint(equalTo: midRow.bottomAnchor, constant: 16),
            chartTitleLabel.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 20),
            
            chartView.topAnchor.constraint(equalTo: chartTitleLabel.bottomAnchor, constant: 8),
            chartView.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 20),
            chartView.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -20),
            chartView.heightAnchor.constraint(equalToConstant: 90),
            chartView.bottomAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: -16),
        ])
    }
    
    func configure(with summary: WeeklySummary) {
        earningsLabel.text = String(format: "$%.2f", summary.totalNetEarnings)
        hoursLabel.text    = summary.hoursFormatted
        expensesLabel.text = String(format: "$%.2f", summary.totalExpenses)
        platformLabel.text = summary.mostProfitablePlatform?.displayName ?? "—"
        chartView.setData(summary.earningsByDay)
    }
    
    // MARK: - Factory Helpers
    
    private static func makeValueLabel(size: CGFloat) -> UILabel {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: size, weight: .bold)
        l.textColor = GigTrackColors.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
    
    private static func makeSmallTitle(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
    
    private func makeStatPair(titleLabel: UILabel, valueLabel: UILabel) -> UIStackView {
        let sv = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        sv.axis = .vertical
        sv.spacing = 4
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }
    
    private func makeHStack(_ views: [UIView]) -> UIStackView {
        let sv = UIStackView(arrangedSubviews: views)
        sv.axis = .horizontal
        sv.distribution = .fillEqually
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }
}

// MARK: - SimpleBarChartView

/// Gráfico de barras simple dibujado con Core Graphics
class SimpleBarChartView: UIView {
    
    private var values: [Double] = Array(repeating: 0, count: 7)
    private let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    
    func setData(_ data: [Double]) {
        values = data.count == 7 ? data : Array(repeating: 0, count: 7)
        setNeedsDisplay()
    }
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        let maxValue = values.max() ?? 1
        let barWidth: CGFloat = 20
        let spacing = (rect.width - barWidth * 7) / 8
        let chartHeight: CGFloat = rect.height - 20
        
        for (i, value) in values.enumerated() {
            let x = spacing + CGFloat(i) * (barWidth + spacing)
            let barHeight = maxValue > 0 ? CGFloat(value / maxValue) * chartHeight : 4
            let y = chartHeight - barHeight
            
            // Color según día (miércoles = pico en el diseño)
            let color = value == maxValue ? GigTrackColors.primary : GigTrackColors.cardSecondary
            context.setFillColor(color.cgColor)
            
            let barRect = CGRect(x: x, y: y, width: barWidth, height: max(barHeight, 4))
            let path = UIBezierPath(roundedRect: barRect, cornerRadius: 4)
            context.addPath(path.cgPath)
            context.fillPath()
            
            // Label del día
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 9),
                .foregroundColor: GigTrackColors.textTertiary
            ]
            let label = dayLabels[i] as NSString
            label.draw(
                at: CGPoint(x: x + 2, y: rect.height - 16),
                withAttributes: attrs
            )
        }
    }
}



