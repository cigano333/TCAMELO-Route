//
//  DrivePacing.swift
//  TCAMELO Route (modification de StikDebug, AGPL-3.0)
//

import Foundation

/// Calcule le temps à attendre entre deux points pour imiter une vraie conduite.
enum DrivePacing {
    /// Vitesse choisie en km/h. 0 = suivre les limites de la route.
    static let speedKey = "drive.customSpeedKmh"
    static let variationKey = "drive.naturalVariation"

    static var customSpeedKmh: Double {
        UserDefaults.standard.double(forKey: speedKey)
    }

    static var usesVariation: Bool {
        UserDefaults.standard.object(forKey: variationKey) as? Bool ?? true
    }

    static func delay(
        baseDelay: TimeInterval,
        stepDistance: Double,
        travelled: Double,
        total: Double,
        elapsed: TimeInterval,
        customSpeedKmh: Double,
        variation: Bool
    ) -> TimeInterval {
        guard stepDistance > 0, baseDelay > 0 else { return baseDelay }
        var speed = customSpeedKmh > 0 ? customSpeedKmh / 3.6 : stepDistance / baseDelay
        if variation {
            // Petites oscillations lentes : environ 7 % au maximum.
            speed *= 1 + 0.045 * sin(elapsed * 2 * .pi / 53) + 0.025 * sin(elapsed * 2 * .pi / 19 + 1)
            // Accélération au départ et freinage à l'arrivée.
            // Distance réaliste : v² / 2a avec a = 1,3 m/s², donc courte en ville.
            let ramp = min(speed * speed / 2.6, total / 4)
            if ramp > 0 {
                let edge = max(0, min(travelled, total - travelled))
                speed = max(min(speed, 2), speed * min(1, (edge / ramp).squareRoot()))
            }
        }
        return stepDistance / max(speed, 0.5)
    }
}
