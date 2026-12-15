# Checklist de release (produção)

Siga este roteiro sempre que for publicar uma versão do app na **Play Store** e na **App Store**. A versão Web foi descontinuada.

No Claude Code, o comando `/release` faz as verificações automáticas e de código (seções 1 a 4) e devolve um relatório. As seções 5 a 8 são feitas por uma pessoa.

Copie esta lista para a descrição do PR `develop → main` e marque cada item.

---

## 1. Branch e versão

- [ ] O código seguiu o fluxo `branch pessoal → testing → develop → main`, sem commit direto em `develop` ou `main`.
- [ ] `version` no `pubspec.yaml` subiu em relação à última versão em `main`:
  - MAIOR: mudou modelo Hive, formato de pacote (`NewsPackageModel`, `PublicKeyPackage`, handshake) ou contrato da API;
  - MENOR: funcionalidade nova compatível;
  - PATCH: só correções.
- [ ] O número de build (`+N`) também subiu (as lojas recusam número repetido).
- [ ] Nada pendente no `git status` além do que vai entrar na release.
- [ ] Todos usam o mesmo Flutter estável (`flutter --version`), e o `pubspec.lock` não mudou sem motivo.

## 2. Verificações automáticas

- [ ] `flutter pub get`
- [ ] `flutter analyze`: nenhum erro e nenhum warning novo.
- [ ] `flutter test` (inclui `test/translations_test.dart`).
- [ ] `cd functions && npx tsc --noEmit` (as Functions compilam).
- [ ] Se algum modelo Hive mudou: `dart run build_runner build --delete-conflicting-outputs` e os `*.g.dart` foram atualizados.

## 3. Revisão do código sensível

Compare `main..develop` (`git diff main...develop`).

**Banco de dados e API**
- [ ] O app e as Functions usam a **mesma coleção de matérias** (`collectionPath` em `news_provider.dart` e `news.repository.ts`). Em produção: `news`, nunca `news_test`.
- [ ] Nenhuma leitura/escrita nova direto no Firestore/Storage pelo app (só via Functions).
- [ ] Toda Function que o app chama existe em `functions/src/main.ts` ou está tratada como indisponível no app (`TODO(functions)`).

**Compatibilidade (DTN e versões antigas)**
- [ ] `typeId`s e `@HiveField` não foram reutilizados nem alterados (tabela no `CLAUDE.md`).
- [ ] `NewsModel.toJson()` não mudou (é o texto assinado).
- [ ] Nomes das boxes do Hive e tipos de mensagem do handshake não mudaram.
- [ ] Mudanças em `NewsPackageModel`/`PublicKeyPackage` continuam legíveis por versões antigas e pelas Functions.

**Segurança**
- [ ] A chave privada não aparece em log, rede, Hive, GetStorage ou pacote.
- [ ] A verificação de assinatura e a validação do pacote de chaves com a chave pública da API continuam ativas.
- [ ] Nenhum segredo entrou no git: `lib/app/config/secrets.dart`, `android/key.properties`, `upload-keystore.jks`, `firestore.rules`.

**Padrões do projeto**
- [ ] Textos novos estão em `LocaleKeys` e nos 4 dicionários.
- [ ] Sem `showDialog`, `Get.dialog`, `Get.snackbar`, `showModalBottomSheet`, `ScaffoldMessenger` ou `AppBar(` direto nas telas.
- [ ] Sem `print(` novo (usar `debugPrint`).

## 4. Firebase (console)

- [ ] **Functions publicadas** (`firebase deploy --only functions`) com a versão compatível com este app, **antes** de liberar o app nas lojas.
- [ ] **Regras do Firestore** publicadas pelo console e iguais à cópia local `firestore.rules`.
- [ ] **Remote Config**: `latest_version` = versão nova; `min_version_required` só sobe se a versão antiga não puder mais funcionar (força atualização). Publicar depois que as lojas aprovarem.
- [ ] **Notas da versão**: documento novo em `app_updates`.
- [ ] Coleções conferidas: `news`, `users`, `public_keys`, `keys_package`.
- [ ] Firebase Hosting e o app Web do projeto desativados (Web descontinuada).

## 5. Build das lojas

**Android (Play Store)**
- [ ] `android/key.properties` e `upload-keystore.jks` presentes na máquina.
- [ ] `flutter build appbundle --release` sem erro.
- [ ] `applicationId` = `br.uff.redescomunicacionais`; `targetSdk` dentro do exigido pela Play Store.
- [ ] Envio primeiro para teste interno/fechado, depois produção.

**iOS (App Store)**
- [ ] `ios/GoogleService-Info.plist` com `BUNDLE_ID` = `br.uff.sti.redescomunicacionais`.
- [ ] Textos de permissão no `Info.plist` (localização etc.) em português e coerentes com o uso.
- [ ] `flutter build ipa --release` (ou Archive no Xcode) e envio para o TestFlight.
- [ ] Teste no TestFlight antes de mandar para revisão.

## 6. Roteiro manual do app

Em um aparelho real, com a build de release, usando a coleção de produção.

- [ ] Instalar por cima da versão anterior (atualização) e também do zero.
- [ ] Login com Google (Android e iOS) e Apple (iOS); conta sem e-mail é recusada.
- [ ] Feed: carrega 10, "carregar mais", pull-to-refresh, filtro de cidade.
- [ ] Editor/admin: criar rascunho, editar rascunho, excluir rascunho.
- [ ] Enviar para revisão (pede os termos), aprovar, rejeitar, rejeitar publicada, excluir.
- [ ] Editar matéria já enviada: volta para "Em revisão".
- [ ] Ninguém revisa a própria matéria; só o autor edita/exclui.
- [ ] **Offline**: modo avião, fazer as ações acima, ver "salvo no aparelho"; ligar a internet e conferir que subiram.
- [ ] Central da matéria: contadores e filtros; aviso de assinatura quando não há chave.
- [ ] Assinatura: o mesmo editor ativa em 2 aparelhos e os dois conseguem enviar/aprovar; as matérias dos dois aparecem verificadas.
- [ ] Usuário comum (`user`) não gera chave nem vê o aviso de assinatura.
- [ ] Admin: troca de cargo.
- [ ] Troca de idioma (pt, en, es, it).
- [ ] Aviso de atualização (Remote Config) aparece quando a versão está abaixo de `latest_version`.

## 7. Troca entre aparelhos (2 aparelhos Android)

- [ ] Ligar pelo painel ("Troca entre aparelhos (testes)") nos dois aparelhos, sem internet.
- [ ] Matéria aprovada num aparelho chega no outro e aparece verificada.
- [ ] Pacote de chaves mais novo passa de um para o outro.
- [ ] Matéria editada/excluída propaga a mudança (vence a mais nova).
- [ ] Rascunho **não** é enviado.
- [ ] Matéria de autor sem chave conhecida não aparece na tela (fica só para repassar).
- [ ] Ao voltar a internet, a fila do autor sobe normalmente.
- [ ] No iOS, a troca aparece como indisponível (o Nearby só funciona no Android).

## 8. Depois de publicar

- [ ] Merge `develop → main` e tag `vX.Y.Z` em `main`.
- [ ] Remote Config `latest_version` atualizado (depois da aprovação nas lojas).
- [ ] Acompanhar erros e os logs das Functions (`npm run logs` em `functions/`) nos primeiros dias.
- [ ] Apagar branches pessoais já mescladas.
