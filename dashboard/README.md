# Library dashboard (Flutter Web)

Dashboard for the library owner: Overview, Orders (change status), Add Book (soon).

## Run

```bash
cd dashboard
flutter pub get

# 1) with the real backend (Laravel running on http://127.0.0.1:8000)
flutter run -d chrome

# backend on another address
flutter run -d chrome --dart-define=API_URL=http://192.168.1.5:8000/api

# 2) with fake data (no server needed, any login works)
flutter run -d chrome --dart-define=USE_MOCK=true
```

Log in with an **owner** account (`role = owner`). Borrower accounts are rejected.

## Structure

```
lib/
  core/      network (Dio client), storage (token), theme, shared widgets
  features/
    auth/      login, owner check, session restore
    shell/     sidebar + navigation
    orders/    orders table, filter, order details, change status
    overview/  stats cards, top books, orders by status
```

Each feature has `data/` (models + repositories: `Api...` and `Mock...`),
`bloc/` and `ui/`.
