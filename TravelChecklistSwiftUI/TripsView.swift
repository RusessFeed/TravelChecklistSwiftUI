import SwiftUI

struct TripsView: View {
    @StateObject private var store = TripStore()
    @State private var showingNewTrip = false
    @State private var destination = ""
    @State private var date = Date.now

    var body: some View {
        NavigationStack {
            Group {
                if store.trips.isEmpty {
                    ContentUnavailableView(
                        "Поездок пока нет",
                        systemImage: "airplane",
                        description: Text("Создайте поездку и соберите вещи без спешки")
                    )
                } else {
                    List {
                        ForEach(store.trips) { trip in
                            NavigationLink(value: trip.id) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(trip.destination).font(.headline)
                                    Text(trip.date, style: .date)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    ProgressView(value: trip.progress)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete(perform: store.deleteTrips)
                    }
                }
            }
            .navigationTitle("Мои поездки")
            .navigationDestination(for: UUID.self) { tripID in
                TripDetailView(store: store, tripID: tripID)
            }
            .toolbar {
                Button("Новая поездка", systemImage: "plus") {
                    showingNewTrip = true
                }
            }
            .sheet(isPresented: $showingNewTrip) {
                NavigationStack {
                    Form {
                        TextField("Куда едем?", text: $destination)
                        DatePicker("Дата", selection: $date, displayedComponents: .date)
                    }
                    .navigationTitle("Новая поездка")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Отмена") { showingNewTrip = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Создать") {
                                store.addTrip(destination: destination, date: date)
                                destination = ""
                                date = .now
                                showingNewTrip = false
                            }
                            .disabled(destination.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                }
            }
        }
    }
}

private struct TripDetailView: View {
    @ObservedObject var store: TripStore
    let tripID: UUID
    @State private var newItem = ""

    private var trip: Trip? {
        store.trips.first { $0.id == tripID }
    }

    var body: some View {
        List {
            if let trip {
                Section("Готово \(Int(trip.progress * 100))%") {
                    ProgressView(value: trip.progress)
                }
                Section("Список") {
                    ForEach(trip.items) { item in
                        Button {
                            store.toggle(itemID: item.id, in: tripID)
                        } label: {
                            Label(
                                item.title,
                                systemImage: item.isDone ? "checkmark.circle.fill" : "circle"
                            )
                            .foregroundStyle(item.isDone ? .green : .primary)
                        }
                    }
                }
                Section("Добавить") {
                    HStack {
                        TextField("Новая вещь", text: $newItem)
                        Button("Добавить") {
                            let title = newItem.trimmingCharacters(in: .whitespaces)
                            if !title.isEmpty { store.addItem(title: title, to: tripID) }
                            newItem = ""
                        }
                    }
                }
            }
        }
        .navigationTitle(trip?.destination ?? "Поездка")
    }
}

#Preview {
    TripsView()
}
