# APU People Scraper — Flutter App

Scrapes **azimpremjiuniversity.edu.in/people** (all paginated pages) and generates a formatted PDF containing each member's **name, location, interests, and photo**.

## Project Structure

```
university_scraper/
├── lib/
│   └── main.dart        ← All app code (scraper + PDF builder + UI)
├── pubspec.yaml
└── README.md
```

## How to Run

### 1. Prerequisites
- Flutter SDK ≥ 3.0 installed
- Android emulator / physical device OR iOS simulator

### 2. Install dependencies
```bash
cd university_scraper
flutter pub get
```

### 3. Run
```bash
flutter run
```

### 4. Use the app
1. Toggle **"Include photos"** if you want the extra-credit photos in the PDF (on by default).
2. Tap **"Scrape & Generate PDF"**.
3. The app fetches every paginated page, parses members, downloads photos, and builds the PDF.
4. Tap **"Open PDF"** to view it.

The PDF is saved to the app's documents directory (shown in the status box).

## Dependencies

| Package | Purpose |
|---------|---------|
| `http` | HTTP requests to fetch HTML pages & images |
| `html` | HTML parser to extract member data |
| `pdf` | PDF generation |
| `path_provider` | Get device documents directory |
| `open_filex` | Open the generated PDF |

## Code Overview (`lib/main.dart`)

| Class | Role |
|-------|------|
| `Member` | Data model: name, location, interests, photoUrl |
| `APUScraper` | Fetches all pages, parses HTML cards, downloads images |
| `PdfBuilder` | Builds a multi-page PDF with title page + member cards |
| `HomePage` | Flutter UI — button, status display, open-PDF button |

## Notes

- The scraper uses a 300 ms polite delay between page fetches.
- If the university site changes its HTML structure, update the CSS selectors in `APUScraper._parseMembers()` and `APUScraper._parseCard()`.
- Internet permission is declared in `android/app/src/main/AndroidManifest.xml`.
