//
//  MainTabBarController.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//

import UIKit

class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        setupTabs()
    }
    
    private func setupAppearance() {
        // Estilo oscuro de la tab bar
        tabBar.barTintColor   = GigTrackColors.cardBackground
        tabBar.tintColor      = GigTrackColors.primary
        tabBar.unselectedItemTintColor = GigTrackColors.textSecondary
        tabBar.isTranslucent  = false
        
        // Línea superior verde
        tabBar.layer.borderColor = GigTrackColors.separator.cgColor
        tabBar.layer.borderWidth = 0.5
        
        // Appearance moderno (iOS 15+)
        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = GigTrackColors.cardBackground
            tabBar.standardAppearance   = appearance
            tabBar.scrollEdgeAppearance = appearance
        }
    }
    
    private func setupTabs() {
        // Tab 1: Dashboard
        let dashboardVC = DashboardViewController()
        let dashboardNav = UINavigationController(rootViewController: dashboardVC)
        dashboardNav.tabBarItem = UITabBarItem(
            title: "Dashboard",
            image: UIImage(systemName: "square.grid.2x2"),
            selectedImage: UIImage(systemName: "square.grid.2x2.fill")
        )
        
        // Tab 2: History
        let historyVC = HistoryViewController()
        let historyNav = UINavigationController(rootViewController: historyVC)
        historyNav.tabBarItem = UITabBarItem(
            title: "History",
            image: UIImage(systemName: "clock.arrow.circlepath"),
            selectedImage: UIImage(systemName: "clock.arrow.circlepath")
        )
        
        // Tab 3: New Shift (botón +)
        let registerVC = RegisterShiftViewController()
        let registerNav = UINavigationController(rootViewController: registerVC)
        registerNav.tabBarItem = UITabBarItem(
            title: "New Shift",
            image: UIImage(systemName: "plus.circle"),
            selectedImage: UIImage(systemName: "plus.circle.fill")
        )
        
        // Tab 4: Profile (básico)
        let profileVC = ProfileViewController()
        let profileNav = UINavigationController(rootViewController: profileVC)
        profileNav.tabBarItem = UITabBarItem(
            title: "Profile",
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )
        
        // Aplicar apariencia oscura a todos los navControllers
        [dashboardNav, historyNav, registerNav, profileNav].forEach {
            $0.navigationBar.barTintColor = GigTrackColors.background
            $0.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
            $0.navigationBar.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
            $0.navigationBar.tintColor = GigTrackColors.primary
            if #available(iOS 15.0, *) {
                let navAppearance = UINavigationBarAppearance()
                navAppearance.configureWithOpaqueBackground()
                navAppearance.backgroundColor = GigTrackColors.background
                navAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
                $0.navigationBar.standardAppearance   = navAppearance
                $0.navigationBar.scrollEdgeAppearance = navAppearance
            }
        }
        
        viewControllers = [dashboardNav, historyNav, registerNav, profileNav]
    }
}

// MARK: - ProfileViewController (básico)

class ProfileViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = GigTrackColors.background
        title = "Profile"
        setupUI()
    }
    
    private func setupUI() {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        let avatar = UIView()
        avatar.backgroundColor = GigTrackColors.cardBackground
        avatar.layer.cornerRadius = 50
        avatar.widthAnchor.constraint(equalToConstant: 100).isActive = true
        avatar.heightAnchor.constraint(equalToConstant: 100).isActive = true
        
        let iconImg = UIImageView(image: UIImage(systemName: "person.circle.fill"))
        iconImg.tintColor = GigTrackColors.primary
        iconImg.translatesAutoresizingMaskIntoConstraints = false
        avatar.addSubview(iconImg)
        NSLayoutConstraint.activate([
            iconImg.centerXAnchor.constraint(equalTo: avatar.centerXAnchor),
            iconImg.centerYAnchor.constraint(equalTo: avatar.centerYAnchor),
            iconImg.widthAnchor.constraint(equalToConstant: 60),
            iconImg.heightAnchor.constraint(equalToConstant: 60),
        ])
        
        let nameLabel = UILabel()
        nameLabel.text = "Repartidor GigTrack"
        nameLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        nameLabel.textColor = GigTrackColors.textPrimary
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Modo Independiente 🚀"
        subtitleLabel.font = UIFont.systemFont(ofSize: 14)
        subtitleLabel.textColor = GigTrackColors.textSecondary
        
        // Botón limpiar datos (para pruebas)
        let clearBtn = GigTrackButton.make(title: "🗑️ Limpiar Datos (Dev)", style: .outlined)
        clearBtn.translatesAutoresizingMaskIntoConstraints = false
        clearBtn.addTarget(self, action: #selector(clearData), for: .touchUpInside)
        
        [avatar, nameLabel, subtitleLabel, clearBtn].forEach { stackView.addArrangedSubview($0) }
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            clearBtn.widthAnchor.constraint(equalToConstant: 260),
        ])
    }
    
    @objc private func clearData() {
        let alert = UIAlertController(
            title: "⚠️ Limpiar Datos",
            message: "¿Eliminar todos los turnos guardados? Esta acción no se puede deshacer.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alert.addAction(UIAlertAction(title: "Eliminar Todo", style: .destructive) { _ in
            ShiftPersistenceService.shared.clearAllData()
        })
        present(alert, animated: true)
    }
}

