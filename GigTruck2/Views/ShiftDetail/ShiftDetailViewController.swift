//
//  ShiftDetailViewController.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import UIKit

class ShiftDetailViewController: UIViewController {
    
    private let viewModel: ShiftDetailViewModel
    
    init(viewModel: ShiftDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }
    
    // MARK: - UI Elements
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    // Header con plataforma
    private let platformHeaderCard = makeCard()
    private let platformIconLabel  = makeEmojiLabel(size: 36)
    private let platformNameLabel  = makeTitleLabel(size: 20)
    private let completedBadge     = makeBadge(text: "COMPLETED", color: GigTrackColors.primary)
    private let dateLabel          = makeSecondaryLabel()
    private let durationLabel      = makeSecondaryLabel()
    private let timeRangeLabel     = makeSecondaryLabel()
    
    // Net Profit destacado
    private let netProfitCard  = makeGreenCard()
    private let netProfitValue = makeTitleLabel(size: 36)
    private let netProfitBadge = makeSecondaryLabel()
    
    // Desglose
    private let breakdownCard    = makeCard()
    private let grossIncomeValue = makeTitleLabel(size: 18)
    private let expensesValue    = makeTitleLabel(size: 18)
    private let tripsValue       = makeTitleLabel(size: 18)
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        populateData()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = GigTrackColors.background
        title = "Shift Detail"
        navigationController?.navigationBar.tintColor = GigTrackColors.primary
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])
        
        setupPlatformCard()
        setupNetProfitCard()
        setupBreakdownCard()
    }
    
    private func setupPlatformCard() {
        contentView.addSubview(platformHeaderCard)
        [platformIconLabel, platformNameLabel, completedBadge,
         dateLabel, durationLabel, timeRangeLabel].forEach { platformHeaderCard.addSubview($0) }
        
        NSLayoutConstraint.activate([
            platformHeaderCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            platformHeaderCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            platformHeaderCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            platformIconLabel.topAnchor.constraint(equalTo: platformHeaderCard.topAnchor, constant: 20),
            platformIconLabel.leadingAnchor.constraint(equalTo: platformHeaderCard.leadingAnchor, constant: 20),
            
            platformNameLabel.centerYAnchor.constraint(equalTo: platformIconLabel.centerYAnchor),
            platformNameLabel.leadingAnchor.constraint(equalTo: platformIconLabel.trailingAnchor, constant: 12),
            
            completedBadge.centerYAnchor.constraint(equalTo: platformNameLabel.centerYAnchor),
            completedBadge.trailingAnchor.constraint(equalTo: platformHeaderCard.trailingAnchor, constant: -20),
            
            dateLabel.topAnchor.constraint(equalTo: platformIconLabel.bottomAnchor, constant: 12),
            dateLabel.leadingAnchor.constraint(equalTo: platformHeaderCard.leadingAnchor, constant: 20),
            
            durationLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 16),
            durationLabel.leadingAnchor.constraint(equalTo: platformHeaderCard.leadingAnchor, constant: 20),
            
            timeRangeLabel.topAnchor.constraint(equalTo: durationLabel.topAnchor),
            timeRangeLabel.leadingAnchor.constraint(equalTo: platformHeaderCard.centerXAnchor, constant: 8),
            timeRangeLabel.bottomAnchor.constraint(equalTo: platformHeaderCard.bottomAnchor, constant: -20),
        ])
    }
    
    private func setupNetProfitCard() {
        contentView.addSubview(netProfitCard)
        [netProfitValue, netProfitBadge].forEach { netProfitCard.addSubview($0) }
        
        NSLayoutConstraint.activate([
            netProfitCard.topAnchor.constraint(equalTo: platformHeaderCard.bottomAnchor, constant: 12),
            netProfitCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            netProfitCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            netProfitValue.topAnchor.constraint(equalTo: netProfitCard.topAnchor, constant: 20),
            netProfitValue.leadingAnchor.constraint(equalTo: netProfitCard.leadingAnchor, constant: 20),
            
            netProfitBadge.topAnchor.constraint(equalTo: netProfitValue.bottomAnchor, constant: 6),
            netProfitBadge.leadingAnchor.constraint(equalTo: netProfitCard.leadingAnchor, constant: 20),
            netProfitBadge.bottomAnchor.constraint(equalTo: netProfitCard.bottomAnchor, constant: -20),
        ])
    }
    
    private func setupBreakdownCard() {
        contentView.addSubview(breakdownCard)
        
        func makeRow(iconName: String, title: String, valueLabel: UILabel) -> UIStackView {
            let icon = UIImageView(image: UIImage(systemName: iconName))
            icon.tintColor = GigTrackColors.textSecondary
            icon.widthAnchor.constraint(equalToConstant: 20).isActive = true
            icon.heightAnchor.constraint(equalToConstant: 20).isActive = true
            let titleL = UILabel()
            titleL.text = title
            titleL.font = UIFont.systemFont(ofSize: 14)
            titleL.textColor = GigTrackColors.textSecondary
            let spacer = UIView()
            spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
            let row = UIStackView(arrangedSubviews: [icon, titleL, spacer, valueLabel])
            row.spacing = 10
            row.alignment = .center
            return row
        }
        
        expensesValue.textColor = GigTrackColors.negative
        
        let rows = UIStackView(arrangedSubviews: [
            makeRow(iconName: "banknote", title: "GROSS INCOME", valueLabel: grossIncomeValue),
            makeDivider(),
            makeRow(iconName: "flame", title: "EXPENSES", valueLabel: expensesValue),
            makeDivider(),
            makeRow(iconName: "checkmark.circle", title: "TRIPS COMPLETED", valueLabel: tripsValue),
        ])
        rows.axis = .vertical
        rows.spacing = 12
        rows.translatesAutoresizingMaskIntoConstraints = false
        breakdownCard.addSubview(rows)
        
        NSLayoutConstraint.activate([
            breakdownCard.topAnchor.constraint(equalTo: netProfitCard.bottomAnchor, constant: 12),
            breakdownCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            breakdownCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            breakdownCard.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            rows.topAnchor.constraint(equalTo: breakdownCard.topAnchor, constant: 20),
            rows.leadingAnchor.constraint(equalTo: breakdownCard.leadingAnchor, constant: 20),
            rows.trailingAnchor.constraint(equalTo: breakdownCard.trailingAnchor, constant: -20),
            rows.bottomAnchor.constraint(equalTo: breakdownCard.bottomAnchor, constant: -20),
        ])
    }
    
    private func makeDivider() -> UIView {
        let v = UIView()
        v.backgroundColor = GigTrackColors.separator
        v.heightAnchor.constraint(equalToConstant: 1).isActive = true
        return v
    }
    
    // MARK: - Populate Data
    private func populateData() {
        platformIconLabel.text = viewModel.platformIcon
        platformNameLabel.text = viewModel.platformName
        dateLabel.text         = "📅 \(viewModel.dateFormatted)"
        
        let durationAttrs = "DURATION\n" + viewModel.duration
        durationLabel.text = durationAttrs
        durationLabel.numberOfLines = 2
        
        timeRangeLabel.text = "TIME\n\(viewModel.timeRange)"
        timeRangeLabel.numberOfLines = 2
        
        netProfitValue.text  = viewModel.netProfit
        netProfitBadge.text  = "↑ \(viewModel.earningsPerHour)"
        grossIncomeValue.text = viewModel.grossIncome
        expensesValue.text   = viewModel.expenses
        tripsValue.text      = viewModel.tripsCompleted
    }
    
    // MARK: - Static Factories
    private static func makeCard() -> UIView {
        let v = UIView()
        v.backgroundColor = GigTrackColors.cardBackground
        v.layer.cornerRadius = 16
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }
    private static func makeGreenCard() -> UIView {
        let v = UIView()
        v.backgroundColor = GigTrackColors.primary.withAlphaComponent(0.15)
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 1
        v.layer.borderColor = GigTrackColors.primary.withAlphaComponent(0.4).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }
    private static func makeTitleLabel(size: CGFloat) -> UILabel {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: size, weight: .bold)
        l.textColor = GigTrackColors.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
    private static func makeSecondaryLabel() -> UILabel {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 13)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
    private static func makeEmojiLabel(size: CGFloat) -> UILabel {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: size)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
    private static func makeBadge(text: String, color: UIColor) -> UIView {
        let v = UIView()
        v.backgroundColor = color.withAlphaComponent(0.2)
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        l.textColor = color
        l.translatesAutoresizingMaskIntoConstraints = false
        v.addSubview(l)
        NSLayoutConstraint.activate([
            l.topAnchor.constraint(equalTo: v.topAnchor, constant: 4),
            l.bottomAnchor.constraint(equalTo: v.bottomAnchor, constant: -4),
            l.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: 8),
            l.trailingAnchor.constraint(equalTo: v.trailingAnchor, constant: -8),
        ])
        return v
    }
}


