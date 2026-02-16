//
//  HeartRateZoneView.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//
//  Vue bonus : Affichage des zones de fréquence cardiaque

import SwiftUI

enum HeartRateZone {
    case recovery   // < 60% FC max
    case aerobic    // 60-70%
    case tempo      // 70-80%
    case threshold  // 80-90%
    case maximum    // 90-100%
    
    var color: Color {
        switch self {
        case .recovery: return .blue
        case .aerobic: return .green
        case .tempo: return .yellow
        case .threshold: return .orange
        case .maximum: return .red
        }
    }
    
    var name: String {
        switch self {
        case .recovery: return "Récupération"
        case .aerobic: return "Aérobie"
        case .tempo: return "Tempo"
        case .threshold: return "Seuil"
        case .maximum: return "Maximum"
        }
    }
    
    static func zone(for heartRate: Int, maxHeartRate: Int = 190) -> HeartRateZone {
        let percentage = Double(heartRate) / Double(maxHeartRate)
        
        switch percentage {
        case 0..<0.6: return .recovery
        case 0.6..<0.7: return .aerobic
        case 0.7..<0.8: return .tempo
        case 0.8..<0.9: return .threshold
        default: return .maximum
        }
    }
}

struct HeartRateZoneView: View {
    let heartRate: Int
    let maxHeartRate: Int = 190 // Peut être calculé : 220 - âge
    
    var currentZone: HeartRateZone {
        HeartRateZone.zone(for: heartRate, maxHeartRate: maxHeartRate)
    }
    
    var heartRatePercentage: Double {
        Double(heartRate) / Double(maxHeartRate)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Titre
            Text("ZONES FC")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .kerning(2)
            
            // FC actuelle avec zone
            VStack(spacing: 4) {
                Text("\(heartRate)")
                    .font(.system(size: 56, weight: .heavy))
                    .foregroundStyle(currentZone.color)
                    .contentTransition(.numericText())
                
                Text(currentZone.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(currentZone.color)
                    .textCase(.uppercase)
            }
            
            // Barre de progression par zones
            VStack(spacing: 4) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Fond avec les 5 zones
                        HStack(spacing: 1) {
                            Rectangle()
                                .fill(HeartRateZone.recovery.color.opacity(0.3))
                                .frame(width: geometry.size.width * 0.2)
                            Rectangle()
                                .fill(HeartRateZone.aerobic.color.opacity(0.3))
                                .frame(width: geometry.size.width * 0.2)
                            Rectangle()
                                .fill(HeartRateZone.tempo.color.opacity(0.3))
                                .frame(width: geometry.size.width * 0.2)
                            Rectangle()
                                .fill(HeartRateZone.threshold.color.opacity(0.3))
                                .frame(width: geometry.size.width * 0.2)
                            Rectangle()
                                .fill(HeartRateZone.maximum.color.opacity(0.3))
                                .frame(width: geometry.size.width * 0.2)
                        }
                        
                        // Indicateur de position actuelle
                        Circle()
                            .fill(currentZone.color)
                            .frame(width: 12, height: 12)
                            .offset(x: geometry.size.width * heartRatePercentage - 6)
                            .shadow(color: currentZone.color, radius: 4)
                    }
                }
                .frame(height: 8)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                
                // Légende min/max
                HStack {
                    Text("0")
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(maxHeartRate)")
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                }
            }
            
            // Détails des zones
            VStack(spacing: 6) {
                zoneRow(zone: .recovery, range: "0-\(Int(Double(maxHeartRate) * 0.6))")
                zoneRow(zone: .aerobic, range: "\(Int(Double(maxHeartRate) * 0.6))-\(Int(Double(maxHeartRate) * 0.7))")
                zoneRow(zone: .tempo, range: "\(Int(Double(maxHeartRate) * 0.7))-\(Int(Double(maxHeartRate) * 0.8))")
                zoneRow(zone: .threshold, range: "\(Int(Double(maxHeartRate) * 0.8))-\(Int(Double(maxHeartRate) * 0.9))")
                zoneRow(zone: .maximum, range: "\(Int(Double(maxHeartRate) * 0.9))+")
            }
        }
        .padding()
    }
    
    private func zoneRow(zone: HeartRateZone, range: String) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(zone.color)
                .frame(width: 8, height: 8)
                .opacity(currentZone == zone ? 1 : 0.3)
            
            Text(zone.name)
                .font(.system(size: 10))
                .foregroundStyle(currentZone == zone ? .white : .secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(range)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(currentZone == zone ? .white : .secondary)
                .monospacedDigit()
        }
    }
}

#Preview("Zone Recovery") {
    HeartRateZoneView(heartRate: 100)
}

#Preview("Zone Aerobic") {
    HeartRateZoneView(heartRate: 125)
}

#Preview("Zone Tempo") {
    HeartRateZoneView(heartRate: 142)
}

#Preview("Zone Threshold") {
    HeartRateZoneView(heartRate: 162)
}

#Preview("Zone Maximum") {
    HeartRateZoneView(heartRate: 180)
}
