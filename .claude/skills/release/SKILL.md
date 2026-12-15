---
name: release
description: Verifica se a versão atual do app está pronta para produção (Play Store e App Store), seguindo o RELEASE.md. Roda as verificações automáticas, revisa o código e a configuração e devolve um relatório com bloqueios, avisos e itens manuais. Use quando o usuário pedir /release ou quiser saber se pode publicar.
---

# /release — verificação antes de publicar

Objetivo: dizer ao usuário, em português, se a versão pode ir para produção. A fonte do roteiro é o `RELEASE.md` na raiz do repositório: leia-o primeiro.

## Regras

- **Só leitura.** Não edite arquivos, não faça commit, push, tag, deploy nem build de loja. Não rode o app (`flutter run`).
- Se o `flutter pub get` alterar o `pubspec.lock`, restaure com `git checkout -- pubspec.lock` e registre como aviso (versão do Flutter diferente).
- Não mostre conteúdo de `secrets.dart`, `key.properties`, chaves ou tokens: só diga se existem e se estão fora do git.
- Se algo não puder ser verificado pelo código (console do Firebase, lojas), coloque em "Itens manuais".
- As Functions são de outra equipe: se o problema estiver nelas, aponte e sugira o texto do pedido, sem alterá-las.

## Passos

1. **Contexto**: branch atual, `git status --short`, `version` do `pubspec.yaml` e a de `main` (`git show main:pubspec.yaml`). Compare: versão e build devem ter subido. Liste os commits `main..HEAD` (`git log --oneline main..HEAD`) para entender o que entra.

2. **Automáticos** (seção 2 do RELEASE.md):
   - `flutter pub get`
   - `flutter analyze` — separe erros, warnings e infos; compare os warnings com os de `main` se possível (warning novo = aviso; erro = bloqueio).
   - `flutter test`
   - `cd functions && npx tsc --noEmit`

3. **Coleções e API**:
   - Coleção de matérias do app (`collectionPath` em `lib/app/modules/news/data/provider/news_provider.dart`) × Functions (`grep -rn "collection(" functions/src`). Diferentes ou `news_test` = **bloqueio**.
   - Liste as Functions exportadas em `functions/src/main.ts` e as chamadas `httpsCallable(` no app; chamada sem Function correspondente = aviso (bloqueio se for fluxo essencial: envio de matérias, chaves, login).
   - `grep -rn "TODO(functions)" lib` — liste.
   - Acesso direto ao Firestore no app (`FirebaseFirestore`, `.collection(`) além do que o `CLAUDE.md` já lista como pendente = aviso.

4. **Compatibilidade** (`git diff main...HEAD`):
   - Arquivos `*.g.dart`, modelos Hive (`@HiveType`, `@HiveField`), `NewsModel.toJson`, `news_package_model.dart`, `public_key_package*.dart`, tipos de mensagem do handshake em `nearby_service.dart`, nomes de boxes em `hive_service.dart`. Qualquer mudança: explique o risco e confira se a versão MAIOR subiu.

5. **Segurança**:
   - `git ls-files | grep -iE "secrets.dart|key.properties|\.jks|firestore.rules|\.env"` deve vir vazio.
   - Nas mudanças, procure logs com `privateKey`/chave privada, e desativação de `verify`/assinatura.

6. **Padrões**:
   - Nas mudanças: `showDialog`, `Get.dialog`, `Get.snackbar`, `Get.bottomSheet`, `showModalBottomSheet`, `ScaffoldMessenger`, `AppBar(`, `print(`, strings soltas com `.tr`.

7. **Plataformas**:
   - Android: `applicationId`, `targetSdk`, `signingConfig` em `android/app/build.gradle*`; `android/key.properties` existe localmente.
   - iOS: `BUNDLE_ID` do `ios/GoogleService-Info.plist` = `PRODUCT_BUNDLE_IDENTIFIER` do Xcode = `iosBundleId` em `lib/firebase_options.dart`; permissões em `ios/Runner/Info.plist`.
   - Não deve haver código Web (`kIsWeb`, pasta `web/`, `hosting` no `firebase.json`).

## Relatório

Responda em português, curto, nesta ordem:

1. **Veredito**: "Pronto para publicar", "Pronto com ressalvas" ou "Não publicar ainda".
2. **Bloqueios** — o que impede a release, com `arquivo:linha` e o que fazer.
3. **Avisos** — riscos que não impedem.
4. **OK** — uma linha por grupo verificado.
5. **Itens manuais** — as seções 4 a 8 do `RELEASE.md` que dependem de pessoa/console, em lista com `[ ]`.
6. Se houver pendência das Functions: um texto curto, pronto para enviar à equipe.
