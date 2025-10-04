import SwiftUI

struct ClockView: View {
    @State private var currentTime = Date()
    @State private var isAnalog = true
    @State private var is24Hour = true
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Header with time format toggle
                HStack {
                    Spacer()
                    Button(action: {
                        is24Hour.toggle()
                    }) {
                        Text(is24Hour ? "24H" : "12H")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal)
                
                // Clock display
                if isAnalog {
                    AnalogClockView(time: currentTime)
                        .frame(width: 300, height: 300)
                } else {
                    DigitalClockView(time: currentTime, is24Hour: is24Hour)
                        .frame(height: 200)
                }
                
                // Display type toggle
                Picker("Display Type", selection: $isAnalog) {
                    Text("Analog").tag(true)
                    Text("Digital").tag(false)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 40)
                
                Spacer()
            }
            .navigationTitle("Clock")
            .onReceive(timer) { _ in
                currentTime = Date()
            }
        }
    }
}

struct AnalogClockView: View {
    let time: Date
    @State private var hourAngle: Double = 0
    @State private var minuteAngle: Double = 0
    @State private var secondAngle: Double = 0
    
    var body: some View {
        ZStack {
            // Clock face
            Circle()
                .stroke(Color.primary, lineWidth: 4)
                .background(Circle().fill(Color(.systemBackground)))
                .shadow(radius: 10)
            
            // Hour markers
            ForEach(0..<12) { hour in
                Rectangle()
                    .fill(Color.primary)
                    .frame(width: 3, height: 20)
                    .offset(y: -120)
                    .rotationEffect(.degrees(Double(hour) * 30))
            }
            
            // Minute markers
            ForEach(0..<60) { minute in
                if minute % 5 != 0 {
                    Rectangle()
                        .fill(Color.primary.opacity(0.3))
                        .frame(width: 1, height: 10)
                        .offset(y: -130)
                        .rotationEffect(.degrees(Double(minute) * 6))
                }
            }
            
            // Hour hand
            Rectangle()
                .fill(Color.primary)
                .frame(width: 6, height: 60)
                .offset(y: -30)
                .rotationEffect(.degrees(hourAngle))
            
            // Minute hand
            Rectangle()
                .fill(Color.primary)
                .frame(width: 4, height: 80)
                .offset(y: -40)
                .rotationEffect(.degrees(minuteAngle))
            
            // Second hand
            Rectangle()
                .fill(Color.red)
                .frame(width: 2, height: 90)
                .offset(y: -45)
                .rotationEffect(.degrees(secondAngle))
            
            // Center dot
            Circle()
                .fill(Color.primary)
                .frame(width: 12, height: 12)
        }
        .onAppear {
            updateAngles()
        }
        .onChange(of: time) { _ in
            updateAngles()
        }
    }
    
    private func updateAngles() {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: time)
        let minute = calendar.component(.minute, from: time)
        let second = calendar.component(.second, from: time)
        
        withAnimation(.easeInOut(duration: 0.1)) {
            hourAngle = Double(hour % 12) * 30 + Double(minute) * 0.5
            minuteAngle = Double(minute) * 6
            secondAngle = Double(second) * 6
        }
    }
}

struct DigitalClockView: View {
    let time: Date
    let is24Hour: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            // Time display
            Text(timeString)
                .font(.system(size: 60, weight: .light, design: .default))
                .monospacedDigit()
                .foregroundColor(.primary)
            
            // Date display
            Text(dateString)
                .font(.title2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(radius: 10)
        )
    }
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = is24Hour ? "HH:mm:ss" : "h:mm:ss a"
        return formatter.string(from: time)
    }
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: time)
    }
}

#Preview {
    ClockView()
}
