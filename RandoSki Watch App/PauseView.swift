//
//  PauseView.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import SwiftUI

struct PauseView: View {
    @State private var isPaused = true
    
    let duration: TimeInterval
    let distance: Double
    let elevationGain: Double
    let averageHeartRate: Int
    
    var onResume: () -> Void
    var onEnd: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Label pause avec animation
            Text("⏸ EN PAUSE")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.orange)
                .textCase(.uppercase)
                .kerning(3)
                .opacity(isPaused ? 1 : 0.3)
                .padding(.top, 12)
            
            Spacer()
            
            // Temps écoulé
            Text(formatDuration(duration))
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(.white)
                .kerning(2)
                .monospacedDigit()
            
            Spacer()
            
            // Stats intermédiaires
            VStack(spacing: 6) {
                pauseStatRow(label: "Distance", value: String(format: "%.1f km", distance))
                pauseStatRow(label: "Dénivelé +", value: "\(Int(elevationGain)) m")
                
                HStack {
                    Text("FC moy.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(averageHeartRate) bpm")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.red)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(white: 0.11))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            Spacer()
            
            // Boutons
            HStack(spacing: 12) {
                Button(action: onEnd) {
                    Text("Terminer")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(.red)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(.plain)
                
                Button(action: onResume) {
                    Text("Reprendre")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(.green)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 14)
        .onAppear {
            // Animation clignotante
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                isPaused.toggle()
            }
        }
    }
    
    private func pauseStatRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(white: 0.11))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d:%02d", hours, minutes, secs)
    }
}

#Preview {
    PauseView(
        duration: 2538,
        distance: 4.2,
        elevationGain: 687,
        averageHeartRate: 138,
        onResume: {},
        onEnd: {}
    )
}
