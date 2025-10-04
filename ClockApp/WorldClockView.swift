import SwiftUI

struct WorldClock: Identifiable, Codable {
    let id = UUID()
    var city: String
    var timeZone: String
    var isEnabled: Bool = true
}

class WorldClockManager: ObservableObject {
    @Published var clocks: [WorldClock] = []
    
    init() {
        loadClocks()
        if clocks.isEmpty {
            addDefaultClocks()
        }
    }
    
    func addClock(_ clock: WorldClock) {
        clocks.append(clock)
        saveClocks()
    }
    
    func deleteClock(_ clock: WorldClock) {
        clocks.removeAll { $0.id == clock.id }
        saveClocks()
    }
    
    func toggleClock(_ clock: WorldClock) {
        if let index = clocks.firstIndex(where: { $0.id == clock.id }) {
            clocks[index].isEnabled.toggle()
            saveClocks()
        }
    }
    
    private func addDefaultClocks() {
        let defaultClocks = [
            WorldClock(city: "New York", timeZone: "America/New_York"),
            WorldClock(city: "London", timeZone: "Europe/London"),
            WorldClock(city: "Tokyo", timeZone: "Asia/Tokyo"),
            WorldClock(city: "Sydney", timeZone: "Australia/Sydney"),
            WorldClock(city: "Paris", timeZone: "Europe/Paris")
        ]
        
        clocks = defaultClocks
        saveClocks()
    }
    
    private func saveClocks() {
        if let data = try? JSONEncoder().encode(clocks) {
            UserDefaults.standard.set(data, forKey: "SavedWorldClocks")
        }
    }
    
    private func loadClocks() {
        if let data = UserDefaults.standard.data(forKey: "SavedWorldClocks"),
           let decoded = try? JSONDecoder().decode([WorldClock].self, from: data) {
            clocks = decoded
        }
    }
}

struct WorldClockView: View {
    @StateObject private var clockManager = WorldClockManager()
    @State private var showingAddClock = false
    @State private var currentTime = Date()
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationView {
            List {
                ForEach(clockManager.clocks.filter { $0.isEnabled }) { clock in
                    WorldClockRowView(clock: clock, currentTime: currentTime)
                }
                .onDelete(perform: deleteClocks)
            }
            .navigationTitle("World Clock")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddClock = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddClock) {
                AddWorldClockView(clockManager: clockManager)
            }
            .onReceive(timer) { _ in
                currentTime = Date()
            }
        }
    }
    
    private func deleteClocks(offsets: IndexSet) {
        let enabledClocks = clockManager.clocks.filter { $0.isEnabled }
        for index in offsets {
            clockManager.deleteClock(enabledClocks[index])
        }
    }
}

struct WorldClockRowView: View {
    let clock: WorldClock
    let currentTime: Date
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(clock.city)
                    .font(.headline)
                
                Text(timeString)
                    .font(.title2)
                    .fontWeight(.light)
                    .monospacedDigit()
                
                Text(dateString)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(timeZoneString)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(dayString)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(identifier: clock.timeZone)
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: currentTime)
    }
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(identifier: clock.timeZone)
        formatter.dateFormat = "MMM d"
        return formatter.string(from: currentTime)
    }
    
    private var timeZoneString: String {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(identifier: clock.timeZone)
        formatter.dateFormat = "z"
        return formatter.string(from: currentTime)
    }
    
    private var dayString: String {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(identifier: clock.timeZone)
        formatter.dateFormat = "EEEE"
        return formatter.string(from: currentTime)
    }
}

struct AddWorldClockView: View {
    @ObservedObject var clockManager: WorldClockManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var searchText = ""
    @State private var selectedTimeZone = ""
    @State private var cityName = ""
    
    private let popularTimeZones = [
        ("New York", "America/New_York"),
        ("Los Angeles", "America/Los_Angeles"),
        ("London", "Europe/London"),
        ("Paris", "Europe/Paris"),
        ("Tokyo", "Asia/Tokyo"),
        ("Sydney", "Australia/Sydney"),
        ("Moscow", "Europe/Moscow"),
        ("Dubai", "Asia/Dubai"),
        ("Hong Kong", "Asia/Hong_Kong"),
        ("Singapore", "Asia/Singapore"),
        ("Mumbai", "Asia/Kolkata"),
        ("Beijing", "Asia/Shanghai"),
        ("Seoul", "Asia/Seoul"),
        ("Bangkok", "Asia/Bangkok"),
        ("Cairo", "Africa/Cairo"),
        ("Rio de Janeiro", "America/Sao_Paulo"),
        ("Mexico City", "America/Mexico_City"),
        ("Toronto", "America/Toronto"),
        ("Vancouver", "America/Vancouver"),
        ("Berlin", "Europe/Berlin")
    ]
    
    private var filteredTimeZones: [(String, String)] {
        if searchText.isEmpty {
            return popularTimeZones
        } else {
            return popularTimeZones.filter { $0.0.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBar(text: $searchText)
                
                List(filteredTimeZones, id: \.1) { timeZone in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(timeZone.0)
                                .font(.headline)
                            Text(timeZone.1)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        if selectedTimeZone == timeZone.1 {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedTimeZone = timeZone.1
                        cityName = timeZone.0
                    }
                }
            }
            .navigationTitle("Add Clock")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        if !selectedTimeZone.isEmpty {
                            let newClock = WorldClock(city: cityName, timeZone: selectedTimeZone)
                            clockManager.addClock(newClock)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(selectedTimeZone.isEmpty)
                }
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search cities...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}

#Preview {
    WorldClockView()
}
