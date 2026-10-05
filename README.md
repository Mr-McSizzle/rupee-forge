# RupeeForge

**Flutter fintech prototype exploring a unified UPI / e₹ wallet experience, offline-payment UX, and financial insights.**

RupeeForge is a mobile application prototype built around the idea of presenting conventional digital payments and CBDC-style wallet flows through one interface.

> Prototype only. This repository does not connect to official RBI e₹ infrastructure or production UPI rails unless separately configured. Several payment and offline-security flows are explicitly mocked for development.

## What is implemented

- Flutter mobile application
- UPI and e₹-style wallet balances in shared application state
- Authentication and onboarding flows
- Dashboard and payment interfaces
- Financial-insights views
- Merchant / consumer mode switching
- Profile and perks screens
- Multi-language support for English, Hindi, and Kannada
- Firebase / Firestore integration points
- NFC-based offline-payment prototype

## Offline-payment experiment

The repository includes an `offline_pay_screen.dart` flow that:

1. Opens an NFC session when available.
2. Generates a development token payload.
3. Applies a local signature check.
4. Tracks used tokens locally to demonstrate double-spend detection.
5. Updates a mock offline balance and represents the transaction as queued for later synchronization.

This is a **simulation of the UX and control flow**, not a real CBDC offline-payment protocol or hardware-security implementation.

## Architecture

```text
Flutter UI
   ↓
Provider application state
   ↓
service layer / Firebase integration
   ↓
wallet, payment, insight, and offline-flow screens
```

## Technology

- Flutter / Dart
- Provider
- Firebase Auth / Firestore
- NFC Manager
- SQLite
- HTTP services
- SHA-256 utilities
- PDF / printing support

## Run locally

```bash
flutter pub get
flutter run
```

Firebase-backed functionality requires valid project configuration.

## Status

Fintech application prototype focused on payment UX, offline-flow experimentation, and the product design questions around interoperable digital-money interfaces.