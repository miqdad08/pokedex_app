# Pokédex App — Technical Test SEAL

Aplikasi Flutter yang menampilkan daftar Pokémon (nama + detail URL) dari [PokeAPI](https://pokeapi.co/), dibangun dengan Clean Architecture.

## Screenshot

| List | Detail: Tentang | Detail: Evolusi |
| :---: | :---: | :---: |
| ![Daftar Pokémon](docs/screenshots/list.png) | ![Detail Pokémon, tab Tentang](docs/screenshots/detail_about.png) | ![Detail Pokémon, tab Evolusi](docs/screenshots/detail_evolution.png) |
| Nama, detail URL, pencarian, filter tipe | Genus, deskripsi, tinggi, berat, abilities | Rantai evolusi dengan level |

## Fitur

- List Pokémon (nama + detail URL) dengan infinite scroll dan pull to refresh
- Pencarian nama (lokal) dan filter per tipe
- Halaman detail: gambar, tipe, tinggi, berat, abilities, base stats, dan rantai evolusi
- Loading shimmer, error state dengan tombol coba lagi, dan empty state

## Endpoint yang dipakai

| Endpoint | Untuk |
| --- | --- |
| `GET /pokemon?offset=&limit=` | List + pagination |
| `GET /type/{name}` | Filter tipe |
| `GET /pokemon/{id}` | Detail, stats, abilities |
| `GET /pokemon-species/{id}` | Genus dan deskripsi |
| `GET /evolution-chain/{id}` | Tab evolusi |

Gambar di list diambil dari repo [PokeAPI/sprites](https://github.com/PokeAPI/sprites) (`official-artwork/{id}.png`), dengan id dari detail URL. Jadi list tidak perlu request detail satu per satu.

## Arsitektur

```
lib/
├─ core/          # constants, DI, error, network, routes (go_router), theme, utils
└─ features/pokemon/
   ├─ domain/       # entities, repository (kontrak), use cases — Dart murni
   ├─ data/         # models, remote datasource (Dio), repository impl
   └─ presentation/ # bloc (bloc, event, state), pages, widgets
```

Alur: UI → (event) → Bloc → UseCase → Repository → RemoteDataSource → PokeAPI.
Error dari Dio diubah jadi `Failure` di repository dan dikembalikan sebagai `Either<Failure, T>`.

## Tech stack

flutter_bloc, bloc_concurrency, go_router, dio, get_it, fpdart, equatable, cached_network_image, shimmer, google_fonts, bloc_test, mocktail.

## Cara menjalankan

```bash
flutter pub get
flutter run
flutter test
```

## Build APK

```bash
flutter build apk --release
```