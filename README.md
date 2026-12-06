# MetroDrop

> Logistics and delivery dispatch — Flutter client + PHP API.

`Flutter` · `Dart` · `PHP 8.3` · `MySQL`

---

## Overview

MetroDrop handles last-mile delivery: customers create a delivery, riders accept and progress it, and the
backend tracks state and fares. The rider app is Flutter; the API is PHP with a separately deployed
dispatch service.

## Features

- Delivery creation with fare calculation
- Rider acceptance and status progression
- Wallet and payment handling (Paystack)
- Flutter client for riders
- Deployment recipe for the PHP API

## Tech Stack

- Flutter
- Dart
- PHP 8.3
- MySQL

## Project Structure

```
metrodrop/
├── frontend/` — Flutter app
├── `backend/` — PHP API
├── `.github/` — deploy recipe and CI
```

## Getting Started

```bash
git clone https://github.com/codebyhweb/metrodrop
```

```
cd backend && cp .env.example .env && composer install && php artisan migrate
```

```
cd frontend && flutter pub get && flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

## Configuration

Secrets are never committed. Copy `.env.example` to `.env` and supply your own values.

Payment and API keys are read from `--dart-define` values and environment variables — never hardcoded.

## License

MIT — see [LICENSE](LICENSE).

---

Built by [CodeByHWeb](https://github.com/codebyhweb).
