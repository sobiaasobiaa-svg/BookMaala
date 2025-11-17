import SwiftUI

// 📚 MODEL
struct Book: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let imageName: String
    let rtfFileName: String
}

// 🚀 **MAIN ENTRY POINT — Splash + App**
struct ContentView: View {
    @State private var showMainView = false
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0.0
    
    @State private var books = [
        Book(title: "Maala", imageName: "maala", rtfFileName: "maala"),
        Book(title: "Namal", imageName: "namal", rtfFileName: "namal"),
        Book(title: "Mushaf", imageName: "mushaf", rtfFileName: "mushaf"),
        Book(title: "Quramka Taj Mehal", imageName: "quramkatajmehal", rtfFileName: "quramkatajmehal")
    ]
    
    @State private var favorites: [Book] = []
    
    var body: some View {
        ZStack {
            
            // ✅ AFTER SPLASH: SHOW MAIN TAB VIEW
            if showMainView {
                MainTabView(books: $books, favorites: $favorites)
            } else {
                // ✅ SPLASH SCREEN
                ZStack {
                    Color.white
                        .ignoresSafeArea()   // ← Pure white background
                    
                    VStack(spacing: 20) {
                        Image("appLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 170)
                            .scaleEffect(logoScale)
                            .opacity(logoOpacity)

                        Text("Raqs-e-Qalam")
                            .font(.largeTitle.bold())
                            .foregroundColor(.brown)
                            .opacity(logoOpacity)
                    }
                }

                .onAppear {
                    withAnimation(.easeOut(duration: 1.2)) {
                        logoScale = 1.0
                        logoOpacity = 1.0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation(.easeInOut(duration: 0.6)) {
                            showMainView = true
                        }
                    }
                }
            }
        }
    }
}

//
// MARK: - MAIN TAB VIEW
//
struct MainTabView: View {
    @Binding var books: [Book]
    @Binding var favorites: [Book]
    
    var body: some View {
        TabView {
            NavigationView {
                BookGridView(
                    title: "📚 Raqs-e-Qalam",
                    books: $books,
                    favorites: $favorites,
                    showFavoritesOnly: false
                )
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            
            NavigationView {
                BookGridView(
                    title: "❤️ My Favorites",
                    books: $books,
                    favorites: $favorites,
                    showFavoritesOnly: true
                )
            }
            .tabItem { Label("Favorites", systemImage: "heart.fill") }
        }
        .accentColor(.brown)
    }
}

//
// MARK: - BOOK GRID VIEW
//
struct BookGridView: View {
    var title: String
    @Binding var books: [Book]
    @Binding var favorites: [Book]
    var showFavoritesOnly: Bool
    
    var displayedBooks: [Book] {
        showFavoritesOnly ? favorites : books.filter { !favorites.contains($0) }
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.white, Color(red: 255/255, green: 248/255, blue: 238/255)],
                startPoint: .top,
                endPoint: .bottom)
                .ignoresSafeArea()
            
            if displayedBooks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: showFavoritesOnly ? "heart.slash" : "books.vertical")
                        .font(.system(size: 60))
                        .foregroundColor(.brown.opacity(0.4))
                    Text(showFavoritesOnly ? "No favorites yet" : "No more books")
                        .font(.headline)
                        .foregroundColor(.brown.opacity(0.7))
                }
                .padding(.top, 100)
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 25) {
                        ForEach(displayedBooks) { book in
                            ZStack(alignment: .topTrailing) {
                                NavigationLink(destination: ReaderView(book: book)) {
                                    VStack(spacing: 0) {
                                        if let uiImage = UIImage(named: book.imageName) {
                                            Image(uiImage: uiImage)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(height: 200)
                                                .cornerRadius(15)
                                        }
                                        
                                        Text(book.title)
                                            .font(.headline)
                                            .foregroundColor(.brown)
                                            .padding(.top, 8)
                                    }
                                }
                                
                                Button(action: {
                                    withAnimation {
                                        if favorites.contains(book) {
                                            favorites.removeAll { $0 == book }
                                        } else {
                                            favorites.append(book)
                                        }
                                    }
                                }) {
                                    Image(systemName: favorites.contains(book) ? "heart.fill" : "heart")
                                        .foregroundColor(favorites.contains(book) ? .red : .brown)
                                        .padding(8)
                                        .background(Color.white)
                                        .clipShape(Circle())
                                        .shadow(radius: 3)
                                        .padding(8)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle(title)
    }
}

//
// MARK: - RTF READER
//
struct ReaderView: View {
    let book: Book
    
    var body: some View {
        RTFTextView(rtfFileName: book.rtfFileName)
            .navigationTitle(book.title)
            .background(Color(red: 255/255, green: 252/255, blue: 240/255))
            .ignoresSafeArea()
    }
}

struct RTFTextView: UIViewRepresentable {
    let rtfFileName: String
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.isEditable = false
        textView.backgroundColor = .clear
        textView.textAlignment = .right
        textView.semanticContentAttribute = .forceRightToLeft
        textView.font = UIFont(name: "NotoNastaliqUrdu", size: 20)
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        guard let url = Bundle.main.url(forResource: rtfFileName, withExtension: "rtf"),
              let data = try? Data(contentsOf: url),
              let attributedString = try? NSAttributedString(
                data: data,
                options: [.documentType: NSAttributedString.DocumentType.rtf],
                documentAttributes: nil
              ) else {
            uiView.text = "Content not available."
            return
        }
        uiView.attributedText = attributedString
    }
}
