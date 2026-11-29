# Portal UNISA (TCC)

Aplicativo mobile em Flutter que funciona como uma "casca nativa" (WebView
aprimorado) para o portal acadêmico da UNISA. O objetivo é corrigir problemas
de usabilidade do aplicativo oficial (navegação, rotação de tela, mensagens de
erro, vídeos) **sem alterar o sistema da instituição**.

> **Aviso:** projeto acadêmico, desenvolvido como Trabalho de Conclusão de Curso.
> **Não é um aplicativo oficial** e não tem vínculo com a UNISA. Todo o conteúdo
> exibido pertence à instituição e é carregado diretamente do portal oficial.

## Privacidade (LGPD)

- O app **não armazena, lê nem intercepta** login e senha.
- Não injeta JavaScript para capturar dados de formulários.
- Os cookies de sessão ficam apenas no armazenamento padrão do WebView.
- O log de navegação existe só em modo debug e omite parâmetros de URL, que
  podem conter tokens.

## Requisitos

- Flutter estável (testado com 3.44) e Dart 3
- Android 8.0 (API 26) ou superior
- Android Studio ou IntelliJ, com um emulador ou celular físico

## Como executar

```bash
flutter pub get
flutter run
```

## Como gerar o APK de release

1. Crie uma chave de assinatura (fora da pasta do projeto) com o `keytool` do JDK.
2. Copie `android/key.properties.example` para `android/key.properties` e
   preencha a senha e o caminho da chave. Esse arquivo não é enviado ao Git.
3. Gere o APK:

```bash
flutter build apk --release
```

O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk`.

> **Windows:** se o projeto estiver numa unidade diferente do cache do Flutter
> (ex.: projeto em `D:` e cache em `C:`), o build do Android exige
> `kotlin.incremental=false` em `android/gradle.properties`, linha que já
> está incluída.

## Estrutura

```
lib/
  main.dart            inicialização de plataforma
  app.dart             MaterialApp: tema e rotas
  core/                configurações, tema e rotas
  services/            conectividade e abertura de links
  features/
    portal/            tela do WebView, controller e widgets
    error/             telas de erro
    menu/              menu nativo com atalhos
```

## Dependências principais

| Pacote | Uso |
|---|---|
| flutter_inappwebview 6.2.0-beta.3 | WebView (beta: a versão estável não compila com o AGP 9) |
| connectivity_plus 7.3.1 | Detecção de ausência de internet |
| url_launcher 6.3.2 | Abertura de links externos (Zoom, navegador, telefone, e-mail) |
| provider 6.1.5+1 | Gerenciamento de estado com ChangeNotifier |
| flutter_localizations | Textos do Flutter em português |

## Convenção de commits

[Conventional Commits](https://www.conventionalcommits.org/pt-br/), em
português, citando o requisito quando houver:

```
feat(portal): adiciona barra de progresso (RF04)
fix(portal): intercepta botão voltar (BUG-01, RF01)
```
