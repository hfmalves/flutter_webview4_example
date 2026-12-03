# Flutter WebView

Projeto Flutter para abrir páginas web dentro de uma app Android ou iOS. Estou a usar esta base para desenvolver a minha própria app e adaptar o conteúdo e a navegação ao que o projeto precisar.

## Executar localmente

Usa Flutter com Dart 3.10 ou superior, abaixo da versão 4, e um emulador ou dispositivo Android. A configuração Android usa Gradle 9.5 e Java 25. Para executar em iOS, usa macOS com Xcode e um simulador ou dispositivo iOS.

A partir da raiz do projeto, instala as dependências e inicia a app.

```sh
flutter pub get
flutter run
```

## Personalizar a app

- [lib/main.dart](lib/main.dart) define o título e o tema da aplicação.
- [lib/webview_page.dart](lib/webview_page.dart) configura a WebView com o pacote `webview_flutter`. Altera o URL em `loadRequest` para escolher a página inicial e o texto em `AppBar` para mudar o título do ecrã.
- O mesmo ficheiro define as regras de navegação em `onNavigationRequest`. O exemplo atual bloqueia links que começam por `https://www.youtube.com/`.

## Créditos

O ponto de partida foi o exemplo Flutter WebView 4.0 de Bahri (Code with Bahri).
