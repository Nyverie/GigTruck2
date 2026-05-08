//
//  RegisterShiftViewController.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import UIKit

class RegisterShiftViewController: UIViewController {
    
    // MARK: - ViewModel
    private let viewModel = RegisterShiftViewModel()
    
    // MARK: - Scroll
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.showsVerticalScrollIndicator = false
        sv.keyboardDismissMode = .onDrag
        return sv
    }()
    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    // MARK: - Platform Selector
    private var platformButtons: [UIButton] = []
    private let platforms: [Platform] = [.uber, .lyft, .doorDash, .rappi, .uberEats, .pedidosYa]
    
    // MARK: - Time Pickers
    private let startTimePicker = UIDatePicker()
    private let endTimePicker   = UIDatePicker()
    
    // MARK: - Text Fields
    private let ordersField     = GigTrackTextField()
    private let tipsField       = GigTrackTextField()
    private let expensesField   = GigTrackTextField()
    private let platformPayField = GigTrackTextField()
    
    // MARK: - Summary Card
    private let summaryCard: UIView = {
        let v = UIView()
        v.backgroundColor = GigTrackColors.cardBackground
        v.layer.cornerRadius = 16
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let summaryDurationLabel  = makeValueLabel()
    private let summaryTotalLabel     = makeValueLabel()
    private let summaryNetLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        l.textColor = GigTrackColors.primary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    private let summaryRateLabel = makeValueLabel()
    
    // MARK: - Save Button
    private lazy var saveButton: GigTrackButton = {
        let btn = GigTrackButton.make(title: "💾  Save Shift", style: .primary)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(saveShiftTapped), for: .touchUpInside)
        return btn
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        viewModel.delegate = self
        viewModel.recalculate()
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        view.backgroundColor = GigTrackColors.background
        title = "Register Shift"
        setupScrollView()
        setupHeader()
        setupPlatformSection()
        setupTimeSection()
        setupFieldsSection()
        setupSummaryCard()
        setupSaveButton()
        setupKeyboardHandling()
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
    
    private var lastAnchor: NSLayoutYAxisAnchor!
    private func setupHeader() {
        let subtitle = makeSubtitle("Log your latest gig to track earnings and performance.")
        contentView.addSubview(subtitle)
        NSLayoutConstraint.activate([
            subtitle.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            subtitle.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            subtitle.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
        ])
        lastAnchor = subtitle.bottomAnchor
    }
    
    private func setupPlatformSection() {
        let sectionLabel = makeSectionLabel("Platform")
        contentView.addSubview(sectionLabel)
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        for platform in platforms {
            let btn = makePlatformButton(platform: platform)
            platformButtons.append(btn)
            stackView.addArrangedSubview(btn)
        }
        
        NSLayoutConstraint.activate([
            sectionLabel.topAnchor.constraint(equalTo: lastAnchor, constant: 20),
            sectionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            stackView.topAnchor.constraint(equalTo: sectionLabel.bottomAnchor, constant: 10),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.heightAnchor.constraint(equalToConstant: 60),
        ])
        lastAnchor = stackView.bottomAnchor
        updatePlatformSelection()
    }
    
    private func makePlatformButton(platform: Platform) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(platform.displayName, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        btn.layer.cornerRadius = 10
        btn.backgroundColor = GigTrackColors.cardSecondary
        btn.setTitleColor(GigTrackColors.textSecondary, for: .normal)
        btn.tag = platforms.firstIndex(of: platform)!
        btn.addTarget(self, action: #selector(platformSelected(_:)), for: .touchUpInside)
        return btn
    }
    
    private func updatePlatformSelection() {
        for (i, btn) in platformButtons.enumerated() {
            let isSelected = platforms[i] == viewModel.selectedPlatform
            btn.backgroundColor = isSelected ? GigTrackColors.primary : GigTrackColors.cardSecondary
            btn.setTitleColor(isSelected ? .black : GigTrackColors.textSecondary, for: .normal)
        }
    }
    
    private func setupTimeSection() {
        let startLabel = makeSectionLabel("Start Time")
        let endLabel   = makeSectionLabel("End Time")
        
        [startTimePicker, endTimePicker].forEach {
            $0.datePickerMode = .time
            $0.preferredDatePickerStyle = .compact
            $0.backgroundColor = GigTrackColors.cardSecondary
            $0.tintColor = GigTrackColors.primary
            $0.overrideUserInterfaceStyle = .dark
            $0.layer.cornerRadius = 10
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        startTimePicker.date = viewModel.startTime
        endTimePicker.date   = viewModel.endTime
        startTimePicker.addTarget(self, action: #selector(startTimeChanged), for: .valueChanged)
        endTimePicker.addTarget(self, action: #selector(endTimeChanged),   for: .valueChanged)
        
        [startLabel, startTimePicker, endLabel, endTimePicker].forEach {
            contentView.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            startLabel.topAnchor.constraint(equalTo: lastAnchor, constant: 20),
            startLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            startTimePicker.topAnchor.constraint(equalTo: startLabel.bottomAnchor, constant: 8),
            startTimePicker.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            startTimePicker.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            startTimePicker.heightAnchor.constraint(equalToConstant: 48),
            
            endLabel.topAnchor.constraint(equalTo: startTimePicker.bottomAnchor, constant: 16),
            endLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            endTimePicker.topAnchor.constraint(equalTo: endLabel.bottomAnchor, constant: 8),
            endTimePicker.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            endTimePicker.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            endTimePicker.heightAnchor.constraint(equalToConstant: 48),
        ])
        lastAnchor = endTimePicker.bottomAnchor
    }
    
    private func setupFieldsSection() {
        ordersField.placeholder     = "0"
        tipsField.placeholder       = "0.00"
        expensesField.placeholder   = "0.00"
        platformPayField.placeholder = "0.00"
        
        [ordersField, tipsField, expensesField, platformPayField].forEach {
            $0.keyboardType = .decimalPad
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.addTarget(self, action: #selector(fieldChanged), for: .editingChanged)
        }
        
        let ordersLabel   = makeSectionLabel("Completed Orders")
        let tipsLabel     = makeSectionLabel("Tips Earned")
        let expensesLabel = makeSectionLabel("Expenses (Gas, Tolls)")
        let platformLabel = makeSectionLabel("Platform Payment")
        
        [ordersLabel, ordersField, tipsLabel, tipsField,
         platformLabel, platformPayField, expensesLabel, expensesField].forEach {
            contentView.addSubview($0)
        }
        
        var prevAnchor = lastAnchor!
        let items: [(UILabel, UIView)] = [
            (ordersLabel, ordersField), (tipsLabel, tipsField),
            (platformLabel, platformPayField), (expensesLabel, expensesField)
        ]
        for (label, field) in items {
            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: prevAnchor, constant: 16),
                label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
                field.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 8),
                field.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
                field.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            ])
            prevAnchor = field.bottomAnchor
        }
        lastAnchor = prevAnchor
    }
    
    private func setupSummaryCard() {
        contentView.addSubview(summaryCard)
        
        let sectionTitleLabel = makeSectionLabel("SHIFT SUMMARY")
        sectionTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let durationTitle = makeSmallLabel("Duration")
        let totalTitle    = makeSmallLabel("Total Gross")
        let netTitle      = makeSmallLabel("Net Profit")
        let rateTitle     = makeSmallLabel("Hourly Rate")
        
        [sectionTitleLabel, durationTitle, summaryDurationLabel,
         totalTitle, summaryTotalLabel,
         netTitle, summaryNetLabel,
         rateTitle, summaryRateLabel].forEach { summaryCard.addSubview($0) }
        
        NSLayoutConstraint.activate([
            summaryCard.topAnchor.constraint(equalTo: lastAnchor, constant: 20),
            summaryCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            summaryCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            sectionTitleLabel.topAnchor.constraint(equalTo: summaryCard.topAnchor, constant: 16),
            sectionTitleLabel.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            
            // Row 1: Duration | Total Gross
            durationTitle.topAnchor.constraint(equalTo: sectionTitleLabel.bottomAnchor, constant: 12),
            durationTitle.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            
            summaryDurationLabel.topAnchor.constraint(equalTo: durationTitle.bottomAnchor, constant: 4),
            summaryDurationLabel.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            
            totalTitle.topAnchor.constraint(equalTo: durationTitle.topAnchor),
            totalTitle.leadingAnchor.constraint(equalTo: summaryCard.centerXAnchor, constant: 8),
            
            summaryTotalLabel.topAnchor.constraint(equalTo: totalTitle.bottomAnchor, constant: 4),
            summaryTotalLabel.leadingAnchor.constraint(equalTo: summaryCard.centerXAnchor, constant: 8),
            
            // Row 2: Net Profit | Rate
            netTitle.topAnchor.constraint(equalTo: summaryDurationLabel.bottomAnchor, constant: 12),
            netTitle.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            
            summaryNetLabel.topAnchor.constraint(equalTo: netTitle.bottomAnchor, constant: 4),
            summaryNetLabel.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            
            rateTitle.topAnchor.constraint(equalTo: netTitle.topAnchor),
            rateTitle.leadingAnchor.constraint(equalTo: summaryCard.centerXAnchor, constant: 8),
            
            summaryRateLabel.topAnchor.constraint(equalTo: rateTitle.bottomAnchor, constant: 4),
            summaryRateLabel.leadingAnchor.constraint(equalTo: summaryCard.centerXAnchor, constant: 8),
            summaryRateLabel.bottomAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: -16),
        ])
        
        lastAnchor = summaryCard.bottomAnchor
    }
    
    private func setupSaveButton() {
        contentView.addSubview(saveButton)
        NSLayoutConstraint.activate([
            saveButton.topAnchor.constraint(equalTo: lastAnchor, constant: 20),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
        ])
    }
    
    // MARK: - Keyboard
    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(
            self, selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification, object: nil
        )
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            scrollView.contentInset.bottom = keyboardSize.height + 20
        }
    }
    @objc private func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
    }
    
    // MARK: - Actions
    
    @objc private func platformSelected(_ sender: UIButton) {
        viewModel.selectedPlatform = platforms[sender.tag]
        updatePlatformSelection()
    }
    
    @objc private func startTimeChanged() {
        viewModel.startTime = startTimePicker.date
        viewModel.recalculate()
    }
    
    @objc private func endTimeChanged() {
        viewModel.endTime = endTimePicker.date
        viewModel.recalculate()
    }
    
    @objc private func fieldChanged() {
        viewModel.completedOrders = Int(ordersField.text ?? "0") ?? 0
        viewModel.tipsEarned      = Double(tipsField.text ?? "0") ?? 0
        viewModel.expenses        = Double(expensesField.text ?? "0") ?? 0
        viewModel.platformPayment = Double(platformPayField.text ?? "0") ?? 0
        viewModel.recalculate()
    }
    
    @objc private func saveShiftTapped() {
        view.endEditing(true)
        viewModel.saveShift()
    }
    
    // MARK: - Update UI
    private func updateSummaryUI() {
        summaryDurationLabel.text = viewModel.duration
        summaryTotalLabel.text    = viewModel.grossIncomeFormatted
        summaryNetLabel.text      = viewModel.netProfitFormatted
        summaryRateLabel.text     = viewModel.earningsPerHourFormatted
    }
    
    // MARK: - Factory Helpers
    private static func makeValueLabel() -> UILabel {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        l.textColor = GigTrackColors.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
    
    private func makeSectionLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
    
    private func makeSmallLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: 11)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
    
    private func makeSubtitle(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: 13)
        l.textColor = GigTrackColors.textSecondary
        l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }
}

// MARK: - RegisterShiftViewModelDelegate

extension RegisterShiftViewController: RegisterShiftViewModelDelegate {
    
    func didUpdateCalculations() {
        DispatchQueue.main.async { [weak self] in
            self?.updateSummaryUI()
        }
    }
    
    func didSaveShift() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Mostrar alerta de éxito
            let alert = UIAlertController(
                title: "✅ Turno Guardado",
                message: "Tu turno fue registrado exitosamente.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.viewModel.resetForm()
                self.resetFormUI()
                self.tabBarController?.selectedIndex = 0 // Volver al dashboard
            })
            self.present(alert, animated: true)
        }
    }
    
    func didFailValidation(message: String) {
        DispatchQueue.main.async { [weak self] in
            let alert = UIAlertController(title: "⚠️ Error", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self?.present(alert, animated: true)
        }
    }
    
    private func resetFormUI() {
        ordersField.text     = ""
        tipsField.text       = ""
        expensesField.text   = ""
        platformPayField.text = ""
        startTimePicker.date = viewModel.startTime
        endTimePicker.date   = viewModel.endTime
        updatePlatformSelection()
        updateSummaryUI()
    }
}

