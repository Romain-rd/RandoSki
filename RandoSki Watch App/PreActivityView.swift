//
//  PreActivityView.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import SwiftUI

struct PreActivityView: View {
    @State private var isGPSReady = true
    @State private var showHealthKitStatus = false
    let healthKitManager: HealthKitManager
    let locationManager: LocationManager
    var onStart: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Statut HealthKit
                HStack {
                    Spacer()

                    NavigationLink {
                        HealthKitStatusView(healthKitManager: healthKitManager)
                    } label: {
                        Image(systemName: healthKitManager.isAuthorized ? "heart.fill" : "heart.slash")
                            .foregroundStyle(healthKitManager.isAuthorized ? .red : .secondary)
                            .font(.system(size: 14))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 12)
                
                Spacer()
                
                // Centre - Type d'activité
                VStack(spacing: 8) {
                    // Logo
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                    
                    Text("Ski de Rando")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                    
                    // Statut GPS - PLUS VISIBLE
                    HStack(spacing: 6) {
                        Circle()
                            .fill(locationManager.isAuthorized ? .green : .orange)
                            .frame(width: 10, height: 10)
                        
                        Text(locationManager.isAuthorized ? "GPS Prêt" : "Attente GPS")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(locationManager.isAuthorized ? .green : .orange)
                    }
                    .opacity(isGPSReady ? 1 : 0.3)
                    
                    // Précision GPS (si disponible)
                    if locationManager.isAuthorized && locationManager.currentLocation != nil {
                        Text("±\(Int(locationManager.horizontalAccuracy))m")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Bouton démarrer - PLUS GROS
                Button(action: onStart) {
                    Text("Démarrer")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(.green)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                }
                .buttonStyle(.plain)
                // Toujours actif sur simulateur, vérifie HealthKit et GPS sur device réel
                #if targetEnvironment(simulator)
                .disabled(false)
                .opacity(1)
                #else
                .disabled(!healthKitManager.isAuthorized || !locationManager.isAuthorized)
                .opacity((healthKitManager.isAuthorized && locationManager.isAuthorized) ? 1 : 0.5)
                #endif
            }
            .padding()
            .onAppear {
                // Animation du signal GPS
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    isGPSReady.toggle()
                }
            }
        }
    }
}

#Preview {
    PreActivityView(
        healthKitManager: HealthKitManager(),
        locationManager: LocationManager(),
        onStart: {}
    )
}
