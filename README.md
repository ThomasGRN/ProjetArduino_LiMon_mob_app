# projet_arduino

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.




%%%%%%%%%%%%% ARCHITECTURE %%%%%%%%%%%%%
clean architecture feature based.
presentation --> UI et états
domain --> métier pur, le coeur de l'app
    entities : la forme de données pur (les classes entitées qui sont fixes)
    services : http, stockage, capteurs
    repositories : interfaces
data --> implémentation technique, comment les données arrivent
    models : la forme de données techniques (les classes entitées qui dépendent des API par exemple)
    repositories : implémentation des interfaces
