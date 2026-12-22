# Pulse Mobile

A Flutter survey app with registration, authenticated voting, editable results and a self-contained practice mode.

## Run locally

Requires Flutter 3.50 with Dart 3.14 or a compatible stable SDK.

```sh
flutter pub get
flutter analyze
flutter test
flutter build web
flutter run -d chrome
```

Use the built-in practice session or connect to [the survey API](https://github.com/demetriusvasconcelosdev/clean-node-api) with `flutter run --dart-define=SURVEY_API=https://your-host.example/api`. The URL is public build configuration. Sessions exist only in memory.

The UI depends on a survey interface. Practice data and REST implement the same voting contract. Tests exercise expiry, vote replacement and the guest journey. For a disposable loopback server seeded with at least one survey, run `SURVEY_API=http://127.0.0.1:5050/api dart run tool/verify_api.dart`. It creates a temporary account and changes a vote.

## Native runners

Run `sh tool/platforms.sh` once from a clean checkout to generate local Android and iOS projects with your installed Flutter SDK. Then run `flutter run` on a configured device. The script refuses to overwrite existing runners. Android builds require the Android SDK. iOS builds require Xcode on macOS. Customize bundle IDs, icons and signing before distribution.

<!-- fluxo -->
## Fluxo da aplicação

Abra **Try the demo**, escolha a primeira enquete e toque em Wednesday. A tela destaca o voto e mostra a distribuição das respostas. A sessão de demonstração usa dados locais e descarta os votos ao sair.

_Capturas da versão Flutter Web em uma janela de 390 × 844 pixels._

| Modo de demonstração | Enquetes da equipe | Escolha do dia | Resultado com o voto em destaque |
| --- | --- | --- | --- |
| <img src="docs/fluxo/1.png" width="310" alt="Modo de demonstração"> | <img src="docs/fluxo/2.png" width="310" alt="Enquetes da equipe"> | <img src="docs/fluxo/3.png" width="310" alt="Escolha do dia"> | <img src="docs/fluxo/4.png" width="310" alt="Resultado com o voto em destaque"> |
<!-- /fluxo -->
