# Notifyloop — Implementation Plan

## 1. Goal

**Statement:** Notifyloop helps event service providers manage client bookings, record advance
payments, and track outstanding balances and due dates.

**Outcome:** Providers can manage bookings, view event dates, record payments, and identify
balances due soon or overdue.

The app is a local-first Flutter application for Android and Web with no login, no backend and
no network requirement. All data stays on the device/browser.

---

## 2. Screens and bottom navigation

Bottom navigation (4 destinations):

| Tab | Screen | Purpose |
|---|---|---|
| Dashboard | `DashboardScreen` | Totals (outstanding, collected, due soon, overdue), upcoming events, due/overdue alert lists |
| Bookings | `BookingsScreen` | Searchable/filterable booking list; add, edit and open bookings |
| Payments | `PaymentsScreen` | Ledger of all recorded payments across bookings; filter and review |
| Clients | `ClientsScreen` | Clients derived from bookings with total outstanding and quick booking filter |

Pushed / modal screens:

| Screen | Purpose |
|---|---|
| `BookingFormScreen` | Create or edit a booking: client, event type/title, event date, venue, total amount, due date, notes |
| `BookingDetailScreen` | Booking summary, computed balance, status, payment history, quick actions (record payment, edit, delete) |
| `RecordPaymentSheet` | Record an advance/installment/final payment against a booking with method, date, amount and note |
| `SettingsScreen` | Light / dark / system theme toggle, load demo data, clear all local data |

---

## 3. Data model and local persistence (offline-first)

All money is stored as integer minor units (paise) to avoid floating-point errors. Default
currency display is INR (₹). IDs are generated locally from timestamp + counter (no server).

### Models

- **Client:** `id`, `name`, `phone`, `email`, `createdAt`
- **Booking:** `id`, `clientId`, `title`, `eventType`, `eventDate`, `venue`, `totalAmount`,
  `dueDate`, `notes`, `createdAt`, `updatedAt`
- **Payment:** `id`, `bookingId`, `amount`, `paidOn`, `method` (cash / upi / card / bank / other),
  `kind` (advance / installment / final), `note`, `createdAt`

### Derived values (never stored stale)

- `paidTotal(bookingId)` = sum of payments for the booking.
- `balance(bookingId)` = `totalAmount` − `paidTotal`.
- Booking status:
  - `paid` — balance ≤ 0
  - `overdue` — balance > 0 and `dueDate` < today
  - `dueSoon` — balance > 0 and today ≤ `dueDate` ≤ today + 7 days
  - `upcoming` — balance > 0 and `dueDate` > today + 7 days

### Persistence

- `shared_preferences` storing JSON snapshots (`clients`, `bookings`, `payments`,
  `themeMode`, `seeded`) under a versioned key (`notifyloop.v1.*`). Works on Android and Web.
- `AppRepository` abstraction with `LocalRepository` implementation; `AppStore`
  (`ChangeNotifier`) exposes immutable state and actions. Every mutation saves immediately,
  so the app works fully offline and survives reloads.
- First launch seeds realistic demo bookings/payments so the dashboard and screenshots are
  meaningful; Settings can reset to empty or reload demo data.
- Repository parse failures fall back to empty state (never crash on corrupt local JSON).

---

## 4. Theme and folder structure

**Theme:** Material 3 (`useMaterial3: true`), seeded color scheme, light + dark themes,
`ThemeMode.system` by default with user override persisted. Cards with rounded corners,
clear status color chips (green paid, amber due soon, red overdue, blue upcoming), large
readable balances, bottom navigation with `NavigationBar`.

### `lib/` structure

```
lib/
  main.dart
  app.dart
  core/
    theme/app_theme.dart
    utils/formatters.dart        # currency + date formatting, status labels
  data/
    models/
      client.dart
      booking.dart
      payment.dart
      booking_status.dart
    repositories/
      app_repository.dart        # interface + in-memory fake for tests
      local_repository.dart      # SharedPreferences JSON implementation
    seed/demo_data.dart
  state/app_store.dart           # ChangeNotifier: CRUD, payments, theme, derived totals
  features/
    dashboard/dashboard_screen.dart
    bookings/
      bookings_screen.dart
      booking_form_screen.dart
      booking_detail_screen.dart
      widgets/booking_card.dart
    payments/
      payments_screen.dart
      record_payment_sheet.dart
    clients/clients_screen.dart
    settings/settings_screen.dart
  widgets/
    balance_summary_card.dart
    status_chip.dart
    empty_state.dart
    booking_picker.dart
```

```
test/
  booking_status_test.dart
  app_store_test.dart
  formatters_test.dart
  widget_smoke_test.dart
```

### Dependencies

- `shared_preferences` — local JSON persistence on Android + Web
- `intl` — currency and date formatting
- No network, auth or backend packages.

---

## 5. Milestones

Each milestone is a compiling, testable, commit-ready increment. Each ends with:
`flutter analyze` (0 issues/errors), `flutter test` (all pass), a real Chrome screenshot in
`assets/screenshots/`, and the 2-commit changelog workflow.

| Milestone | What it delivers | Screenshot produced |
|---|---|---|
| **M1 — Foundation, theme, shell & dashboard** | `flutter create` project, dependencies, Material 3 light/dark theme, models, status/balance logic, local JSON repository with seed data, `AppStore`, bottom navigation shell, Dashboard with totals + due-soon/overdue/upcoming lists | `assets/screenshots/01-dashboard.png` |
| **M2 — Bookings list & booking form** | Bookings tab with search and status filter chips, booking cards (client, event date, balance, status), add/edit form with validation, delete from detail/list, empty state | `assets/screenshots/02-bookings.png` |
| **M3 — Booking detail & record payment** | Booking detail with event info, balance breakdown, payment history; record advance/installment/final payment sheet with amount validation (no overpayment beyond balance warning), delete booking; dashboard updates live | `assets/screenshots/03-booking-detail.png` |
| **M4 — Payments ledger** | Payments tab listing all payments newest first, totals/filters by method or kind and search, links to booking, record payment shortcut from the ledger | `assets/screenshots/04-payments.png` |
| **M5 — Clients, settings & data controls** | Clients tab aggregating outstanding/paid per client with drill-in to their bookings; Settings screen with theme mode toggle, load demo data, clear all data; corrupt-storage fallback | `assets/screenshots/05-clients.png` |
| **M6 — Insights, polish & dark mode** | Dashboard aging/insight strip (collected vs outstanding, due this week), consistent empty/loading states, accessibility labels, dark-theme screenshot, expanded unit/widget tests for edge cases (overdue boundaries, partial/full payments, zero totals) | `assets/screenshots/06-settings-dark.png` |

### Verification per milestone

1. `flutter analyze` → 0 issues (report real output).
2. `flutter test` → all tests pass (report real output).
3. Run `flutter run -d chrome --web-port=8080`, keep Chrome focused/maximized, capture ONE
   real screenshot with the provided PowerShell screen-capture snippet. If capture fails,
   write `screenshot not captured` — never fabricate or reuse an older image.
4. Checkpoint: list changed files, propose commit message, wait for user reply, then commit via
   `commit-progression-changelog-builder` (primary commit + `docs(changelog)` commit + push).

### Commit count tracking

| Stage | Commits (2 per checkpoint) |
|---|---|
| Initial commit + Step 1 baseline (done) | 1 + 2 = 3 |
| Step 2 — implementation plan | 2 |
| Step 3 — Flutter scaffold & first push | 2 |
| M1–M6 | 12 |
| Step 5 — release artifacts & final report | 2 |
| **Total** | **21** (target ≥ 20, no empty/no-op commits) |

---

## 6. Risks / open questions

- **Android SDK absent in the audit:** `adb` was missing and `ANDROID_HOME` / `ANDROID_SDK_ROOT`
  were unset. Web development, analyze and tests are unaffected. Step 5 `flutter build apk`
  and `flutter build appbundle` may fail unless an Android SDK is installed/configured; if so,
  the real error will be reported and no artifacts will be invented.
- **Screenshot capture:** requires a visible, focused, maximized Chrome window on the primary
  display; `flutter run` blocks, so it will be run in the background and the capture taken once
  the app is loaded. Failure is reported as `screenshot not captured`.
- **Keylogger:** `check.ps1` reported `BUILT no` and `RUNNING no`, so session logs may not exist;
  the changelog will state that honestly or the user can start it with `build.ps1` + `run.ps1`.
- **Assumptions to confirm (can be changed):**
  - Currency is INR (₹) with Indian date formatting.
  - "Due soon" means due within 7 days inclusive.
  - Clients are created inline with a booking (no separate client CRUD screen required).
  - Deleting a booking also removes its payments after confirmation.
- **Web storage:** `shared_preferences` on web uses browser localStorage per origin; clearing
  site data resets the app (intended offline-first behaviour).
