# Exnes

Exnes is a responsive Flutter trading simulator for Android and iOS. It includes
a compact demo account dashboard with USD/UGX display, simulated deposit,
withdrawal, transfer and trade actions, forex/metals/crypto/index markets,
interactive candlestick charts, market insights, an economic calendar,
open/pending/closed positions, portfolio performance, and transaction history.
The default interface uses a #121212 charcoal background, #1E1E1E cards, gold
accents, and an optional light appearance.

All balances, prices, exchange rates, calendar entries, holdings, and
transactions are illustrative demo data. Actions only update local simulator
state; the app does not connect to a broker, paid market-data service, or real
payment/financial transaction provider. This project is for interface
exploration and educational practice, not financial advice.

## Run locally

```sh
flutter pub get
flutter run
```

## Validate

```sh
flutter analyze
flutter test
```

## Source structure

```
lib/
  main.dart     # Application entry point (also exports ExnesApp)
  app.dart      # Root widget and light/dark theme configuration
  pages/        # Navigation shell and individual feature screens
  components/   # Reusable cards, rows, sheets, charts and controls
  models/       # Market, trade, position and demo-money data types
  utils/        # Color palette, price/money formatting and status labels
```

The app is still a local trading simulator. No real money, live market feed,
broker integration or financial service is connected.
