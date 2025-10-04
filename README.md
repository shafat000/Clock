# Clock App - Swift iOS Application

A beautiful and feature-rich clock application built with SwiftUI for iOS devices.

## Features

### 🕐 Main Clock
- **Analog Clock**: Beautiful animated analog clock with hour, minute, and second hands
- **Digital Clock**: Clean digital display with customizable 12/24 hour format
- **Real-time Updates**: Live time updates every second
- **Date Display**: Shows current date alongside time

### ⏰ Alarm System
- **Multiple Alarms**: Create and manage multiple alarms
- **Custom Labels**: Add custom labels to your alarms
- **Repeat Options**: Set alarms to repeat on specific days of the week
- **Notification Support**: Full iOS notification integration
- **Toggle On/Off**: Easy enable/disable functionality

### 🌍 World Clock
- **Multiple Time Zones**: Track time in different cities worldwide
- **Popular Cities**: Pre-configured with major world cities
- **Search Functionality**: Search and add custom cities
- **Real-time Updates**: All clocks update in real-time
- **Time Zone Information**: Display time zone abbreviations and day information

## Technical Features

- **SwiftUI**: Modern declarative UI framework
- **UserNotifications**: Native iOS alarm notifications
- **UserDefaults**: Persistent data storage
- **Timer**: Real-time clock updates
- **DateFormatter**: Proper time and date formatting
- **TabView**: Intuitive navigation between features

## Project Structure

```
ClockApp/
├── ClockAppApp.swift          # Main app entry point
├── ContentView.swift          # Tab navigation container
├── ClockView.swift           # Main clock display (analog & digital)
├── AlarmView.swift           # Alarm management interface
├── WorldClockView.swift      # World clock functionality
└── Assets.xcassets/          # App icons and assets
```

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.0+

## Installation

1. Open `ClockApp.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run the project (⌘+R)

## Usage

### Setting Alarms
1. Tap the "Alarm" tab
2. Tap the "+" button to add a new alarm
3. Set the time using the picker
4. Add a custom label (optional)
5. Select repeat days (optional)
6. Tap "Save"

### Adding World Clocks
1. Tap the "World Clock" tab
2. Tap the "+" button to add a new city
3. Search for your desired city
4. Select the city and tap "Add"

### Switching Clock Display
1. In the main "Clock" tab
2. Use the segmented control to switch between Analog and Digital
3. Toggle between 12-hour and 24-hour format using the "24H"/"12H" button

## Design Features

- **Modern UI**: Clean, minimalist design following iOS design guidelines
- **Dark Mode Support**: Automatic adaptation to system appearance
- **Smooth Animations**: Fluid transitions and clock hand movements
- **Accessibility**: VoiceOver support and proper contrast ratios
- **Responsive Layout**: Optimized for all iOS device sizes

## Future Enhancements

- Stopwatch functionality
- Timer with countdown
- Custom alarm sounds
- Widget support
- Apple Watch companion app
- Siri integration

## License

This project is created for educational purposes. Feel free to use and modify as needed.
