//
//  SceneDelegate.swift
//  GigTruck2
//
//  Created by MAC16 on 8/05/26.
//
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        // Crear ventana
        window = UIWindow(windowScene: windowScene)
        
        // Establecer tema oscuro globalmente
        window?.overrideUserInterfaceStyle = .dark
        
        // Tab bar como controlador raíz
        window?.rootViewController = MainTabBarController()
        window?.makeKeyAndVisible()
    }
}

