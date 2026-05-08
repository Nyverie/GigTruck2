//
//  ShiftCell.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import UIKit

class ShiftCell: UITableViewCell {
    
    static let identifier = "ShiftCell"
    
    // MARK: - UI Elements
    private let containerView: UIView = {
        let v = UIView()
        v.backgroundColor = GigTrackColors.cardBackground
        v.layer.cornerRadius = 14
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let platformIcon: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 24)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let platformNameLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        l.textColor = GigTrackColors.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let dateLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 12)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let timeLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 12)
        l.textColor = GigTrackColors.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let earningsLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        l.textColor = GigTrackColors.primary
        l.textAlignment = .right
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let durationLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 12)
        l.textColor = GigTrackColors.textSecondary
        l.textAlignment = .right
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    // MARK: - Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        [platformIcon, platformNameLabel, dateLabel, timeLabel,
         earningsLabel, durationLabel].forEach { containerView.addSubview($0) }
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            
            platformIcon.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            platformIcon.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            platformIcon.widthAnchor.constraint(equalToConstant: 36),
            
            platformNameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 14),
            platformNameLabel.leadingAnchor.constraint(equalTo: platformIcon.trailingAnchor, constant: 12),
            
            dateLabel.topAnchor.constraint(equalTo: platformNameLabel.bottomAnchor, constant: 4),
            dateLabel.leadingAnchor.constraint(equalTo: platformIcon.trailingAnchor, constant: 12),
            dateLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -14),
            
            timeLabel.topAnchor.constraint(equalTo: dateLabel.topAnchor),
            timeLabel.leadingAnchor.constraint(equalTo: dateLabel.trailingAnchor, constant: 6),
            
            earningsLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 14),
            earningsLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            durationLabel.topAnchor.constraint(equalTo: earningsLabel.bottomAnchor, constant: 4),
            durationLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
        ])
    }
    
    // MARK: - Configure
    func configure(with shift: Shift) {
        platformIcon.text       = shift.platform.icon
        platformNameLabel.text  = shift.platform.displayName
        dateLabel.text          = shift.dateFormatted
        timeLabel.text          = "• \(shift.startTimeFormatted) - \(shift.endTimeFormatted)"
        earningsLabel.text      = String(format: "$%.2f", shift.netProfit)
        durationLabel.text      = shift.durationFormatted
    }
}

