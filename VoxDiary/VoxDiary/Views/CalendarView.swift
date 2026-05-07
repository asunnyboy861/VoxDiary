import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var entries: [JournalEntry]
    @State private var selectedDate = Date()
    @State private var entriesForSelectedDate: [JournalEntry] = []

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                calendarGrid
                Divider()
                entriesList
            }
            .navigationTitle("Calendar")
        }
    }

    private var calendarGrid: some View {
        VStack(spacing: 8) {
            monthNavigation

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 4) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .frame(height: 20)
                }

                ForEach(daysInMonth(), id: \.self) { date in
                    if let date {
                        dayCell(for: date)
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
    }

    private var monthNavigation: some View {
        HStack {
            Button { changeMonth(-1) } label: {
                Image(systemName: "chevron.left")
            }
            Spacer()
            Text(monthYearString)
                .font(.headline)
            Spacer()
            Button { changeMonth(1) } label: {
                Image(systemName: "chevron.right")
            }
        }
        .padding(.horizontal)
    }

    private var entriesList: some View {
        Group {
            if entriesForSelectedDate.isEmpty {
                ContentUnavailableView {
                    Label("No Entries", systemImage: "calendar.badge.clock")
                } description: {
                    Text("No journal entries for this date")
                }
            } else {
                List(entriesForSelectedDate) { entry in
                    NavigationLink {
                        EntryDetailView(entry: entry)
                    } label: {
                        EntryRow(entry: entry)
                    }
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
            }
        }
    }

    private func dayCell(for date: Date) -> some View {
        let calendar = Calendar.current
        let dayEntries = entries.filter { calendar.isDate($0.createdAt, inSameDayAs: date) }
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        let isToday = calendar.isDateInToday(date)

        return Button {
            selectedDate = date
            entriesForSelectedDate = dayEntries
        } label: {
            ZStack {
                if isSelected {
                    Circle()
                        .fill(Color(hex: "6C5CE7"))
                        .frame(width: 36, height: 36)
                } else if isToday {
                    Circle()
                        .stroke(Color(hex: "6C5CE7"), lineWidth: 1.5)
                        .frame(width: 36, height: 36)
                }

                Text("\(calendar.component(.day, from: date))")
                    .font(.subheadline)
                    .fontWeight(isSelected || isToday ? .bold : .regular)
                    .foregroundStyle(isSelected ? .white : .primary)

                if !dayEntries.isEmpty {
                    let dominantMood = dayEntries.compactMap(\.mood).first
                    Circle()
                        .fill(Color(hex: dominantMood?.colorHex ?? "6C5CE7"))
                        .frame(width: 5, height: 5)
                        .offset(y: 14)
                }
            }
            .frame(height: 40)
        }
    }

    private var weekdaySymbols: [String] {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        return formatter.veryShortWeekdaySymbols
    }

    private var monthYearString: String {
        selectedDate.formatted(.dateTime.year().month(.wide))
    }

    private func daysInMonth() -> [Date?] {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: selectedDate)
        guard let firstOfMonth = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: firstOfMonth) else {
            return []
        }

        let firstWeekday = calendar.component(.weekday, from: firstOfMonth)
        let adjustedWeekday = (firstWeekday - calendar.firstWeekday + 7) % 7

        var days: [Date?] = Array(repeating: nil, count: adjustedWeekday)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                days.append(date)
            }
        }
        return days
    }

    private func changeMonth(_ offset: Int) {
        if let newDate = Calendar.current.date(byAdding: .month, value: offset, to: selectedDate) {
            selectedDate = newDate
            let calendar = Calendar.current
            entriesForSelectedDate = entries.filter { calendar.isDate($0.createdAt, inSameDayAs: newDate) }
        }
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
