# rickandmortyapi

- Para executar: use o comando `flutter run` no diretório do projeto.
- Para testes: use o comando `flutter test` no diretório do projeto.
- Gerenciamento de estado: uso de Cubit (flutter_bloc) para controlar estados de telas e lógica.
- Requisições: tratadas como micro serviços, separando camadas e responsabilidades.
- Armazenamento local: SharedPreferences para persistência de favoritos e dados offline.
- Organização do projeto:
  - Padrões normalmente utilizados: Modules e MVC, com nomeação por funcionalidade.
  - Nesta aplicação: seguido o padrão sugerido na documentação, mantendo a nomeação usual minha.
- Componentização:
  - Reutilização de componentes em múltiplas telas.
  - Agrupamento das lógicas a partir das pages, não dos components.
- Desafios técnicos:
  - Armazenamento dos favoritos no shared preferences inicialmente, foi vinculado com o id dos usuários. Mas ao longo do processo optei por amazenar todos os dados dos usuários em json, ja que a requisição não entrega os dados de todos os personagens em uma so requisição. 
  - A partir disso criei uma validação para que em caso de erro em network, o usuário seja levado para pagina de favoritos por funcionar de maneira offline.
- Pós commit v1.0.0:
  - Inserido uso de IA para aprimorar tratamento de erros.
  - Suporte e auxílio de IA na construção dos testes automatizados (unitários e widgets).

Flutter 3.27.1 • channel stable • https://github.com/flutter/flutter.git
Framework • revision 17025dd882 (12 months ago) • 2024-12-17 03:23:09 +0900
Engine • revision cb4b5fff73
Tools • Dart 3.6.0 • DevTools 2.40.2

[✓] Flutter (Channel stable, 3.27.1, on macOS
    12.7.6 21H1320 darwin-x64, locale en-BR)
[✓] Android toolchain - develop for Android
    devices (Android SDK version 34.0.0)
[!] Xcode - develop for iOS and macOS (Xcode
    14.0)
    ! Flutter recommends a minimum Xcode
      version of 15.
      Download the latest version or update
      via the Mac App Store.
[✓] Chrome - develop for the web
[✓] Android Studio (version 2022.3)
[✓] VS Code (version 1.98.2)
[✓] Connected device (3 available)
[✓] Network resources
