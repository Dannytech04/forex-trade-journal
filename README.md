# DIZZZY Forex Trade Journal (Flutter Mobile App)

**[Download Android APK (v1.0.0)](https://github.com/Dannytech04/forex-trade-journal/releases/latest)**

A cross-platform Flutter companion mobile application that synchronizes live trading records from a Python **FastAPI** backend, caches data locally in **SQLite** for offline viewing, and provides an instant **Demo Mode** for standalone evaluation.

## Key Features
- **Live FastAPI REST Sync:** Connects to `GET /trades` over HTTP, parses paginated JSON payloads, and updates records without duplication.
- **Offline SQLite Cache + Demo Mode:** Automatically falls back to cached SQLite trades when the server is unreachable and includes built-in sample data for standalone testing.
- **Trading Performance Analytics:** Computes real-time Net Profit/Loss, Win Rate (%), Profit Factor, and Gross Profit vs. Gross Loss.
- **Trade History & Execution Breakdown:** Search by symbol, position ID, or setup notes, filter by `ALL` / `WIN` / `LOSS`, and inspect full entry/exit details.
- **Material 3 Light & Dark Themes:** Persistent theme and connection settings via `shared_preferences`.

## Tech Stack
- **Framework:** Flutter & Dart (Material 3)
- **Networking:** `http` REST client with timeout and offline fallback handling
- **Local Persistence:** `sqflite` & `shared_preferences`
- **Testing:** `flutter_test` & `http/testing` (`MockClient`) unit and widget tests