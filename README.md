# Keramik Dinoyo Mobile

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Architecture

The app separates feature business rules from data access and Flutter screens:

- `lib/features/<feature>/domain` contains entities, repository contracts,
  and use cases.
- `lib/features/<feature>/data` contains repository implementations and
  external data sources.
- `lib/screens` contains the presentation layer.
- `lib/app/app_dependencies.dart` is the composition root that creates
  implementations and injects use cases into the presentation layer.
- `lib/core` contains shared infrastructure and utilities.

The authentication feature uses remote and local data sources behind an
`AuthRepository`. The product feature currently uses a static repository as
its data source; it can be replaced with an API-backed implementation without
changing the screens or domain contract.
