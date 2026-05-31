import SwiftUI

struct CalendarSectionView: View {
    let month: Date
    let records: [DailyRecord]
    let onPrevious: () -> Void
    let onNext: () -> Void

    private let calendar = Calendar.current
    private let weekdaySymbols = ["S", "M", "T", "W", "T", "F", "S"]

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Button(action: onPrevious) {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(AppDesignTokens.sub)
                        .frame(width: 44, height: 44)
                        .buttonLabelHitRect()
                }
                .buttonStyle(.plain)

                Spacer()

                Text(monthLabel)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppDesignTokens.ink)

                Spacer()

                Button(action: onNext) {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(AppDesignTokens.subFaint)
                        .frame(width: 44, height: 44)
                        .buttonLabelHitRect()
                }
                .buttonStyle(.plain)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 14) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption)
                        .foregroundStyle(AppDesignTokens.subFaint)
                }

                ForEach(days, id: \.self) { date in
                    if let date {
                        if let record = records.first(where: { calendar.isDate($0.verse.date, inSameDayAs: date) }), record.completed {
                            NavigationLink {
                                DailyRecordDetailView(record: record)
                            } label: {
                                calendarCell(text: dayNumber(for: date), isCompleted: true)
                            }
                            .buttonStyle(.plain)
                        } else {
                            calendarCell(text: dayNumber(for: date), isCompleted: false)
                        }
                    } else {
                        Color.clear
                            .frame(height: 34)
                    }
                }
            }
        }
    }

    private var monthLabel: String {
        month.formatted(.dateTime.month(.wide).year())
    }

    private var days: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: month) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: monthInterval.start) - 1
        let totalDays = calendar.range(of: .day, in: .month, for: monthInterval.start)?.count ?? 0

        var values = Array(repeating: Optional<Date>.none, count: firstWeekday)
        values += (1...totalDays).map { day in
            calendar.date(byAdding: .day, value: day - 1, to: monthInterval.start)
        }
        return values
    }

    private func dayNumber(for date: Date) -> String {
        String(calendar.component(.day, from: date))
    }

    private func calendarCell(text: String, isCompleted: Bool) -> some View {
        Text(text)
            .font(.system(size: 12.5, weight: isCompleted ? .semibold : .regular))
            .foregroundStyle(isCompleted ? .white : AppDesignTokens.inkSoft)
            .frame(maxWidth: .infinity)
            .frame(height: 30)
            .background(
                Circle()
                    .fill(isCompleted ? AppDesignTokens.accent : .clear)
            )
            .buttonLabelHitRoundRect(cornerRadius: 15)
    }
}
