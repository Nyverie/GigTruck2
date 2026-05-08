//
//  HistoryViewController.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import UIKit

class HistoryViewController: UIViewController {
    
    // MARK: - ViewModel
    private let viewModel = HistoryViewModel()
    
    // MARK: - UI Elements
    private let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .grouped)
        tv.backgroundColor = GigTrackColors.background
        tv.separatorStyle = .none
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let filterScrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsHorizontalScrollIndicator = false
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let filterStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.spacing = 8
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    // Encabezado con resumen semanal
    private lazy var headerView: WeeklySummaryHeaderView = {
        let v = WeeklySummaryHeaderView()
        v.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: 280)
        return v
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        viewModel.delegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadData()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = GigTrackColors.background
        title = "Weekly History"
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]
        
        setupFilterBar()
        setupTableView()
    }
    
    private func setupFilterBar() {
        view.addSubview(filterScrollView)
        filterScrollView.addSubview(filterStackView)
        
        NSLayoutConstraint.activate([
            filterScrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            filterScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            filterScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            filterScrollView.heightAnchor.constraint(equalToConstant: 44),
            
            filterStackView.topAnchor.constraint(equalTo: filterScrollView.topAnchor),
            filterStackView.leadingAnchor.constraint(equalTo: filterScrollView.leadingAnchor, constant: 16),
            filterStackView.trailingAnchor.constraint(equalTo: filterScrollView.trailingAnchor, constant: -16),
            filterStackView.heightAnchor.constraint(equalTo: filterScrollView.heightAnchor),
        ])
        
        // Botón "All Platforms"
        addFilterButton(title: "All Platforms", platform: nil)
    }
    
    private func addFilterButton(title: String, platform: Platform?) {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        btn.layer.cornerRadius = 16
        btn.contentEdgeInsets = UIEdgeInsets(top: 6, left: 14, bottom: 6, right: 14)
        
        let isSelected = viewModel.selectedFilter == platform
        btn.backgroundColor = isSelected ? GigTrackColors.primary : GigTrackColors.cardBackground
        btn.setTitleColor(isSelected ? .black : GigTrackColors.textPrimary, for: .normal)
        
        btn.tag = platform == nil ? -1 : Platform.allCases.firstIndex(of: platform!)!
        btn.addTarget(self, action: #selector(filterTapped(_:)), for: .touchUpInside)
        
        filterStackView.addArrangedSubview(btn)
    }
    
    private func setupTableView() {
        view.addSubview(tableView)
        tableView.tableHeaderView = headerView
        tableView.register(ShiftCell.self, forCellReuseIdentifier: ShiftCell.identifier)
        tableView.delegate   = self
        tableView.dataSource = self
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: filterScrollView.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
    }
    
    private func refreshFilterButtons() {
        filterStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        addFilterButton(title: "All Platforms", platform: nil)
        for platform in viewModel.availablePlatforms {
            addFilterButton(title: platform.displayName, platform: platform)
        }
    }
    
    // MARK: - Actions
    
    @objc private func filterTapped(_ sender: UIButton) {
        if sender.tag == -1 {
            viewModel.applyFilter(platform: nil)
        } else if sender.tag < Platform.allCases.count {
            viewModel.applyFilter(platform: Platform.allCases[sender.tag])
        }
        refreshFilterButtons()
    }
}

// MARK: - UITableViewDataSource

extension HistoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.filteredShifts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ShiftCell.identifier,
            for: indexPath
        ) as! ShiftCell
        
        if let shift = viewModel.shift(at: indexPath.row) {
            cell.configure(with: shift)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            viewModel.deleteShift(at: indexPath.row)
        }
    }
}

// MARK: - UITableViewDelegate

extension HistoryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let shift = viewModel.shift(at: indexPath.row) else { return }
        let detailVM = ShiftDetailViewModel(shift: shift)
        let detailVC = ShiftDetailViewController(viewModel: detailVM)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - HistoryViewModelDelegate

extension HistoryViewController: HistoryViewModelDelegate {
    func didUpdateHistory() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.headerView.configure(with: self.viewModel.weeklySummary)
            self.tableView.reloadData()
            self.refreshFilterButtons()
        }
    }
}

