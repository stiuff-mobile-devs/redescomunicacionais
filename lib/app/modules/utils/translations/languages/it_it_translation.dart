import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';

// Italiano (Itália)
final Map<String, String> itItTranslation = {
  // ===== Geral =====
  LocaleKeys.appNameFull: 'Reti Comunicative Locali',
  LocaleKeys.appNameMultiline: 'Reti Comunicative\nLocali',
  LocaleKeys.appShortName: 'RCL',
  LocaleKeys.cancel: 'Annulla',
  LocaleKeys.confirm: 'Conferma',
  LocaleKeys.close: 'Chiudi',
  LocaleKeys.continueLabel: 'Continua',
  LocaleKeys.done: 'Fatto',
  LocaleKeys.send: 'Invia',
  LocaleKeys.edit: 'Modifica',
  LocaleKeys.delete: 'Elimina',
  LocaleKeys.change: 'Cambia',
  LocaleKeys.filter: 'Filtra',
  LocaleKeys.ok: 'OK',
  LocaleKeys.gotIt: 'Ho capito',
  LocaleKeys.later: 'Più tardi',
  LocaleKeys.update: 'Aggiorna',
  LocaleKeys.restart: 'Riavvia',
  LocaleKeys.loading: 'Caricamento...',
  LocaleKeys.tapToSelect: 'Tocca per selezionare...',
  LocaleKeys.versionLabel: 'Versione: @version',
  LocaleKeys.unexpectedError: 'Errore imprevisto. Riprova.',
  // ===== Idioma e tema =====
  LocaleKeys.language: 'Lingua',
  LocaleKeys.languagePortugueseBrazil: 'Portoghese (Brasile)',
  LocaleKeys.languageEnglishUs: 'Inglese (USA)',
  LocaleKeys.languageItalian: 'Italiano (Italia)',
  LocaleKeys.languageSpanish: 'Spagnolo (Spagna)',
  LocaleKeys.theme: 'Tema',
  LocaleKeys.chooseTheme: 'Scegli il tema',
  LocaleKeys.themeClassic: 'Tema classico',
  LocaleKeys.themeClassicDescription: 'Interfaccia originale',
  LocaleKeys.themeLight: 'Tema bianco',
  LocaleKeys.themeLightDescription: 'Interfaccia chiara',

  // ===== Menu e tela inicial =====
  LocaleKeys.newsCenter: 'Centro notizie',
  LocaleKeys.communicationCenter: 'Centro di comunicazione',
  LocaleKeys.connections: 'Connessioni',
  LocaleKeys.about: 'Informazioni',
  LocaleKeys.dtnConsoleMenu:
      'Scambio tra telefoni (test)',
  LocaleKeys.dtnConsoleIntroTitle:
      'Che cos\'è lo scambio tra telefoni?',
  LocaleKeys.dtnConsoleIntroMessage:
      'È uno strumento di test che mostra come le notizie passano da un telefono all\'altro, anche senza internet.',
  LocaleKeys.dtnConsoleIntroShare:
      'I telefoni vicini si scambiano notizie usando Bluetooth e Wi-Fi, senza bisogno di internet. Ogni telefono conserva le notizie e le passa ai prossimi che incontra.',
  LocaleKeys.dtnConsoleIntroRadar:
      'In questa schermata attivi e disattivi questo scambio e segui, in tempo reale, le notizie che entrano ed escono dal tuo telefono.',
  LocaleKeys.dtnConsoleIntroSafe:
      'Viene usata dal team del progetto per i test. Usala senza paura: non cancella i tuoi articoli.',
  LocaleKeys.openConsole:
      'Apri console',
  LocaleKeys.notNow:
      'Non ora',
  LocaleKeys.dtnPanelTitle: 'Scambio tra telefoni',
  LocaleKeys.dtnHowItWorks: 'Come funziona',
  LocaleKeys.dtnTechnicalDetails: 'Dettagli tecnici',
  LocaleKeys.dtnStatusOff: 'Lo scambio è disattivato',
  LocaleKeys.dtnStatusOffHint:
      'Attivalo per scambiare notizie con chi è vicino, anche senza internet.',
  LocaleKeys.dtnStatusSearching: 'Ricerca di telefoni vicini…',
  LocaleKeys.dtnStatusOnHint:
      'Tieni l\'app aperta e resta vicino ad altre persone che usano l\'app.',
  LocaleKeys.dtnStatusConnected: 'Connesso a @count telefono/i vicino/i',
  LocaleKeys.dtnTurnOn: 'Attiva lo scambio',
  LocaleKeys.dtnTurnOff: 'Disattiva lo scambio',
  LocaleKeys.dtnNotSupported:
      'Lo scambio tra telefoni funziona solo sui telefoni Android.',
  LocaleKeys.dtnToday: 'Oggi',
  LocaleKeys.dtnStatReceived: 'Ricevute',
  LocaleKeys.dtnStatSent: 'Inviate',
  LocaleKeys.dtnStatDevices: 'Telefoni',
  LocaleKeys.dtnStatRelayed: 'Da inoltrare',
  LocaleKeys.dtnTransferIncoming: 'Ricezione di una notizia… @percent%',
  LocaleKeys.dtnTransferOutgoing: 'Invio di "@title"… @percent%',
  LocaleKeys.dtnTransferOutgoingUntitled: 'Invio di una notizia… @percent%',
  LocaleKeys.dtnActivityTitle: 'Cosa è successo',
  LocaleKeys.dtnActivityEmpty:
      'Attiva lo scambio e avvicinati ad altre persone con l\'app. Tutto ciò che succede appare qui.',
  LocaleKeys.dtnNearbyDevice: 'Telefono vicino @number',
  LocaleKeys.dtnEventStarted: 'Hai attivato lo scambio tra telefoni.',
  LocaleKeys.dtnEventStopped: 'Hai disattivato lo scambio tra telefoni.',
  LocaleKeys.dtnEventPermissionDenied:
      'Lo scambio ha bisogno dei permessi di Bluetooth e posizione per funzionare.',
  LocaleKeys.dtnEventDeviceFound: '@device è stato trovato nelle vicinanze.',
  LocaleKeys.dtnEventConnected: 'Connesso con @device.',
  LocaleKeys.dtnEventDisconnected: '@device si è allontanato.',
  LocaleKeys.dtnEventNewsReceived: 'Hai ricevuto "@title" da @device.',
  LocaleKeys.dtnEventNewsReceivedUntitled:
      'Hai ricevuto una notizia da @device.',
  LocaleKeys.dtnEventNewsRelayed:
      'È arrivata da @device una notizia non ancora confermata. Non appare nell\'app, ma verrà inoltrata.',
  LocaleKeys.dtnEventNewsSent: 'Hai inviato "@title" a @device.',
  LocaleKeys.dtnEventNewsSentUntitled:
      'Hai inoltrato una notizia a @device.',
  LocaleKeys.dtnEventKeysUpdated:
      'Le firme conosciute sono state aggiornate con l\'aiuto di @device.',
  LocaleKeys.dtnEventError:
      'Non è stato possibile attivare lo scambio. Riprova.',
  LocaleKeys.dtnNewsNotFound: 'Questa notizia non è più su questo telefono.',
  LocaleKeys.chooseYourCity:
      'Scegli la tua città',
  LocaleKeys.chooseYourCitySubtitle:
      'Guarda le notizie della tua città o di tutta la regione',
  LocaleKeys.allCitiesSubtitle:
      'Notizie di tutta la regione',
  LocaleKeys.aboutUs: 'Chi siamo',
  LocaleKeys.whoWeAre: 'Chi siamo?',
  LocaleKeys.userGuide: 'Guida per l\'utente',
  LocaleKeys.faq: 'Domande frequenti',
  LocaleKeys.login: 'Accedi',
  LocaleKeys.logout: 'Esci',
  LocaleKeys.admin: 'Admin',
  LocaleKeys.help: 'Aiuto',
  LocaleKeys.guest: 'Ospite',
  LocaleKeys.rclUser: 'Utente RCL',
  LocaleKeys.filterNews: 'Filtra notizie',
  LocaleKeys.enterNewsName: 'Inserisci il titolo della notizia',
  LocaleKeys.myDrafts: 'Le mie bozze',
  LocaleKeys.rejectedNews: 'Articoli rifiutati',
  LocaleKeys.deletedNews: 'Articoli eliminati',
  LocaleKeys.newsReview: 'Revisione degli articoli',
  LocaleKeys.chipRevision: 'In revisione',
  LocaleKeys.chipDrafts: 'Bozze',
  LocaleKeys.chipRejected: 'Rifiutati',
  LocaleKeys.chipDeleted: 'Eliminati',
  LocaleKeys.backToNewsCenter: 'Torna al centro notizie',
  LocaleKeys.back: 'Indietro',
  LocaleKeys.changeCity: 'Cambia città',
  LocaleKeys.cityLabel: 'Città: @city',
  LocaleKeys.allCities: 'Tutte le città',
  LocaleKeys.refreshDataError:
      'Impossibile aggiornare i dati. Controlla la connessione.',

  // ===== Boas-vindas e atualizações =====
  LocaleKeys.welcomeTitle: 'Benvenuto!',
  LocaleKeys.welcomeMessage:
      'Abbiamo preparato la tua dose quotidiana di informazione con fatti reali e zero fake news.',
  LocaleKeys.tapToContinue: 'Tocca per continuare',
  LocaleKeys.releaseNotesTitle: 'Novità dell\'aggiornamento',
  LocaleKeys.updateDownloaded: 'Aggiornamento scaricato con successo!',
  LocaleKeys.newVersionAvailable: 'Nuova versione disponibile',
  LocaleKeys.mandatoryUpdateMessage:
      'È necessario un aggiornamento obbligatorio per continuare a usare l\'app.',
  LocaleKeys.optionalUpdateMessage:
      'È disponibile una nuova versione! Vuoi aggiornare ora?',
  // ===== Login =====
  LocaleKeys.loginWithGoogle: 'Accedi con Google',
  LocaleKeys.loginWithMicrosoft: 'Accedi con Microsoft',
  LocaleKeys.loginWithApple: 'Accedi con Apple',
  LocaleKeys.loginAnonymously: 'Accedi in modo anonimo',
  LocaleKeys.loginGoogleError:
      'Si è verificato un errore durante l\'accesso con Google. Riprova.',
  LocaleKeys.loginMicrosoftError:
      'Si è verificato un errore durante l\'accesso con Microsoft. Riprova.',
  LocaleKeys.loginAppleError:
      'Si è verificato un errore durante l\'accesso con Apple. Riprova.',

  // ===== Conexões =====
  LocaleKeys.connectionsDescription:
      'Gestisci e monitora lo stato delle tue connessioni esterne.',
  LocaleKeys.internet: 'Internet',
  LocaleKeys.internetDescription: 'Connettività generale per i moduli dell\'app.',
  LocaleKeys.statusActive: 'Attivo',
  LocaleKeys.statusFailed: 'Errore',

  // ===== Central de comunicação e web =====
  LocaleKeys.chats: 'Chat',
  LocaleKeys.couldNotOpenChat: 'Impossibile aprire la chat.',
  LocaleKeys.services: 'Servizi',
  LocaleKeys.pageUnderDevelopment: 'Pagina in sviluppo',
  LocaleKeys.couldNotOpenLink: 'Impossibile aprire il link',
  LocaleKeys.openingLinkNewTab: 'Apertura del link in una nuova scheda...',

  // ===== Administração e papéis =====
  LocaleKeys.manageUsers: 'Gestisci utenti',
  LocaleKeys.chooseCityToManageEditors:
      'Scegli la città per gestire editori e amministratori',
  LocaleKeys.registeredUsers: 'Utenti registrati',
  LocaleKeys.filterAll: 'Tutti',
  LocaleKeys.filterUsers: 'Utenti',
  LocaleKeys.filterEditors: 'Editori',
  LocaleKeys.filterAdmins: 'Admin',
  LocaleKeys.noUserFound: 'Nessun utente trovato',
  LocaleKeys.roleUser: 'Utente',
  LocaleKeys.roleEditor: 'Editore',
  LocaleKeys.roleAdmin: 'Amministratore',
  LocaleKeys.roleUpdatedSuccess: 'Ruolo aggiornato con successo',
  LocaleKeys.roleUpdateError:
      'Si è verificato un errore durante l\'aggiornamento del ruolo',
  LocaleKeys.citiesUpdatedSuccess: 'Città aggiornate con successo',
  LocaleKeys.citiesUpdateError:
      'Si è verificato un errore durante l\'aggiornamento delle città',
  LocaleKeys.changeOperationCities: 'Cambia città operative',
  LocaleKeys.operationCities: 'Città operative',
  LocaleKeys.operationCitiesLabel: 'Città operative:',
  LocaleKeys.selectCitiesFor: 'Seleziona le città per:\n@email',
  LocaleKeys.selectAtLeastOneCityForEditor:
      'Seleziona almeno una città per l\'editore.',
  LocaleKeys.confirmChange: 'Conferma modifica',
  LocaleKeys.changeRoleMessage: 'Cambia ruolo di @email\nDa: @from\nA: @to',

  // ===== Perfil do usuário =====
  LocaleKeys.profile: 'Il mio profilo',
  LocaleKeys.yourData: 'I tuoi dati',
  LocaleKeys.updateDisplayName: 'Aggiorna il tuo nome visualizzato',
  LocaleKeys.name: 'Nome',
  LocaleKeys.enterYourName: 'Inserisci il tuo nome',
  LocaleKeys.saveChanges: 'Salva modifiche',
  LocaleKeys.memberSince: 'Membro dal @date',
  LocaleKeys.favoriteCity: 'Città preferita',
  LocaleKeys.favoriteCityInfo:
      'Le notizie di questa città appaiono nella schermata iniziale.',
  LocaleKeys.noCitySelected: 'Nessuna città scelta',
  LocaleKeys.operationCitiesInfo:
      'Città in cui puoi pubblicare. Le definisce l\'amministratore.',
  LocaleKeys.noOperationCities: 'Nessuna città definita',
  LocaleKeys.dangerZone: 'Zona pericolosa',
  LocaleKeys.deleteAccount: 'Elimina account',
  LocaleKeys.deleteAccountWarning:
      'Eliminare l\'account rimuove l\'accesso e i dati collegati.',
  LocaleKeys.confirmDeletion: 'Conferma eliminazione',
  LocaleKeys.confirmDeleteAccountMessage:
      'Sei sicuro di voler eliminare il tuo account? Questa azione è irreversibile e tutti i dati andranno persi.',
  LocaleKeys.invalidName: 'Inserisci un nome valido.',
  LocaleKeys.nameUpdatedSuccess: 'Nome aggiornato con successo.',
  LocaleKeys.nameUpdateError: 'Impossibile aggiornare il nome.',
  LocaleKeys.accountDeletedSuccess: 'Il tuo account è stato eliminato con successo.',
  LocaleKeys.accountDeleteError: 'Impossibile eliminare l\'account.',
  LocaleKeys.loginAgain: 'La sessione è scaduta. Accedi di nuovo.',
  LocaleKeys.loginAgainBeforeDelete:
      'Per sicurezza, accedi di nuovo prima di eliminare il tuo account.',
  LocaleKeys.loginEmailRequired:
      'Impossibile accedere: il tuo account deve condividere l\'email con l\'app.',

  // ===== Central da matéria =====
  LocaleKeys.createNewNews: 'Crea nuovo articolo',
  LocaleKeys.createNewNewsSubtitle: 'Inizia a creare un nuovo articolo',
  LocaleKeys.reviewNews: 'Rivedi articoli',
  LocaleKeys.reviewNewsSubtitle: 'Coda di valutazione e approvazione editoriale',
  LocaleKeys.viewDrafts: 'Vedi le tue bozze',
  LocaleKeys.viewDraftsSubtitle: 'Accedi ai tuoi articoli salvati come bozze',
  LocaleKeys.viewRejected: 'Vedi i tuoi articoli rifiutati',
  LocaleKeys.viewRejectedSubtitle: 'Segui ciò che è tornato per modifiche',
  LocaleKeys.viewDeleted: 'Vedi i tuoi articoli eliminati',
  LocaleKeys.viewDeletedSubtitle: 'Consulta la cronologia delle eliminazioni',
  LocaleKeys.editorialPanel: 'Pannello editoriale',
  LocaleKeys.editorialPanelSubtitle:
      'Crea e organizza gli articoli in un unico posto.',

  // ===== Criar e editar matéria =====
  LocaleKeys.addNews: 'Aggiungi articolo',
  LocaleKeys.editNews: 'Modifica articolo',
  LocaleKeys.title: 'Titolo',
  LocaleKeys.titleRequired: 'Il titolo è obbligatorio.',
  LocaleKeys.subtitleOptional: 'Sottotitolo (facoltativo)',
  LocaleKeys.newsBodyHint: 'Scrivi il corpo dell\'articolo...',
  LocaleKeys.collaboratorsOptional: 'Collaboratori (facoltativo)',
  LocaleKeys.tapToAddCollaborators: 'Tocca per aggiungere collaboratori...',
  LocaleKeys.addCollaborators: 'Aggiungi collaboratori',
  LocaleKeys.typeNameManually: 'Scrivi un nome manualmente...',
  LocaleKeys.projectEditors: 'Editori del progetto:',
  LocaleKeys.nameNotProvided: 'Nome non indicato',
  LocaleKeys.selectCategories: 'Seleziona le categorie',
  LocaleKeys.selectAtLeastOneCategory: 'Seleziona almeno una categoria.',
  LocaleKeys.selectCity: 'Seleziona la città',
  LocaleKeys.selectAtLeastOneCity: 'Seleziona almeno una città.',
  LocaleKeys.selectType: 'Seleziona il tipo',
  LocaleKeys.selectAtLeastOneType: 'Seleziona almeno un tipo.',
  LocaleKeys.youtubeUrlOptional: 'URL di YouTube (facoltativo)',
  LocaleKeys.youtubeUrlPlaceholder: 'https://www.youtube.com/watch?v=...',
  LocaleKeys.pasteYoutubeLinkHere: 'Incolla qui un link di un video di YouTube',
  LocaleKeys.addImage: 'Aggiungi immagine',
  LocaleKeys.changeImage: 'Cambia immagine',
  LocaleKeys.imageRequirements:
      'Le immagini grandi verranno compresse, il che può causare perdita di qualità e lentezza nel caricamento. Per una migliore visualizzazione, si consiglia di usare immagini orizzontali.',
  LocaleKeys.publishNews: 'Pubblica articolo',
  LocaleKeys.saveDraft: 'Salva bozza',
  LocaleKeys.updateNews: 'Aggiorna e pubblica articolo',
  LocaleKeys.fillRequiredFields: 'Compila tutti i campi obbligatori.',
  LocaleKeys.draftSavedSuccess: 'Bozza salvata con successo!',
  LocaleKeys.draftCopySaved:
      'Bozza salvata. La versione inviata non cambia finché non invii questa bozza.',
  LocaleKeys.draftDeletedSuccess: 'Bozza eliminata dal dispositivo.',
  LocaleKeys.deleteDraftTitle: 'Elimina bozza',
  LocaleKeys.confirmDeleteDraft:
      'La bozza verrà eliminata da questo dispositivo e non potrà essere recuperata. Vuoi continuare?',
  LocaleKeys.savedOnDeviceWillSync:
      'Salvato sul dispositivo. Verrà inviato quando ci sarà internet.',
  LocaleKeys.newsNotEditable: 'Questo articolo non può essere modificato.',
  LocaleKeys.signatureNotActive:
      'La tua firma non è attiva su questo dispositivo. Attivala nel Centro notizie.',
  LocaleKeys.signatureNotActiveTitle: 'La tua firma non è ancora attiva',
  LocaleKeys.signatureMissingMessage:
      'Per inviare, approvare o rifiutare articoli, attiva la tua firma digitale su questo dispositivo. Basta farlo una volta.',
  LocaleKeys.signatureRemovedTitle:
      'La firma di questo dispositivo è stata rimossa',
  LocaleKeys.signatureRemovedMessage:
      'Questo dispositivo è uscito dall\'elenco dei dispositivi che firmano per te. Riattivala se vuoi tornare a firmare da qui.',
  LocaleKeys.signatureLimitTitle:
      'Hai già @max dispositivi con firma',
  LocaleKeys.signatureLimitMessage:
      'Per firmare da questo dispositivo, rimuovi dall\'elenco uno che non usi più.',
  LocaleKeys.signatureOfflineMessage:
      'Connettiti a internet per attivare la tua firma. Nel frattempo puoi salvare bozze.',
  LocaleKeys.activateSignature: 'Attiva firma',
  LocaleKeys.signatureActivated: 'Firma attivata su questo dispositivo!',
  LocaleKeys.signatureActivationError:
      'Non è stato possibile attivare la firma ora. Riprova tra qualche istante.',
  LocaleKeys.signingDevicesTitle: 'Dispositivi con firma',
  LocaleKeys.viewSigningDevices: 'Vedi dispositivi',
  LocaleKeys.signingDevicesProfileInfo:
      'Guarda quali dispositivi firmano articoli per te e rimuovi quelli che non usi più.',
  LocaleKeys.signingDevicesOwnIntro:
      'Fino a @max dispositivi possono firmare articoli per te. Rimuovi quelli che non usi più o che hai perso.',
  LocaleKeys.signingDevicesAdminIntro:
      'Dispositivi che firmano articoli per @email.',
  LocaleKeys.thisDevice: 'Questo dispositivo',
  LocaleKeys.legacyDeviceName: 'Dispositivo con una versione vecchia dell\'app',
  LocaleKeys.deviceActivatedOn: 'Attivato il @date',
  LocaleKeys.removeDevice: 'Rimuovi dispositivo',
  LocaleKeys.removeDeviceConfirmTitle: 'Rimuovere questo dispositivo?',
  LocaleKeys.removeDeviceConfirmMessage:
      'Smetterà di firmare articoli. Gli articoli che ha già firmato restano validi.',
  LocaleKeys.deviceRemovedSuccess: 'Dispositivo rimosso.',
  LocaleKeys.deviceRemoveError:
      'Non è stato possibile rimuovere il dispositivo ora.',
  LocaleKeys.signingDevicesLoadError:
      'Non è stato possibile caricare i dispositivi. Controlla internet e riprova.',
  LocaleKeys.noSigningDevices: 'Nessun dispositivo con firma.',
  LocaleKeys.tryAgain: 'Riprova',
  LocaleKeys.keysPackageUpdatedAt:
      'Chiavi di firma aggiornate il @date',
  LocaleKeys.keysPackageMissing:
      'Questo dispositivo non ha ancora ricevuto le chiavi di firma.',
  LocaleKeys.signatureFeatureUnavailable:
      'Questa funzione non è ancora disponibile. Sarà attivata a breve.',
  LocaleKeys.signatureUnavailableMessage:
      'L\'attivazione della firma non è ancora disponibile. Sarà attivata a breve. Nel frattempo puoi salvare bozze.',
  LocaleKeys.draftCopyHint:
      'Questo articolo è già stato inviato. "Salva bozza" conserva una copia solo su questo dispositivo; la versione inviata cambia solo quando la invii per la revisione.',
  LocaleKeys.newsSentForReview: 'Articolo inviato per la revisione con successo!',
  LocaleKeys.newsUpdatedSuccess: 'Articolo aggiornato con successo!',
  LocaleKeys.newsUpdateError: 'Impossibile aggiornare l\'articolo.',
  LocaleKeys.saveDraftError: 'Errore durante il salvataggio della bozza',
  LocaleKeys.publishNewsError: 'Errore durante la pubblicazione dell\'articolo',

  // ===== Guia de publicação =====
  LocaleKeys.publicationGuideTitle: 'Guida rapida alla pubblicazione – RCL',
  LocaleKeys.confirmPublication: 'Conferma pubblicazione',
  LocaleKeys.termsNewsClarity: '1. Chiarezza della notizia',
  LocaleKeys.termsArticleClarity: '1. Chiarezza dell\'articolo',
  LocaleKeys.termsInfoQuality: '2. Qualità dell\'informazione',
  LocaleKeys.termsEthics: '3. Etica e rispetto',
  LocaleKeys.termsImages: '4. Immagini e video',
  LocaleKeys.termsTransparency: '5. Trasparenza',
  LocaleKeys.termShortTitle: 'Il titolo è breve e diretto',
  LocaleKeys.termSimpleText: 'Il testo è semplice, senza parole difficili',
  LocaleKeys.termNewsStructure:
      'Il testo ha un inizio (il fatto), uno sviluppo (spiegazione del fatto) e una fine (conclusione e indicazione autorizzata di telefoni ed email utili, se necessario)',
  LocaleKeys.termFactsChecked:
      'Ho verificato i fatti e le mie fonti sono affidabili',
  LocaleKeys.termSourcesIndicated:
      'Ho indicato chiaramente l\'origine delle informazioni e delle immagini',
  LocaleKeys.termNoRumors:
      'Non ho pubblicato nulla basato solo su voci o social network',
  LocaleKeys.termNoPrejudice:
      'Il testo dell\'articolo non contiene pregiudizi, violenza né offese',
  LocaleKeys.termPrivacy: 'Ho protetto la privacy di bambini e vittime',
  LocaleKeys.termNoManipulation:
      'Non ho alterato immagini, audio o video in modo ingannevole',
  LocaleKeys.termNoAi:
      'Non ho generato immagini né video con l\'intelligenza artificiale',
  LocaleKeys.termNoCopy:
      'Non ho copiato questa notizia né parti di essa da un\'altra fonte',
  LocaleKeys.termMediaRights:
      'Ho fatto io le foto e i video oppure ho l\'autorizzazione a usare foto e video fatti da altre persone',
  LocaleKeys.termNoSensationalism:
      'L\'immagine non è sensazionalistica né imbarazzante (queste non devono mai essere pubblicate)',
  LocaleKeys.termImageCredits:
      'Alla fine dell\'articolo ho indicato luogo, data e fonte delle immagini',
  LocaleKeys.termSigned: 'Ho firmato l\'articolo con il mio nome o profilo',
  LocaleKeys.termGrammarReview: 'Ho fatto la revisione grammaticale del testo',
  LocaleKeys.termOpinionStructure:
      'Il testo ha un inizio, uno sviluppo e una fine, cioè sviluppa un argomento completo',
  LocaleKeys.termRespectPeople:
      'Se mi riferisco a persone, lo faccio in modo rispettoso',
  LocaleKeys.termOpinionFactsChecked:
      'Se uso fatti e dati per sostenere il mio articolo, dichiaro di averli verificati tutti e che non contengono errori né sono fake news',
  LocaleKeys.termOpinionGrounded: 'La mia opinione nel testo è fondata',
  LocaleKeys.termOwnOpinion:
      'Mi assumo la responsabilità dell\'opinione e della posizione che pubblico',

  // ===== Visualização e revisão de matérias =====
  LocaleKeys.infoOf: 'Informazioni su @type',
  LocaleKeys.contentOf: 'Contenuto di @type',
  LocaleKeys.author: 'Autore',
  LocaleKeys.date: 'Data',
  LocaleKeys.city: 'Città',
  LocaleKeys.type: 'Tipo',
  LocaleKeys.reviewer: 'Revisore',
  LocaleKeys.category: 'Categoria',
  LocaleKeys.categories: 'Categorie',
  LocaleKeys.allCategories: 'Tutte le categorie',
  LocaleKeys.collaborators: 'Collaboratori',
  LocaleKeys.noNewsAvailable: 'Nessuna notizia disponibile',
  LocaleKeys.loadMoreNews: 'Carica altri articoli',
  LocaleKeys.review: 'Rivedi',
  LocaleKeys.observations: 'Osservazioni',
  LocaleKeys.noObservationAvailable: 'Nessuna osservazione disponibile',
  LocaleKeys.deleteType: 'Elimina @type',
  LocaleKeys.confirmDeleteType: 'Sei sicuro di voler eliminare questa @type?',
  LocaleKeys.chooseActionForNews: 'Scegli un\'azione per questo articolo:',
  LocaleKeys.accept: 'Accetta',
  LocaleKeys.reject: 'Rifiuta',
  LocaleKeys.reasonToAccept: 'Motivo per accettare',
  LocaleKeys.reasonToReject: 'Motivo per rifiutare',
  LocaleKeys.writeReason: 'Scrivi il motivo:',
  LocaleKeys.writeReasonHere: 'Scrivi qui il motivo',
  LocaleKeys.secondsAgo: '@count secondi fa',
  LocaleKeys.minutesAgo: '@count minuti fa',
  LocaleKeys.hoursAgo: '@count ore fa',
  LocaleKeys.cannotReviewOwnNews: 'Non puoi rivedere il tuo stesso articolo.',
  LocaleKeys.onlyAuthorCanDelete: 'Solo l\'autore può eliminare questo articolo.',
  LocaleKeys.typeDeletedSuccess: '@type eliminata con successo!',
  LocaleKeys.typeDeleteError:
      'Impossibile eliminare questa @type in questo momento.',
  LocaleKeys.newsApprovedSuccess: 'Articolo approvato con successo!',
  LocaleKeys.newsRejectedSuccess: 'Articolo rifiutato con successo!',
  LocaleKeys.newsReviewError: 'Impossibile rivedere l\'articolo.',

  // ===== Categorias e tipos =====
  LocaleKeys.categoryPolitics: 'Politica',
  LocaleKeys.categorySecurity: 'Sicurezza',
  LocaleKeys.categoryEducation: 'Istruzione',
  LocaleKeys.categoryHealth: 'Salute',
  LocaleKeys.categoryTransport: 'Trasporto pubblico e traffico',
  LocaleKeys.categoryEconomy: 'Economia',
  LocaleKeys.categoryJobs: 'Lavoro e opportunità',
  LocaleKeys.categoryCulture: 'Cultura',
  LocaleKeys.categoryTourism: 'Turismo e tempo libero',
  LocaleKeys.categorySports: 'Sport',
  LocaleKeys.categoryEnvironment: 'Ambiente',
  LocaleKeys.categoryInfrastructure: 'Infrastrutture della città',
  LocaleKeys.categoryHousing: 'Abitazione',
  LocaleKeys.categoryTechnology: 'Tecnologia',
  LocaleKeys.categoryCommunity: 'Azione comunitaria',
  LocaleKeys.typeNews: 'Notizia',
  LocaleKeys.typeOpinion: 'Opinione',

  // ===== Imagem, vídeo e localização =====
  LocaleKeys.noImageSelected: 'Nessuna immagine selezionata.',
  LocaleKeys.processingImage:
      'Elaborazione dell\'immagine... Potrebbe richiedere alcuni secondi.',
  LocaleKeys.cropImageTitle: 'Modifica immagine',
  LocaleKeys.errorProcessingImage: 'Errore durante l\'elaborazione dell\'immagine.',
  LocaleKeys.imageTooLarge: 'L\'immagine è ancora troppo grande!',
  LocaleKeys.imageSelectedSuccess: 'Immagine selezionata con successo!',
  LocaleKeys.invalidYoutubeUrl: 'URL di YouTube non valido',
  LocaleKeys.watchOnYoutube: 'Guarda su YouTube',
  LocaleKeys.locationRequestTitle: 'Richiesta di posizione',
  LocaleKeys.locationPermissionDescriptionAndroid:
      "L'app vorrebbe accedere alla tua posizione per fornire informazioni migliori sulla tua zona. Se sei d'accordo, seleziona 'Conferma'. Altrimenti, seleziona 'Continua senza posizione'.",
  LocaleKeys.locationPermissionDescriptionIos:
      'Usiamo la tua posizione per mostrarti le notizie più vicine a te.',
  LocaleKeys.allowLocation: 'Consenti posizione',
  LocaleKeys.continueWithoutLocation: 'Continua senza posizione',
  LocaleKeys.locationNotProvided: 'Posizione non fornita',
  LocaleKeys.cityNotFound: 'Città non trovata',
  LocaleKeys.errorUpdatingLocation: 'Errore durante l\'aggiornamento della posizione',
  LocaleKeys.checkingLocationMessage:
      'Attendi mentre verifichiamo la tua posizione',
};
