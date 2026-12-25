import SwiftUI
import WidgetKit

// Written by the app (home_board.dart). A hidden name is never part of it.
private struct Board: Decodable {
  struct Lesson: Decodable {
    let start: Double
    let end: Double
    let title: String
    let person: String?
    var starts: Date { Date(timeIntervalSince1970: start / 1000) }
    var ends: Date { Date(timeIntervalSince1970: end / 1000) }
  }
  struct Task: Decodable {
    let due: Double
    let title: String
    let person: String?
    var dueDate: Date { Date(timeIntervalSince1970: due / 1000) }
  }
  let until: Double
  let small: Bool
  let medium: Bool
  let lessons: [Lesson]
  let tasks: [Task]
  var expires: Date { Date(timeIntervalSince1970: until / 1000) }

  static func load() -> Board? {
    guard
      let store = UserDefaults(suiteName: "group.com.example.studentTracker"),
      let text = store.string(forKey: "board"),
      let board = try? JSONDecoder().decode(Board.self, from: Data(text.utf8))
    else { return nil }
    return board
  }
}

private enum Texts {
  static let next = "Sıradaki ders"
  static let now = "Şu an"
  static let today = "Bugün"
  static let tasks = "Ödevler"
  static let none = "Ders yok"
  static let noneToday = "Bugün başka ders yok"
  static let open = "Güncellemek için uygulamayı aç"
  static let off = "Bu araç uygulamadan kapatıldı"
  static let small = "Sıradaki ders"
  static let smallInfo = "Sıradaki ders ve geri sayım"
  static let medium = "Bugün"
  static let mediumInfo = "Günlük dersler ve görevler"
}

private enum Palette {
  static func pick(_ light: UInt32, _ dark: UInt32) -> Color {
    Color(UIColor { $0.userInterfaceStyle == .dark ? color(dark) : color(light) })
  }
  private static func color(_ hex: UInt32) -> UIColor {
    UIColor(
      red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
      blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
  }
  static let sun = pick(0xFFE082, 0xF8CD66)
  static let cardInk = pick(0x221D24, 0x211D21)
  static let surface = pick(0xFFFDF9, 0x27232E)
  static let ink = pick(0x251F22, 0xFFF5E9)
  static let muted = pick(0x655E64, 0xCFC4CF)
}

private let turkish = Locale(identifier: "tr_TR")

private func format(_ date: Date, _ pattern: String) -> String {
  let formatter = DateFormatter()
  formatter.locale = turkish
  formatter.dateFormat = pattern
  return formatter.string(from: date)
}

private struct BoardEntry: TimelineEntry {
  let date: Date
  let board: Board?

  var expired: Bool { board.map { date >= $0.expires } ?? true }
  var upcoming: [Board.Lesson] { board?.lessons.filter { $0.ends > date } ?? [] }
  var today: [Board.Lesson] {
    upcoming.filter { $0.starts < date || Calendar.current.isDate($0.starts, inSameDayAs: date) }
  }
}

private struct BoardProvider: TimelineProvider {
  func placeholder(in context: Context) -> BoardEntry { BoardEntry(date: Date(), board: nil) }

  func getSnapshot(in context: Context, completion: @escaping (BoardEntry) -> Void) {
    completion(BoardEntry(date: Date(), board: Board.load()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<BoardEntry>) -> Void) {
    let now = Date()
    guard let board = Board.load() else {
      completion(Timeline(entries: [BoardEntry(date: now, board: nil)], policy: .never))
      return
    }
    // The same moments as boardTimes in the app.
    var times: Set<Date> = [now, board.expires]
    for lesson in board.lessons {
      times.formUnion([lesson.starts.addingTimeInterval(-86400), lesson.starts, lesson.ends])
    }
    let calendar = Calendar.current
    var midnight = calendar.startOfDay(for: now)
    while let next = calendar.date(byAdding: .day, value: 1, to: midnight), next < board.expires {
      times.insert(next)
      midnight = next
    }
    let entries = times.filter { $0 >= now && $0 <= board.expires || $0 == now }.sorted()
      .map { BoardEntry(date: $0, board: board) }
    completion(Timeline(entries: entries, policy: .never))
  }
}

extension View {
  @ViewBuilder
  fileprivate func card(_ color: Color) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(color, for: .widget)
    } else {
      padding().frame(maxWidth: .infinity, maxHeight: .infinity).background(color)
    }
  }
}

private struct Hint: View {
  let text: String
  let color: Color
  var body: some View {
    Text(text).font(.footnote.weight(.semibold)).foregroundColor(color)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
  }
}

private struct SmallView: View {
  let entry: BoardEntry
  var body: some View {
    content.environment(\.locale, turkish).card(Palette.sun)
  }

  @ViewBuilder private var content: some View {
    if entry.board?.small == false {
      Hint(text: Texts.off, color: Palette.cardInk)
    } else if entry.expired {
      Hint(text: Texts.open, color: Palette.cardInk)
    } else if let lesson = entry.upcoming.first {
      let running = lesson.starts <= entry.date
      VStack(alignment: .leading, spacing: 3) {
        Text(running ? Texts.now : Texts.next).font(.caption.weight(.semibold))
        Text(format(lesson.starts, "HH.mm"))
          .font(.system(size: 34, weight: .black, design: .serif))
        Text(lesson.title).font(.subheadline.weight(.bold)).lineLimit(1).privacySensitive()
        if let person = lesson.person {
          Text(person).font(.caption).lineLimit(1).privacySensitive()
        }
        Spacer(minLength: 0)
        Group {
          if running {
            Text("\(format(lesson.ends, "HH.mm")) bitiş")
          } else if lesson.starts.timeIntervalSince(entry.date) <= 86400 {
            Text(lesson.starts, style: .relative)
          } else {
            Text(format(lesson.starts, "d MMMM EEEE"))
          }
        }
        .font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
      }
      .foregroundColor(Palette.cardInk)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    } else {
      Hint(text: Texts.none, color: Palette.cardInk)
    }
  }
}

private struct MediumView: View {
  let entry: BoardEntry
  var body: some View {
    content.environment(\.locale, turkish).card(Palette.surface)
  }

  private func row(_ lead: String, _ title: String, _ person: String?) -> some View {
    HStack(spacing: 8) {
      Text(lead).font(.caption.weight(.bold).monospacedDigit())
      Text([title, person].compactMap { $0 }.joined(separator: " · "))
        .font(.caption).lineLimit(1).privacySensitive()
    }
    .foregroundColor(Palette.ink)
  }

  private func heading(_ text: String) -> some View {
    Text(text).font(.system(size: 16, weight: .black, design: .serif))
      .foregroundColor(Palette.ink)
  }

  @ViewBuilder private var content: some View {
    if entry.board?.medium == false {
      Hint(text: Texts.off, color: Palette.muted)
    } else if entry.expired {
      Hint(text: Texts.open, color: Palette.muted)
    } else {
      let lessons = entry.today
      let tasks = entry.board?.tasks ?? []
      VStack(alignment: .leading, spacing: 4) {
        heading(Texts.today)
        if lessons.isEmpty {
          Text(Texts.noneToday).font(.caption).foregroundColor(Palette.muted)
        }
        ForEach(Array(lessons.prefix(tasks.isEmpty ? 5 : 3).enumerated()), id: \.offset) { _, l in
          row(l.starts <= entry.date ? Texts.now : format(l.starts, "HH.mm"), l.title, l.person)
        }
        if !tasks.isEmpty {
          heading(Texts.tasks).padding(.top, 2)
          ForEach(Array(tasks.prefix(lessons.count > 2 ? 1 : 2).enumerated()), id: \.offset) {
            _, t in row(format(t.dueDate, "d MMM"), t.title, t.person)
          }
        }
        Spacer(minLength: 0)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
  }
}

struct SmallLessonWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "SmallLessonWidget", provider: BoardProvider()) {
      SmallView(entry: $0)
    }
    .configurationDisplayName(Texts.small)
    .description(Texts.smallInfo)
    .supportedFamilies([.systemSmall])
  }
}

struct MediumLessonWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "MediumLessonWidget", provider: BoardProvider()) {
      MediumView(entry: $0)
    }
    .configurationDisplayName(Texts.medium)
    .description(Texts.mediumInfo)
    .supportedFamilies([.systemMedium])
  }
}

@main
struct LessonWidgets: WidgetBundle {
  var body: some Widget {
    SmallLessonWidget()
    MediumLessonWidget()
  }
}
