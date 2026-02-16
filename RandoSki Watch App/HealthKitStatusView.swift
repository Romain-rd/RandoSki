//
//  HealthKitStatusView.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import SwiftUI
import HealthKit

struct HealthKitStatusView: View {
    let healthKitManager: HealthKitManager
    
    var body: some View {
        List {
            Section("HealthKit") {
                HStack {
                    Image(systemName: healthKitManager.isAuthorized ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(healthKitManager.isAuthorized ? .green : .red)
                    Text("Autorisé")
                    Spacer()
                    Text(healthKitManager.isAuthorized ? "Oui" : "Non")
                        .foregroundStyle(.secondary)
                }
                
                HStack {
                    Image(systemName: HKHealthStore.isHealthDataAvailable() ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(HKHealthStore.isHealthDataAvailable() ? .green : .red)
                    Text("Disponible")
                    Spacer()
                    Text(HKHealthStore.isHealthDataAvailable() ? "Oui" : "Non")
                        .foregroundStyle(.secondary)
                }
            }
            
            Section("Fréquence cardiaque") {
                HStack {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.red)
                    Text("FC actuelle")
                    Spacer()
                    if healthKitManager.heartRate > 0 {
                        Text("\(Int(healthKitManager.heartRate)) bpm")
                            .foregroundStyle(.red)
                            .fontWeight(.bold)
                            .contentTransition(.numericText())
                    } else {
                        Text("--")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Section("Informations") {
                VStack(alignment: .leading, spacing: 4) {
                    Text("⚠️ Test sur appareil réel")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                    Text("HealthKit ne fonctionne pas dans le simulateur. Testez sur une vraie Apple Watch.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("État HealthKit")
    }
}

#Preview {
    NavigationStack {
        HealthKitStatusView(healthKitManager: HealthKitManager())
    }
}
