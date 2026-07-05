import Foundation
import Combine

struct ChecklistItem: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    var isDone: Bool

    init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.isDone = isDone
    }
}

struct Trip: Codable, Identifiable, Equatable {
    let id: UUID
    var destination: String
    var date: Date
    var items: [ChecklistItem]

    init(
        id: UUID = UUID(),
        destination: String,
        date: Date,
        items: [ChecklistItem] = []
    ) {
        self.id = id
        self.destination = destination
        self.date = date
        self.items = items
    }

    var progress: Double {
        guard !items.isEmpty else { return 0 }
        return Double(items.filter(\.isDone).count) / Double(items.count)
    }
}

final class TripStore: ObservableObject {
    @Published private(set) var trips: [Trip] = []
    private let defaults: UserDefaults
    private let key = "travelChecklistTrips"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let saved = try? JSONDecoder().decode([Trip].self, from: data) {
            trips = saved.sorted { $0.date < $1.date }
        }
    }

    func addTrip(destination: String, date: Date) {
        let starterItems = ["Документы", "Зарядное устройство", "Аптечка"].map {
            ChecklistItem(title: $0)
        }
        trips.append(Trip(destination: destination, date: date, items: starterItems))
        trips.sort { $0.date < $1.date }
        save()
    }

    func addItem(title: String, to tripID: UUID) {
        guard let index = index(of: tripID) else { return }
        trips[index].items.append(ChecklistItem(title: title))
        save()
    }

    func toggle(itemID: UUID, in tripID: UUID) {
        guard
            let tripIndex = index(of: tripID),
            let itemIndex = trips[tripIndex].items.firstIndex(where: { $0.id == itemID })
        else { return }
        trips[tripIndex].items[itemIndex].isDone.toggle()
        save()
    }

    func deleteTrips(at offsets: IndexSet) {
        trips.remove(atOffsets: offsets)
        save()
    }

    private func index(of id: UUID) -> Int? {
        trips.firstIndex { $0.id == id }
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(trips), forKey: key)
    }
}
