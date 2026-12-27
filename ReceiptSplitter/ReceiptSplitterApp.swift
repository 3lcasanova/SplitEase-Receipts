import SwiftUI

@main
struct ReceiptSplitterApp: App {
    @StateObject private var store = ReceiptStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: ReceiptStore

    var body: some View {
        NavigationStack(path: $store.path) {
            StartView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .people:
                        PeopleView()
                    case .items:
                        ItemsView()
                    case .totals:
                        TotalsView()
                    }
                }
        }
        .task { demo() }
    }

    private func demo() {
        guard let shot = ProcessInfo.processInfo.environment["SHOT"] else { return }
        func fill(_ title: String, _ names: [String], _ items: [(String, String)], _ tax: String) {
            store.startFresh()
            store.title = title
            store.people = names.enumerated().map { Person(colorIndex: $0.offset, name: $0.element) }
            store.items = items.map { LineItem(name: $0.0, price: $0.1) }
            store.tax = tax
            store.tip = .eighteen
            store.saveCurrentToHistoryIfMeaningful()
        }
        if store.history.isEmpty {
            fill("Cabin Weekend", ["Alex", "Sam", "Riley"], [("Groceries", "86.40"), ("Firewood", "24.00")], "9.10")
            fill("Team Lunch", ["Jordan", "Alex"], [("Poke bowls", "32.00"), ("Iced tea", "7.50")], "5.92")
            fill("Friday Dinner", ["Alex", "Sam", "Jordan", "Riley"], [("Margherita pizza", "18.00"), ("Truffle pasta", "24.50"), ("Caesar salad", "14.00"), ("Sparkling water", "8.00"), ("Tiramisu", "12.00")], "11.46")
        } else if let r = store.history.first(where: { $0.title == "Friday Dinner" }) {
            store.loadRecord(r, goTo: .totals)
        }
        switch shot {
        case "home": store.startFresh()
        case "people": store.path = [.people]
        case "items": store.path = [.people, .items]
        case "totals": store.path = [.people, .items, .totals]
        default: break
        }
    }
}
