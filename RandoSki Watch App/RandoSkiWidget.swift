//
//  RandoSkiWidget.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//
//  NOTE: Ce fichier est pour référence. Pour implémenter un widget,
//  il faut créer une Widget Extension séparée dans Xcode.
//  File > New > Target > Widget Extension

/*
import SwiftUI
import WidgetKit

struct RandoSkiWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date())
    }
    
    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        let entry = SimpleEntry(date: Date())
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        let entry = SimpleEntry(date: Date())
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
}

struct RandoSkiWidgetEntryView: View {
    var entry: SimpleEntry
    
    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 2) {
                Image(systemName: "figure.skiing.downhill")
                    .font(.system(size: 20))
                Text("Ski")
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundStyle(.white)
        }
    }
}

@main
struct RandoSkiWidget: Widget {
    let kind: String = "RandoSkiWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RandoSkiWidgetProvider()) { entry in
            RandoSkiWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("RandoSki")
        .description("Accès rapide à RandoSki")
        .supportedFamilies([.accessoryCircular, .accessoryCorner])
    }
}
*/
