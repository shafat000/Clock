import SwiftUI
import UserNotifications

struct Alarm: Identifiable, Codable {
    let id = UUID()
    var time: Date
    var isEnabled: Bool
    var label: String
    var repeatDays: Set<Weekday>
    
    enum Weekday: String, CaseIterable, Codable {
        case sunday = "Sun"
        case monday = "Mon"
        case tuesday = "Tue"
        case wednesday = "Wed"
        case thursday = "Thu"
        case friday = "Fri"
        case saturday = "Sat"
    }
}

class AlarmManager: ObservableObject {
    @Published var alarms: [Alarm] = []
    
    init() {
        loadAlarms()
    }
    
    func addAlarm(_ alarm: Alarm) {
        alarms.append(alarm)
        saveAlarms()
        scheduleNotification(for: alarm)
    }
    
    func updateAlarm(_ alarm: Alarm) {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[index] = alarm
            saveAlarms()
            scheduleNotification(for: alarm)
        }
    }
    
    func deleteAlarm(_ alarm: Alarm) {
        alarms.removeAll { $0.id == alarm.id }
        saveAlarms()
        cancelNotification(for: alarm)
    }
    
    func toggleAlarm(_ alarm: Alarm) {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[index].isEnabled.toggle()
            saveAlarms()
            if alarms[index].isEnabled {
                scheduleNotification(for: alarms[index])
            } else {
                cancelNotification(for: alarms[index])
            }
        }
    }
    
    private func scheduleNotification(for alarm: Alarm) {
        guard alarm.isEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Alarm"
        content.body = alarm.label.isEmpty ? "Wake up!" : alarm.label
        content.sound = .default
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: alarm.time)
        
        if alarm.repeatDays.isEmpty {
            // One-time alarm
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: alarm.id.uuidString, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        } else {
            // Repeating alarm
            for weekday in alarm.repeatDays {
                var dateComponents = components
                dateComponents.weekday = weekday.rawValue == "Sun" ? 1 : weekday.rawValue == "Mon" ? 2 : weekday.rawValue == "Tue" ? 3 : weekday.rawValue == "Wed" ? 4 : weekday.rawValue == "Thu" ? 5 : weekday.rawValue == "Fri" ? 6 : 7
                
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
                let request = UNNotificationRequest(identifier: "\(alarm.id.uuidString)_\(weekday.rawValue)", content: content, trigger: trigger)
                UNUserNotificationCenter.current().add(request)
            }
        }
    }
    
    private func cancelNotification(for alarm: Alarm) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [alarm.id.uuidString])
        for weekday in Alarm.Weekday.allCases {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["\(alarm.id.uuidString)_\(weekday.rawValue)"])
        }
    }
    
    private func saveAlarms() {
        if let data = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(data, forKey: "SavedAlarms")
        }
    }
    
    private func loadAlarms() {
        if let data = UserDefaults.standard.data(forKey: "SavedAlarms"),
           let decoded = try? JSONDecoder().decode([Alarm].self, from: data) {
            alarms = decoded
        }
    }
}

struct AlarmView: View {
    @StateObject private var alarmManager = AlarmManager()
    @State private var showingAddAlarm = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(alarmManager.alarms) { alarm in
                    AlarmRowView(alarm: alarm, alarmManager: alarmManager)
                }
                .onDelete(perform: deleteAlarms)
            }
            .navigationTitle("Alarm")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddAlarm = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddAlarm) {
                AddAlarmView(alarmManager: alarmManager)
            }
        }
        .onAppear {
            requestNotificationPermission()
        }
    }
    
    private func deleteAlarms(offsets: IndexSet) {
        for index in offsets {
            alarmManager.deleteAlarm(alarmManager.alarms[index])
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
}

struct AlarmRowView: View {
    let alarm: Alarm
    let alarmManager: AlarmManager
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(timeString)
                    .font(.title2)
                    .fontWeight(.medium)
                
                if !alarm.label.isEmpty {
                    Text(alarm.label)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                if !alarm.repeatDays.isEmpty {
                    Text(repeatDaysString)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Toggle("", isOn: Binding(
                get: { alarm.isEnabled },
                set: { _ in alarmManager.toggleAlarm(alarm) }
            ))
        }
        .padding(.vertical, 4)
    }
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: alarm.time)
    }
    
    private var repeatDaysString: String {
        let sortedDays = alarm.repeatDays.sorted { $0.rawValue < $1.rawValue }
        return sortedDays.map { $0.rawValue }.joined(separator: " ")
    }
}

struct AddAlarmView: View {
    @ObservedObject var alarmManager: AlarmManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedTime = Date()
    @State private var label = ""
    @State private var selectedDays: Set<Alarm.Weekday> = []
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Time")) {
                    DatePicker("Alarm Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(WheelDatePickerStyle())
                }
                
                Section(header: Text("Label")) {
                    TextField("Alarm", text: $label)
                }
                
                Section(header: Text("Repeat")) {
                    ForEach(Alarm.Weekday.allCases, id: \.self) { day in
                        HStack {
                            Text(day.rawValue)
                            Spacer()
                            if selectedDays.contains(day) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedDays.contains(day) {
                                selectedDays.remove(day)
                            } else {
                                selectedDays.insert(day)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Alarm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newAlarm = Alarm(
                            time: selectedTime,
                            isEnabled: true,
                            label: label,
                            repeatDays: selectedDays
                        )
                        alarmManager.addAlarm(newAlarm)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AlarmView()
}
