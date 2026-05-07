import SwiftUI
import SwiftData
import Charts

struct MoodTrendsView: View {
    @Query(sort: \JournalEntry.createdAt) private var entries: [JournalEntry]
    @State private var selectedPeriod: TimePeriod = .week

    enum TimePeriod: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    periodPicker

                    moodDistributionChart

                    moodTrendChart

                    moodStatsCards

                    weeklyInsight
                }
                .padding()
            }
            .navigationTitle("Insights")
        }
    }

    private var periodPicker: some View {
        Picker("Period", selection: $selectedPeriod) {
            ForEach(TimePeriod.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
    }

    private var moodDistributionChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mood Distribution")
                .font(.headline)

            if filteredEntries.isEmpty {
                Text("No entries in this period")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 200)
            } else {
                let moodCounts = moodDistribution
                Chart(moodCounts, id: \.mood) { item in
                    SectorMark(
                        angle: .value("Count", item.count),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(Color(hex: item.mood.colorHex))
                    .annotation(position: .overlay) {
                        if item.count > 0 {
                            VStack(spacing: 2) {
                                Text(item.mood.emoji)
                                Text("\(item.count)")
                                    .font(.caption2)
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                }
                .frame(height: 200)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var moodTrendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mood Trend")
                .font(.headline)

            if filteredEntries.isEmpty {
                Text("No entries in this period")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 150)
            } else {
                let trendData = moodTrend
                Chart(trendData, id: \.date) { item in
                    LineMark(
                        x: .value("Date", item.date, unit: .day),
                        y: .value("Mood Score", item.score)
                    )
                    .foregroundStyle(Color(hex: "6C5CE7"))
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Date", item.date, unit: .day),
                        y: .value("Mood Score", item.score)
                    )
                    .foregroundStyle(Color(hex: "6C5CE7").opacity(0.1))
                    .interpolationMethod(.catmullRom)
                }
                .chartYScale(domain: 0...1)
                .frame(height: 150)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var moodStatsCards: some View {
        let stats = moodStats
        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            statCard(title: "Total Entries", value: "\(stats.total)", icon: "book")
            statCard(title: "Avg Mood", value: stats.avgMood.emoji, icon: "heart")
            statCard(title: "Top Mood", value: stats.topMood.emoji, icon: "star")
            statCard(title: "Streak", value: "\(stats.streak)d", icon: "flame")
        }
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color(hex: "6C5CE7"))
            Text(value)
                .font(.title2.bold())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var weeklyInsight: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Weekly Insight")
                .font(.headline)

            let insight = generateInsight()
            Text(insight)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var filteredEntries: [JournalEntry] {
        let calendar = Calendar.current
        let now = Date()
        return entries.filter { entry in
            guard let mood = entry.mood else { return false }
            switch selectedPeriod {
            case .week:
                return calendar.isDate(entry.createdAt, equalTo: now, toGranularity: .weekOfYear)
            case .month:
                return calendar.isDate(entry.createdAt, equalTo: now, toGranularity: .month)
            case .year:
                return calendar.isDate(entry.createdAt, equalTo: now, toGranularity: .year)
            }
        }
    }

    private var moodDistribution: [(mood: MoodType, count: Int)] {
        var counts: [MoodType: Int] = [:]
        for entry in filteredEntries {
            if let mood = entry.mood {
                counts[mood, default: 0] += 1
            }
        }
        return MoodType.allCases.map { (mood: $0, count: counts[$0, default: 0]) }
    }

    private var moodTrend: [(date: Date, score: Double)] {
        let calendar = Calendar.current
        var dailyScores: [Date: [Double]] = [:]
        for entry in filteredEntries {
            if let mood = entry.mood {
                let dayStart = calendar.startOfDay(for: entry.createdAt)
                dailyScores[dayStart, default: []].append(mood.score)
            }
        }
        return dailyScores.map { (date: $0.key, score: $0.value.reduce(0, +) / Double($0.value.count)) }
            .sorted { $0.date < $1.date }
    }

    private var moodStats: (total: Int, avgMood: MoodType, topMood: MoodType, streak: Int) {
        let moods = filteredEntries.compactMap(\.mood)
        let avgScore = moods.map(\.score).reduce(0, +) / Double(max(moods.count, 1))
        let avgMood = MoodType.allCases.min(by: { abs($0.score - avgScore) < abs($1.score - avgScore) }) ?? .neutral

        var counts: [MoodType: Int] = [:]
        for mood in moods { counts[mood, default: 0] += 1 }
        let topMood = counts.max(by: { $0.value < $1.value })?.key ?? .neutral

        let streak = calculateStreak()

        return (total: filteredEntries.count, avgMood: avgMood, topMood: topMood, streak: streak)
    }

    private func calculateStreak() -> Int {
        let calendar = Calendar.current
        var streak = 0
        var date = calendar.startOfDay(for: Date())

        while true {
            let hasEntry = entries.contains { calendar.isDate($0.createdAt, inSameDayAs: date) }
            if hasEntry {
                streak += 1
                date = calendar.date(byAdding: .day, value: -1, to: date)!
            } else {
                break
            }
        }
        return streak
    }

    private func generateInsight() -> String {
        let stats = moodStats
        if filteredEntries.isEmpty {
            return "Start recording entries to see your mood insights here."
        }

        let topMoodName = stats.topMood.displayName.lowercased()
        return "This \(selectedPeriod.rawValue.lowercased()), you recorded \(stats.total) entries. Your dominant mood was \(topMoodName) \(stats.topMood.emoji). You're on a \(stats.streak)-day recording streak — keep it up!"
    }
}

#Preview {
    MoodTrendsView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
