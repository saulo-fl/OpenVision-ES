// OpenVision - TimerTool.swift
import Foundation
import UserNotifications

/// Set a countdown timer via a local notification. No external API.
struct TimerTool: NativeTool {
    let name = "set_timer"
    let description = "Set a countdown timer that notifies the user after a duration. Use for 'set a 10 minute timer', 'timer for the pasta', etc."
    let parametersSchema: [String: Any] = [
        "type": "object",
        "properties": [
            "seconds": ["type": "integer", "description": "Duration in seconds"],
            "label": ["type": "string", "description": "Optional label, e.g. 'pasta' or 'break'"]
        ],
        "required": ["seconds"]
    ]

    func execute(args: [String: Any]) async throws -> String {
        let seconds = NativeToolSupport.int(args["seconds"]) ?? 0
        guard seconds > 0, seconds <= 86400 else { return "El temporizador necesita una duración de entre 1 segundo y 24 horas." }
        let label = args["label"] as? String
        guard await NativeToolSupport.ensureNotificationAuth() else {
            return "Anoté el temporizador, pero las notificaciones están apagadas y no podré avisarte. Actívalas en Ajustes."
        }
        let content = UNMutableNotificationContent()
        content.title = label.map { "Temporizador: \($0.capitalized)" } ?? "Temporizador"
        content.body = label != nil ? "¡Se acabó el tiempo! Terminó tu temporizador de \(label!). ⏰" : "¡Se acabó el tiempo! Terminó tu temporizador de \(NativeToolSupport.duration(seconds)). ⏰"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        try await UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: "timer-\(UUID().uuidString)", content: content, trigger: trigger))
        let d = NativeToolSupport.duration(seconds)
        return label.map { "Temporizador de \($0) listo por \(d)." } ?? "Temporizador listo por \(d)."
    }
}
