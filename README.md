# LY Transfer

A demo money transfer app for Android, built with Flutter. It runs entirely on mock data and is not connected to any bank.

## Features

- Sign in with form validation and clear error messages
- Look up a recipient by Libyan IBAN, as a person or a company
- Send money, with checks on the balance and the 5,000 LYD limit per transfer
- Search saved beneficiaries by name or IBAN
- See past transfers, with pull to refresh

## Screenshots

| Sign in | Transfer | Send | History |
| --- | --- | --- | --- |
| <img src="docs/screenshots/login.png" width="200" alt="Sign in form"> | <img src="docs/screenshots/transfer.png" width="200" alt="Choosing a person or company and entering an IBAN"> | <img src="docs/screenshots/send.png" width="200" alt="Sending 100 LYD to a recipient"> | <img src="docs/screenshots/history.png" width="200" alt="List of past transfers"> |

## Tech stack

- **Flutter** and **Dart**
- **Riverpod** for state management and dependency injection
- **Dio** for requests, with an interceptor that plays the part of the server

## Architecture

The app follows MVVM. Each layer only talks to the one below it:

```text
views  ->  viewmodels  ->  repositories  ->  Dio  ->  MockInterceptor
```

- `views`: screens and widgets
- `viewmodels`: state, validation and user actions
- `repositories`: requests, and turning JSON into models
- `core/network`: the Dio client, error mapping and the mock server

`MockInterceptor` answers every request before it reaches the network. To use a real API, remove it and set `baseUrl` in `dio_client.dart`.

## Run it

You need Flutter 3.47 or later.

```bash
flutter pub get
flutter run
```

Sign in with one of the demo accounts:

| Username | Password |
| --- | --- |
| `mohamed` | `123456` |
| `sara` | `654321` |

IBANs to try:

| Type | IBAN |
| --- | --- |
| Person | `LY10002048000020100120401` |
| Company | `LY10002048000020100120501` |

## Tests

```bash
flutter test
```

The tests cover sign in, IBAN and amount checks, and that a transfer lowers the balance and appears in the history.

## Limits

Balances and transfers are kept in memory, so they reset when the app restarts.
