
 SpendWise – Reactive Personal Finance Tracker

SpendWise is a modular, high-performance personal finance tracking mobile application built with Flutter. It utilizes a state-driven Model-View-Controller (MVC) architecture to deliver fluid, real-time balance calculations, local storage persistence, and dynamic user experience patterns.

This project was built to demonstrate proficiency in responsive UI state syncs, local disk memory caching pipelines, and structural loose-coupling separation principles.

## 📱 Features & Core Mechanics

- **Reactive State Architecture:** Employs GetX streams (`.obs`) to broadcast real-time data modifications directly across decoupled layout views without calling manual re-renders (`setState`).
- **Dynamic Ledger Metrics:** Automated runtime computation of Total Wallet Balances, Net Profits, and Aggregated Expense categories via localized Dart getter properties.
- **Transactional Lifecycle Security:** Implements data safety shields via custom confirmation dialog popups intercepting both mechanical button taps and fluid swipe-to-delete input gestures.
- **Local Disk Cache Persistence:** Built on `GetStorage` to execute asynchronous file-system cache operations during lifecycle state initialization (`onInit`).
- **Graceful Fault-Tolerant UX:** Gracefully displays customized empty state placeholder nodes to guide first-time application cold starts cleanly.

---

## 🏛️ Architectural Blueprint

The application is structured explicitly under the decoupled **Model-View-Controller (MVC)** engineering design pattern. This isolates structural layouts from business computation formulas, facilitating simple codebase scaling and automated test compilation.



### Codebase Directory Layout

```text
lib/
├── models/
│   └── transaction_model.dart       # Pure Data blueprints & Serializers (JSON Mapping)
├── controllers/
│   └── expense_controller.dart     # Business logic computation hub & State engine
├── views/
│   ├── dashboard_screen.dart       # Main UI frame using Obx streams
│   ├── add_transaction_screen.dart # Input form capturing validated values
│   └── widgets/                    # Isolated micro-layout view layers
│       ├── balance_card.dart       # Financial balance display block
│       └── transaction_tile.dart   # Individual history row component
└── main.dart                       # Engine boots, driver loads, and root wrapper setup