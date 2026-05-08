//
//  DashboardViewController.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import UIKit

class DashboardViewController: UIViewController {
    
    // MARK: - ViewModel
    private let viewModel = DashboardViewModel()
    
    // MARK: - UI: Header de ganancias
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.showsVerticalScrollIndicator = false
        return sv
    }()
    
    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    // Header card verde
    private let earningsCard: UIView = {
        let v = UIView()
        v.backgroundColor = GigTrackColors.cardBackground
        v.layer.cornerRadius = 20
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let earningsTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "TODAY'S EARNINGS"
        l.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let earningsValueLabel: UILabel = {
        let l = UILabel()
        l.text = "$0.00"
        l.font = UIFont.systemFont(ofSize: 40, weight: .bold)
        l.textColor = GigTrackColors.primary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let currencyLabel: UILabel = {
        let l = UILabel()
        l.text = "USD"
        l.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let activeShiftBadge: UIView = {
        let v = UIView()
        v.backgroundColor = GigTrackColors.primary
        v.layer.cornerRadius = 10
        v.translatesAutoresizingMaskIntoConstraints = false
        v.isHidden = true
        return v
    }()
    
    private let activeShiftLabel: UILabel = {
        let l = UILabel()
        l.text = "Active Shift"
        l.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        l.textColor = .black
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let netProfitLabel: UILabel = {
        let l = UILabel()
        l.text = "Net Profit"
        l.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let netProfitValueLabel: UILabel = {
        let l = UILabel()
        l.text = "$0.00"
        l.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        l.textColor = GigTrackColors.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let expensesLabel: UILabel = {
        let l = UILabel()
        l.text = "Expenses"
        l.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let expensesValueLabel: UILabel = {
        let l = UILabel()
        l.text = "-$0.00"
        l.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        l.textColor = GigTrackColors.negative
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    // Botón Start Shift
    private lazy var startShiftButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.backgroundColor = GigTrackColors.primary
        btn.setTitle("Start Shift", for: .normal)
        btn.setTitleColor(.black, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        btn.layer.cornerRadius = 16
        
        // Ícono de play
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .bold)
        let icon = UIImage(systemName: "play.circle.fill", withConfiguration: config)
        btn.setImage(icon, for: .normal)
        btn.tintColor = .black
        btn.imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 0)
        
        btn.addTarget(self, action: #selector(startShiftTapped), for: .touchUpInside)
        return btn
    }()
    
    // Stat Cards
    private let hoursCard       = StatCardView()
    private let ordersCard      = StatCardView()
    private let earningsPerHrCard = StatCardView()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        viewModel.delegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadDashboardData() // Recargar al volver a la pantalla
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        view.backgroundColor = GigTrackColors.background
        setupNavigationBar()
        setupScrollView()
        setupEarningsCard()
        setupStartShiftButton()
        setupStatCards()
    }
    
    private func setupNavigationBar() {
        // Logo + título
        let titleLabel = UILabel()
        titleLabel.text = "GigTrack"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = GigTrackColors.textPrimary
        
        let iconView = UIImageView(image: UIImage(systemName: "bolt.circle.fill"))
        iconView.tintColor = GigTrackColors.primary
        iconView.frame = CGRect(x: 0, y: 0, width: 28, height: 28)
        
        let titleStack = UIStackView(arrangedSubviews: [iconView, titleLabel])
        titleStack.spacing = 8
        titleStack.alignment = .center
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: titleStack)
        
        // Campana
        let bellBtn = UIBarButtonItem(
            image: UIImage(systemName: "bell"),
            style: .plain,
            target: self,
            action: #selector(bellTapped)
        )
        bellBtn.tintColor = GigTrackColors.textSecondary
        navigationItem.rightBarButtonItem = bellBtn
        
        navigationController?.navigationBar.barTintColor = GigTrackColors.background
        navigationController?.navigationBar.isTranslucent = false
    }
    
    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func setupEarningsCard() {
        contentView.addSubview(earningsCard)
        
        [earningsTitleLabel, earningsValueLabel, currencyLabel,
         activeShiftBadge, netProfitLabel, netProfitValueLabel,
         expensesLabel, expensesValueLabel].forEach { earningsCard.addSubview($0) }
        
        activeShiftBadge.addSubview(activeShiftLabel)
        
        NSLayoutConstraint.activate([
            earningsCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            earningsCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            earningsCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            earningsTitleLabel.topAnchor.constraint(equalTo: earningsCard.topAnchor, constant: 20),
            earningsTitleLabel.leadingAnchor.constraint(equalTo: earningsCard.leadingAnchor, constant: 20),
            
            activeShiftBadge.centerYAnchor.constraint(equalTo: earningsTitleLabel.centerYAnchor),
            activeShiftBadge.trailingAnchor.constraint(equalTo: earningsCard.trailingAnchor, constant: -20),
            activeShiftLabel.topAnchor.constraint(equalTo: activeShiftBadge.topAnchor, constant: 4),
            activeShiftLabel.bottomAnchor.constraint(equalTo: activeShiftBadge.bottomAnchor, constant: -4),
            activeShiftLabel.leadingAnchor.constraint(equalTo: activeShiftBadge.leadingAnchor, constant: 10),
            activeShiftLabel.trailingAnchor.constraint(equalTo: activeShiftBadge.trailingAnchor, constant: -10),
            
            earningsValueLabel.topAnchor.constraint(equalTo: earningsTitleLabel.bottomAnchor, constant: 8),
            earningsValueLabel.leadingAnchor.constraint(equalTo: earningsCard.leadingAnchor, constant: 20),
            
            currencyLabel.bottomAnchor.constraint(equalTo: earningsValueLabel.bottomAnchor, constant: -6),
            currencyLabel.leadingAnchor.constraint(equalTo: earningsValueLabel.trailingAnchor, constant: 8),
            
            netProfitLabel.topAnchor.constraint(equalTo: earningsValueLabel.bottomAnchor, constant: 16),
            netProfitLabel.leadingAnchor.constraint(equalTo: earningsCard.leadingAnchor, constant: 20),
            
            netProfitValueLabel.topAnchor.constraint(equalTo: netProfitLabel.bottomAnchor, constant: 4),
            netProfitValueLabel.leadingAnchor.constraint(equalTo: earningsCard.leadingAnchor, constant: 20),
            
            expensesLabel.topAnchor.constraint(equalTo: earningsValueLabel.bottomAnchor, constant: 16),
            expensesLabel.leadingAnchor.constraint(equalTo: earningsCard.centerXAnchor, constant: 8),
            
            expensesValueLabel.topAnchor.constraint(equalTo: expensesLabel.bottomAnchor, constant: 4),
            expensesValueLabel.leadingAnchor.constraint(equalTo: earningsCard.centerXAnchor, constant: 8),
            expensesValueLabel.bottomAnchor.constraint(equalTo: earningsCard.bottomAnchor, constant: -20),
        ])
    }
    
    private func setupStartShiftButton() {
        contentView.addSubview(startShiftButton)
        NSLayoutConstraint.activate([
            startShiftButton.topAnchor.constraint(equalTo: earningsCard.bottomAnchor, constant: 16),
            startShiftButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            startShiftButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            startShiftButton.heightAnchor.constraint(equalToConstant: 58),
        ])
    }
    
    private func setupStatCards() {
        hoursCard.configure(
            title: "Hours Worked",
            value: "0h 0m",
            subtitle: "↑ +0 hrs vs yesterday",
            icon: "clock"
        )
        ordersCard.configure(
            title: "Completed Orders",
            value: "0",
            subtitle: "0 pending",
            icon: "bag"
        )
        earningsPerHrCard.configure(
            title: "Avg Earnings / Hr",
            value: "$0.00 /hr",
            subtitle: "📍 High demand area",
            icon: "dollarsign.circle"
        )
        
        [hoursCard, ordersCard, earningsPerHrCard].forEach {
            contentView.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            hoursCard.topAnchor.constraint(equalTo: startShiftButton.bottomAnchor, constant: 16),
            hoursCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            hoursCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            ordersCard.topAnchor.constraint(equalTo: hoursCard.bottomAnchor, constant: 12),
            ordersCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            ordersCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            earningsPerHrCard.topAnchor.constraint(equalTo: ordersCard.bottomAnchor, constant: 12),
            earningsPerHrCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            earningsPerHrCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            earningsPerHrCard.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
        ])
    }
    
    // MARK: - Actions
    
    @objc private func startShiftTapped() {
        // Navegar directamente a la tab de New Shift
        tabBarController?.selectedIndex = 2
    }
    
    @objc private func bellTapped() {
        // Futuro: notificaciones
    }
    
    // MARK: - Update UI from ViewModel
    
    private func updateUI() {
        earningsValueLabel.text  = viewModel.totalEarningsFormatted
        netProfitValueLabel.text = viewModel.netProfitFormatted
        expensesValueLabel.text  = viewModel.expensesFormatted
        
        hoursCard.configure(
            title: "Hours Worked",
            value: viewModel.hoursWorkedFormatted,
            subtitle: "↑ +1.2 hrs vs yesterday",
            icon: "clock"
        )
        ordersCard.configure(
            title: "Completed Orders",
            value: "\(viewModel.completedOrders) deliveries",
            subtitle: "2 pending",
            icon: "bag"
        )
        earningsPerHrCard.configure(
            title: "Avg Earnings / Hr",
            value: viewModel.earningsPerHourFormatted,
            subtitle: "📍 High demand area",
            icon: "dollarsign.circle"
        )
    }
}

// MARK: - DashboardViewModelDelegate
extension DashboardViewController: DashboardViewModelDelegate {
    func didUpdateDashboard() {
        DispatchQueue.main.async { [weak self] in
            self?.updateUI()
        }
    }
}


