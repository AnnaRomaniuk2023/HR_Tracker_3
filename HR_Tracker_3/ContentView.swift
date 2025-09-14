import SwiftUI

// Оновлена модель даних для кандидата
struct Candidate: Identifiable {
    let id = UUID()
    var name: String
    var position: String
    var status: String
    var notes: String
    var rating: Int = 0
    var linkedinURL: String = ""
}

// Перелік можливих статусів кандидата
enum CandidateStatus: String, CaseIterable {
    case new = "Новий"
    case interview = "Інтерв'ю"
    case testTask = "Тестове завдання"
    case offer = "Оффер"
    case hired = "Прийнятий"
    case rejected = "Відхилений"
}

// Головний екран: список кандидатів
struct ContentView: View {
    @State private var candidates = [
        Candidate(name: "Олена Коваль", position: "iOS Developer", status: "Інтерв'ю", notes: "Сильна технічна база.", rating: 4, linkedinURL: "https://linkedin.com/in/olena-koval"),
        Candidate(name: "Ігор Мельник", position: "Project Manager", status: "Тестове завдання", notes: "Комунікабельний, досвід управління командою.", rating: 5, linkedinURL: "https://linkedin.com/in/igor-melnik"),
        Candidate(name: "Марія Литвин", position: "UX/UI Designer", status: "Відхилений", notes: "Недостатньо досвіду.", rating: 2, linkedinURL: "")
    ]

    @State private var searchText = "" // Нова змінна для тексту пошуку
    
    // Обчислювана властивість для фільтрації списку
    var filteredCandidates: [Candidate] {
        if searchText.isEmpty {
            return candidates
        } else {
            // Фільтруємо за ключовими словами з булевими операторами
            let searchComponents = searchText.lowercased().split(separator: " ")
            return candidates.filter { candidate in
                let combinedText = "\(candidate.name.lowercased()) \(candidate.position.lowercased()) \(candidate.notes.lowercased())"
                
                // Проста імітація булевого пошуку (тільки AND)
                return searchComponents.allSatisfy { combinedText.contains($0) }
            }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Кандидати")) {
                    ForEach(filteredCandidates) { candidate in // Використовуємо відфільтрований список
                        NavigationLink(destination: CandidateDetailView(candidate: binding(for: candidate))) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(candidate.name).font(.headline)
                                    Text(candidate.position).font(.subheadline).foregroundColor(.gray)
                                    Text("Статус: \(candidate.status)").font(.callout)
                                        .foregroundColor(statusColor(for: candidate.status))
                                }
                                Spacer()
                                HStack(spacing: 0) {
                                    ForEach(0..<5) { star in
                                        Image(systemName: star < candidate.rating ? "star.fill" : "star")
                                            .foregroundColor(.yellow)
                                    }
                                }
                            }
                        }
                    }
                    .onDelete(perform: deleteItems)
                }
            }
            .navigationTitle("Трекер")
            .searchable(text: $searchText, prompt: "Булевий пошук") // Додаємо рядок пошуку
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: addCandidate) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
            }
        }
    }
    
    func statusColor(for status: String) -> Color {
        switch status {
        case CandidateStatus.interview.rawValue: return .blue
        case CandidateStatus.testTask.rawValue: return .orange
        case CandidateStatus.hired.rawValue: return .green
        case CandidateStatus.rejected.rawValue: return .red
        default: return .primary
        }
    }
    
    func deleteItems(at offsets: IndexSet) {
        candidates.remove(atOffsets: offsets)
    }
    
    func addCandidate() {
        let newCandidate = Candidate(name: "Новий кандидат", position: "Спеціаліст", status: "Новий", notes: "")
        candidates.append(newCandidate)
    }
    
    private func binding(for candidate: Candidate) -> Binding<Candidate> {
        guard let candidateIndex = candidates.firstIndex(where: { $0.id == candidate.id }) else {
            fatalError("Can't find candidate in array")
        }
        return $candidates[candidateIndex]
    }
}

// Екран для детальної інформації про кандидата (цей код не змінювався)
struct CandidateDetailView: View {
    @Binding var candidate: Candidate
    @Environment(\.openURL) var openURL
    
    var body: some View {
        Form {
            Section(header: Text("Основна інформація")) {
                TextField("Ім'я", text: $candidate.name)
                TextField("Посада", text: $candidate.position)
            }
            
            Section(header: Text("Статус")) {
                Picker("Змінити статус", selection: $candidate.status) {
                    ForEach(CandidateStatus.allCases, id: \.self) { status in
                        Text(status.rawValue).tag(status.rawValue)
                    }
                }
            }
            
            Section(header: Text("Нотатки")) {
                TextEditor(text: $candidate.notes)
                    .frame(height: 150)
            }
            
            Section(header: Text("AI-оцінка")) {
                VStack(alignment: .leading) {
                    Text("Оцініть кандидата від 1 до 5 зірок").font(.caption)
                    HStack {
                        ForEach(1..<6) { star in
                            Image(systemName: star <= candidate.rating ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                                .onTapGesture {
                                    candidate.rating = star
                                }
                        }
                    }
                }
            }

            Section(header: Text("Контакти")) {
                TextField("Профіль LinkedIn", text: $candidate.linkedinURL)
                    .textInputAutocapitalization(.never)
                
                if !candidate.linkedinURL.isEmpty {
                    Button(action: {
                        if let url = URL(string: candidate.linkedinURL) {
                            openURL(url)
                        }
                    }) {
                        HStack {
                            Image(systemName: "link")
                            Text("Відкрити профіль")
                        }
                    }
                }
            }
        }
        .navigationTitle(candidate.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ContentView()
}
