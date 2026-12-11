import SwiftUI
import ActivityKit

@main
struct BlackSchoolApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct Lesson: Identifiable {
    let id: Int
    let start: String
    let end: String
    let name: String
    let room: String

    var startDate: Date { Self.date(start) }
    var endDate: Date { Self.date(end) }

    static func date(_ value: String) -> Date {
        let parts = value.split(separator: ":").compactMap { Int($0) }
        let cal = Calendar.current
        return cal.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: Date())!
    }
}

let fridayLessons: [Lesson] = [
    .init(id: 3, start: "10:15", end: "10:55", name: "ВиС", room: "202"),
    .init(id: 4, start: "11:10", end: "11:50", name: "Алгебра", room: "202"),
    .init(id: 5, start: "12:00", end: "12:40", name: "Технология", room: "205"),
    .init(id: 6, start: "12:50", end: "13:30", name: "Биология", room: "302"),
    .init(id: 7, start: "13:45", end: "14:25", name: "Английский", room: "210"),
    .init(id: 8, start: "14:35", end: "15:15", name: "Литература", room: "208")
]

struct ContentView: View {
    @State private var status = "Нажми, чтобы запустить Live Activity"

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 18) {
                Text("BLACK SCHOOL")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3).foregroundStyle(.gray)
                Text("9В")
                    .font(.system(size: 54, weight: .black, design: .rounded))
                Text("ПЯТНИЦА · РАСПИСАНИЕ")
                    .font(.caption.weight(.bold)).foregroundStyle(.gray)
                VStack(spacing: 0) {
                    ForEach(fridayLessons) { lesson in
                        HStack {
                            Text("\(lesson.id)").foregroundStyle(.gray).frame(width: 24)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(lesson.name).font(.system(size: 16, weight: .semibold))
                                Text("\(lesson.start)–\(lesson.end) · каб. \(lesson.room)")
                                    .font(.caption).foregroundStyle(.gray)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 11)
                        if lesson.id != 8 { Divider().overlay(Color.white.opacity(0.12)) }
                    }
                }
                Button(action: startActivity) {
                    Label("ЗАПУСТИТЬ LIVE ACTIVITY", systemImage: "waveform.path")
                        .font(.system(size: 13, weight: .bold))
                        .frame(maxWidth: .infinity).padding()
                        .background(Color.white).foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                Text(status).font(.caption).foregroundStyle(.gray)
                Text("Отсчёт на экране блокировки обновляется средствами iOS. Переход между уроками обновляется при повторном запуске активности.")
                    .font(.footnote).foregroundStyle(.gray)
            }
            .padding(22)
        }
    }

    private func startActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            status = "Live Activities выключены в настройках iPhone"
            return
        }
        let now = Date()
        let calendar = Calendar.current
        guard calendar.component(.weekday, from: now) == 6 else {
            status = "Сейчас не пятница. Пока добавлено только расписание пятницы."
            return
        }

        let currentMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        let active = fridayLessons.first { lesson in
            let s = Int(lesson.start.prefix(2))! * 60 + Int(lesson.start.suffix(2))!
            let e = Int(lesson.end.prefix(2))! * 60 + Int(lesson.end.suffix(2))!
            return currentMinutes >= s && currentMinutes < e
        }
        let upcoming = fridayLessons.first { lesson in
            let s = Int(lesson.start.prefix(2))! * 60 + Int(lesson.start.suffix(2))!
            return currentMinutes < s
        }

        let target = active?.endDate ?? upcoming?.startDate ?? Lesson.date("15:15")
        let title = active.map { "До перемены · \($0.name)" } ?? "До следующего урока"
        let room = active.map { "Кабинет \($0.room)" } ?? (upcoming.map { "Далее: \($0.name), каб. \($0.room)" } ?? "Занятия окончены")

        let attributes = SchoolActivityAttributes(className: title, room: room)
        let state = SchoolActivityAttributes.ContentState(targetDate: target, caption: room)
        do {
            let content = ActivityContent(state: state, staleDate: target.addingTimeInterval(60 * 20))
            _ = try Activity.request(attributes: attributes, content: content, pushType: nil)
            status = "Live Activity запущена. Закрепи её на экране блокировки."
        } catch {
            status = "Не удалось запустить: \(error.localizedDescription)"
        }
    }
}
