// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get homeJukebox => 'Lydjukeboks';

  @override
  String get homeJukeboxSub => 'Bare bakgrunnslyder, uten eventyr';

  @override
  String get homeTales => 'Eventyr';

  @override
  String get homeNowPlaying => 'Spilles nå';

  @override
  String get detailVoice => 'Stemme';

  @override
  String get detailNoScript => 'Eventyret kunne ikke lastes inn.';

  @override
  String get detailBackground => 'Bakgrunn';

  @override
  String get detailRecommended => 'Anbefalt';

  @override
  String get detailNoBackground => 'Ingen bakgrunn';

  @override
  String get detailRitual => '«God natt»-ritual';

  @override
  String get detailRitualSub =>
      'Først bare bakgrunn, og den spiller litt videre etter eventyret';

  @override
  String get detailPlay => 'Spill av';

  @override
  String get detailFavourite => 'Favoritt';

  @override
  String get playerIntro => 'Bare bakgrunn…';

  @override
  String get playerStartNow => 'Start nå';

  @override
  String get playerVoice => 'Eventyr';

  @override
  String get playerTail => 'Bakgrunnen toner ut';

  @override
  String get playerFadeOut => 'Blir stille…';

  @override
  String get playerDone => 'God natt';

  @override
  String get playerMixer => 'Jukeboks';

  @override
  String get playerBalance => 'Stemme ↔ bakgrunn';

  @override
  String get playerBackground => 'Bakgrunn';

  @override
  String get playerStop => 'Stopp';

  @override
  String get playerNothing => 'Ingenting spilles';

  @override
  String get mixerTitle => 'Lydjukeboks';

  @override
  String get mixerMain => 'Hovedlyd';

  @override
  String get mixerSecondary => 'Ekstra lyd';

  @override
  String get mixerAddLayer => 'Legg til lag';

  @override
  String get mixerPresets => 'Lagrede miksere';

  @override
  String get mixerSavePreset => 'Lagre miks';

  @override
  String get mixerPresetName => 'Navn på miksen';

  @override
  String get mixerSave => 'Lagre';

  @override
  String get mixerCancel => 'Avbryt';

  @override
  String get mixerDeletePreset => 'Slette miksen?';

  @override
  String get mixerDelete => 'Slett';

  @override
  String get mixerRemoveLayer => 'Fjern lag';

  @override
  String get mixerGroupNature => 'Naturlyder';

  @override
  String get mixerGroupMusic => 'Vuggesanger';

  @override
  String get timerTitle => 'Tidtaker';

  @override
  String get timerOff => 'Av';

  @override
  String get timerEndOfTale => 'Når eventyret er slutt';

  @override
  String get settingsTitle => 'Innstillinger';

  @override
  String get settingsBreathing => 'Pustende sirkel';

  @override
  String get settingsBreathingSub =>
      'Den eneste bevegelsen på avspillingsskjermen';

  @override
  String get settingsIntro => 'Bakgrunn før eventyret (ritual)';

  @override
  String get settingsTail => 'Bakgrunn etter eventyret (ritual)';

  @override
  String get settingsTimer => 'Standard tidtaker';

  @override
  String get settingsCatalog => 'Katalog';

  @override
  String get settingsCheckUpdates => 'Se etter oppdateringer';

  @override
  String get settingsChecking => 'Sjekker…';

  @override
  String get settingsUpToDate => 'Katalogen er oppdatert';

  @override
  String get settingsUpdated => 'Katalogen ble oppdatert';

  @override
  String get settingsOffline => 'Ingen tilkobling — alt virker uten nett';

  @override
  String get settingsVoice => 'Stemme';

  @override
  String get settingsVocative => 'Hva du kaller barnet ditt';

  @override
  String get settingsVocativeSub =>
      'Navnet du kaller barnet ditt, f.eks. Nora. Brukes ikke ennå.';

  @override
  String get settingsVocativeNone => 'Ikke angitt';

  @override
  String get settingsPrivacy =>
      'Ingen konto, ingen reklame, ingen analyse fra tredjeparter. Nettet brukes til å oppdatere katalogen og til anonym bruksstatistikk, hvis den er slått på.';

  @override
  String get settingsPrivacyCloning =>
      'Ingen konto, ingen reklame, ingen analyse fra tredjeparter. Nettet brukes til å oppdatere katalogen, til den innspilte stemmen din og til anonym bruksstatistikk, hvis den er slått på.';

  @override
  String get settingsStats => 'Anonym bruksstatistikk';

  @override
  String get settingsStatsSub =>
      'Den viser hva som fungerer i appen. Ingen enhets-ID, ingenting om barnet ditt eller opptakene dine.';

  @override
  String get settingsRate => 'Vurder appen';

  @override
  String get voiceTitle => 'Stemme';

  @override
  String get voiceSystem => 'Telefonens stemme';

  @override
  String get voiceSystemSub => 'Virker med en gang, uten internett';

  @override
  String get voiceRecord => 'Spill inn stemmen min';

  @override
  String get voiceBeta =>
      'Gratis prøve. Det tar noen timer å gjøre stemmen din klar.';

  @override
  String get voicePending =>
      'Stemmen din gjøres klar og er ferdig i morgen tidlig';

  @override
  String get voiceReady => 'Klar';

  @override
  String get voiceWaiting =>
      'Stemmen din er klar, venter på de første setningene';

  @override
  String get voiceFailed =>
      'Stemmen din kunne ikke lages. Prøv å spille inn på nytt.';

  @override
  String get voiceDelete => 'Slett stemme';

  @override
  String get voiceCancel => 'Avbryt';

  @override
  String get voiceMissingClips =>
      'Setninger som ikke er lastet ned ennå, leses foreløpig av telefonens stemme.';

  @override
  String get voiceHintTitle => 'Telefonen har ingen engelsk stemme';

  @override
  String get voiceHintIos =>
      'Installer en under Innstillinger → Tilgjengelighet → Opplest innhold → Stemmer → Engelsk (helst en forbedret eller premium-stemme).';

  @override
  String get voiceHintAndroid =>
      'Installer en under Innstillinger → Tekst-til-tale → Google → Installer stemmedata → Engelsk.';

  @override
  String get voiceHintOk => 'Skjønner';

  @override
  String get recTitle => 'Spill inn stemmen min';

  @override
  String get recName => 'Navnet ditt';

  @override
  String get recNameHint => 'f.eks. Kari';

  @override
  String get recTips => 'Før du begynner';

  @override
  String get recRead => 'Les høyt';

  @override
  String get recConsent =>
      'Jeg samtykker i at Hajánek lager stemmen min ut fra opptaket mitt. Opptaket og stemmen lagres bare på Hajáneks server, og jeg kan slette dem når som helst.';

  @override
  String get recStart => 'Ta opp';

  @override
  String get recStop => 'Ferdig';

  @override
  String get recReadHint =>
      'Mens du tar opp, følger teksten med deg. Hvis den kommer foran eller bak, trykker du på linjen du leser.';

  @override
  String get recReadyHint => 'les videre, den stopper av seg selv etter 30 s';

  @override
  String get recPlay => 'Lytt';

  @override
  String get recPause => 'Stopp';

  @override
  String get recAgain => 'Ta opp på nytt';

  @override
  String get recUpload => 'Send';

  @override
  String get recUploading => 'Sender…';

  @override
  String get recNoMic =>
      'Dette krever tilgang til mikrofonen — tillat det i Innstillinger.';

  @override
  String get recFailed => 'Opptaket mislyktes. Prøv igjen.';

  @override
  String get pairTv => 'Koble til en TV';

  @override
  String get pairTvSub => 'Da leser stemmen din eventyrene på TV-en også';

  @override
  String get pairTvHelp =>
      'På TV-en åpner du Hajánek → Stemme → Koble til telefon. En sekssifret kode vises.';

  @override
  String get pairCode => 'Kode fra TV-en';

  @override
  String get pairConfirm => 'Koble til';

  @override
  String get pairTvDone =>
      'TV-en er tilkoblet. Stemmene lastes ned til den av seg selv.';

  @override
  String get pairBadCode =>
      'Koden stemmer ikke eller har utløpt. Sjekk den på TV-en.';

  @override
  String get tvVoice => 'Stemme';

  @override
  String get tvBackground => 'Bakgrunn';

  @override
  String get tvSettings => 'Innstillinger';

  @override
  String get tvOn => 'på';

  @override
  String get tvOff => 'av';

  @override
  String get tvPause => 'Pause';

  @override
  String get tvResume => 'Fortsett';

  @override
  String get tvFavourite => 'Favoritt';

  @override
  String get tvUnfavourite => 'Fjern fra favoritter';

  @override
  String get tvJukeboxSub => 'Velg en bakgrunn, den spiller uten eventyr';

  @override
  String get tvBalance => 'Stemme ↔ bakgrunn';

  @override
  String get voiceSystemTv => 'TV-ens stemme';

  @override
  String get voiceSystemTvSub => 'Uten internett, hvis TV-en snakker engelsk';

  @override
  String get voiceParentTvHint =>
      'En forelders stemme spilles inn på telefonen. Koble TV-en til telefonen, så lastes stemmene ned hit av seg selv.';

  @override
  String get voiceHintTitleTv => 'TV-en har ingen engelsk stemme';

  @override
  String get voiceHintTv =>
      'En forelders stemme kan lese eventyrene: spill den inn på telefonen og koble til TV-en (Stemme → Koble til telefon). Uten den spilles bare bakgrunnen.';

  @override
  String get pairTitle => 'Koble til telefon';

  @override
  String get pairSub => 'En forelders stemme spilles inn på telefonen';

  @override
  String get pairInstructions =>
      'På telefonen åpner du Hajánek → Stemme → Koble til en TV og skriver inn koden';

  @override
  String get pairWaiting => 'Venter på telefonen…';

  @override
  String get pairDone => 'Tilkoblet. Stemmene lastes nå ned til TV-en.';

  @override
  String get pairExpired => 'Koden har utløpt.';

  @override
  String get pairNewCode => 'Ny kode';

  @override
  String get pairClose => 'Ferdig';

  @override
  String get pairPhone => 'Koble til en annen telefon';

  @override
  String get pairPhoneSub =>
      'Da leser stemmen din eventyrene på den andre telefonen også';

  @override
  String get pairPhoneHelp =>
      'På den andre telefonen åpner du Hajánek → Stemme → Hent en stemme fra en telefon. En sekssifret kode vises.';

  @override
  String get pairPhoneCode => 'Kode fra den andre telefonen';

  @override
  String get pairPhoneBadCode =>
      'Koden stemmer ikke eller har utløpt. Sjekk den på den andre telefonen.';

  @override
  String get receiveVoice => 'Hent en stemme fra en telefon';

  @override
  String get receiveVoiceSub =>
      'En stemme en forelder har spilt inn på en annen telefon';

  @override
  String get receiveInstructions =>
      'På telefonen med den innspilte stemmen åpner du Hajánek → Stemme → Koble til en annen telefon og skriver inn koden';

  @override
  String get pairPhoneDone =>
      'Telefonene er koblet sammen. Stemmene lastes ned av seg selv.';

  @override
  String minutes(int n) {
    return '$n min';
  }

  @override
  String detailAge(String age) {
    return 'alder $age';
  }

  @override
  String playerIntroLeft(String left) {
    return 'Eventyret starter om $left';
  }

  @override
  String get sectionUvod => 'Finne roen';

  @override
  String get sectionVstup => 'Inn i eventyret';

  @override
  String get sectionPribeh => 'Historien';

  @override
  String get sectionDojezd => 'Nedtrapping';

  @override
  String settingsCatalogVersion(int v) {
    return 'Katalogversjon $v';
  }

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String voiceDownloading(int done, int total) {
    return 'Laster ned stemme: $done av $total setninger';
  }

  @override
  String voiceDeleteConfirm(String name) {
    return 'Slette stemmen «$name»? Opptaket og alle setningene slettes fra telefonen og fra serveren.';
  }

  @override
  String recMinHint(int s) {
    return 'du kan avslutte etter $s s';
  }

  @override
  String get balanceVoiceOnly => 'Bare stemme';

  @override
  String get balanceMoreVoice => 'Mer stemme';

  @override
  String get balanceEven => 'Likt';

  @override
  String get balanceMoreBackground => 'Mer bakgrunn';

  @override
  String get balanceBackgroundOnly => 'Bare bakgrunn';

  @override
  String get languageTitle => 'Språk';

  @override
  String get languageSub => 'Språk for appen, eventyrene og stemmen';

  @override
  String get languageSystem => 'Som telefonen';

  @override
  String get playerChannel => 'Avspilling';

  @override
  String get languageTalesFallback =>
      'Eventyrene finnes ikke på dette språket ennå, så de spilles på engelsk.';
}
