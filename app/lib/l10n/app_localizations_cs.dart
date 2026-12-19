// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get homeJukebox => 'Jukebox zvuků';

  @override
  String get homeJukeboxSub => 'Jen podkres, bez pohádky';

  @override
  String get homeTales => 'Pohádky';

  @override
  String get homeNowPlaying => 'Právě hraje';

  @override
  String get detailVoice => 'Hlas';

  @override
  String get detailNoScript => 'Text pohádky se nepodařilo načíst.';

  @override
  String get detailBackground => 'Podkres';

  @override
  String get detailRecommended => 'Doporučený';

  @override
  String get detailNoBackground => 'Bez podkresu';

  @override
  String get detailRitual => 'Rituál „dobrou noc“';

  @override
  String get detailRitualSub =>
      'Nejdřív jen podkres, po pohádce ještě chvíli hraje';

  @override
  String get detailPlay => 'Spustit';

  @override
  String get detailFavourite => 'Oblíbená';

  @override
  String get playerIntro => 'Jen podkres…';

  @override
  String get playerStartNow => 'Začít hned';

  @override
  String get playerVoice => 'Pohádka';

  @override
  String get playerTail => 'Podkres doznívá';

  @override
  String get playerFadeOut => 'Utichá…';

  @override
  String get playerDone => 'Dobrou noc';

  @override
  String get playerMixer => 'Jukebox';

  @override
  String get playerBalance => 'Hlas ↔ podkres';

  @override
  String get playerBackground => 'Podkres';

  @override
  String get playerStop => 'Zastavit';

  @override
  String get playerNothing => 'Nic nehraje';

  @override
  String get mixerTitle => 'Jukebox zvuků';

  @override
  String get mixerMain => 'Hlavní zvuk';

  @override
  String get mixerSecondary => 'Vedlejší zvuk';

  @override
  String get mixerAddLayer => 'Přidat vrstvu';

  @override
  String get mixerPresets => 'Předvolby';

  @override
  String get mixerSavePreset => 'Uložit předvolbu';

  @override
  String get mixerPresetName => 'Název předvolby';

  @override
  String get mixerSave => 'Uložit';

  @override
  String get mixerCancel => 'Zrušit';

  @override
  String get mixerDeletePreset => 'Smazat předvolbu?';

  @override
  String get mixerDelete => 'Smazat';

  @override
  String get mixerRemoveLayer => 'Odebrat vrstvu';

  @override
  String get mixerGroupNature => 'Přírodní zvuky';

  @override
  String get mixerGroupMusic => 'Ukolébavky';

  @override
  String get timerTitle => 'Časovač';

  @override
  String get timerOff => 'Vypnuto';

  @override
  String get timerEndOfTale => 'Po dohrání';

  @override
  String get settingsTitle => 'Nastavení';

  @override
  String get settingsBreathing => 'Dýchající kruh';

  @override
  String get settingsBreathingSub => 'Jediný pohyb na obrazovce přehrávače';

  @override
  String get settingsIntro => 'Úvodní podkres (rituál)';

  @override
  String get settingsTail => 'Doznívání podkresu (rituál)';

  @override
  String get settingsTimer => 'Výchozí časovač';

  @override
  String get settingsCatalog => 'Katalog';

  @override
  String get settingsCheckUpdates => 'Zkontrolovat aktualizace';

  @override
  String get settingsChecking => 'Kontroluji…';

  @override
  String get settingsUpToDate => 'Katalog je aktuální';

  @override
  String get settingsUpdated => 'Katalog aktualizován';

  @override
  String get settingsOffline => 'Bez připojení — vše funguje offline';

  @override
  String get settingsVoice => 'Hlas';

  @override
  String get settingsVocative => 'Oslovení dítěte';

  @override
  String get settingsVocativeSub =>
      'V 5. pádě, např. „Aničko“. Zatím se nepoužívá.';

  @override
  String get settingsVocativeNone => 'Nenastaveno';

  @override
  String get settingsPrivacy =>
      'Žádný účet, žádné reklamy, žádná analytika třetích stran. Síť slouží k aktualizaci katalogu a k anonymním statistikám používání, pokud jsou zapnuté.';

  @override
  String get settingsPrivacyCloning =>
      'Žádný účet, žádné reklamy, žádná analytika třetích stran. Síť slouží k aktualizaci katalogu, pro tvůj nahraný hlas a k anonymním statistikám používání, pokud jsou zapnuté.';

  @override
  String get settingsStats => 'Anonymní statistiky používání';

  @override
  String get settingsStatsSub =>
      'Pomáhají zjistit, co v appce funguje. Bez identifikátoru zařízení, nic o dítěti ani o nahrávkách.';

  @override
  String get settingsRate => 'Ohodnotit appku';

  @override
  String get voiceTitle => 'Hlas';

  @override
  String get voiceSystem => 'Hlas telefonu';

  @override
  String get voiceSystemSub => 'Funguje hned a bez internetu';

  @override
  String get voiceRecord => 'Nahrát můj hlas';

  @override
  String get voiceBeta =>
      'Zkušební verze zdarma. Hlas se připravuje několik hodin.';

  @override
  String get voicePending => 'Hlas se připravuje, bude hotový do rána';

  @override
  String get voiceReady => 'Připraveno';

  @override
  String get voiceWaiting => 'Hlas je hotový, čekám na první věty';

  @override
  String get voiceFailed =>
      'Hlas se nepodařilo vytvořit. Zkus nahrávku zopakovat.';

  @override
  String get voiceDelete => 'Smazat hlas';

  @override
  String get voiceCancel => 'Zrušit';

  @override
  String get voiceMissingClips =>
      'Věty, které ještě nejsou stažené, přečte zatím hlas telefonu.';

  @override
  String get voiceHintTitle => 'Telefon nemá český hlas';

  @override
  String get voiceHintIos =>
      'Nainstaluj ho v Nastavení → Zpřístupnění → Předčítání → Hlasy → Čeština (nejlépe Zuzana ve vylepšené kvalitě).';

  @override
  String get voiceHintAndroid =>
      'Nainstaluj ho v Nastavení → Převod textu na řeč → Google → Nainstalovat hlasová data → čeština.';

  @override
  String get voiceHintOk => 'Rozumím';

  @override
  String get recTitle => 'Nahrát můj hlas';

  @override
  String get recName => 'Tvoje jméno';

  @override
  String get recNameHint => 'např. Jana';

  @override
  String get recTips => 'Než začneš';

  @override
  String get recRead => 'Přečti nahlas';

  @override
  String get recConsent =>
      'Souhlasím, aby Hajánek z mé nahrávky vytvořil můj hlas. Nahrávka i hlas jsou jen na serveru Hajánka a kdykoli je smažu.';

  @override
  String get recStart => 'Nahrávat';

  @override
  String get recStop => 'Hotovo';

  @override
  String get recReadHint =>
      'Při nahrávání se text posouvá s tebou. Ťukni na řádek, který právě čteš, když se rozejdete.';

  @override
  String get recReadyHint => 'čti dál, po 30 s se zastaví samo';

  @override
  String get recPlay => 'Poslechnout';

  @override
  String get recPause => 'Zastavit';

  @override
  String get recAgain => 'Nahrát znovu';

  @override
  String get recUpload => 'Odeslat';

  @override
  String get recUploading => 'Odesílám…';

  @override
  String get recNoMic =>
      'Bez přístupu k mikrofonu to nejde — povol ho v Nastavení.';

  @override
  String get recFailed => 'Nahrávání se nepodařilo. Zkus to prosím znovu.';

  @override
  String get pairTv => 'Propojit televizi';

  @override
  String get pairTvSub => 'Tvůj hlas pak bude číst pohádky i v televizi';

  @override
  String get pairTvHelp =>
      'Na televizi otevři Hajánek → Hlas → Propojit s telefonem. Ukáže se šestimístný kód.';

  @override
  String get pairCode => 'Kód z televize';

  @override
  String get pairConfirm => 'Propojit';

  @override
  String get pairTvDone =>
      'Televize je propojená, hlasy se do ní stáhnou samy.';

  @override
  String get pairBadCode =>
      'Tenhle kód nesedí nebo už vypršel. Zkontroluj ho na televizi.';

  @override
  String get tvVoice => 'Hlas';

  @override
  String get tvBackground => 'Podkres';

  @override
  String get tvSettings => 'Nastavení';

  @override
  String get tvOn => 'zapnuto';

  @override
  String get tvOff => 'vypnuto';

  @override
  String get tvPause => 'Pauza';

  @override
  String get tvResume => 'Pokračovat';

  @override
  String get tvFavourite => 'Oblíbená';

  @override
  String get tvUnfavourite => 'Odebrat z oblíbených';

  @override
  String get tvJukeboxSub => 'Vyber podkres, hraje bez pohádky';

  @override
  String get tvBalance => 'Hlas ↔ podkres';

  @override
  String get voiceSystemTv => 'Hlas televize';

  @override
  String get voiceSystemTvSub => 'Bez internetu, pokud televize umí česky';

  @override
  String get voiceParentTvHint =>
      'Hlas rodiče se nahrává v telefonu. Propoj televizi s telefonem a hlasy se sem stáhnou samy.';

  @override
  String get voiceHintTitleTv => 'Televize nemá český hlas';

  @override
  String get voiceHintTv =>
      'Pohádky přečte hlas rodiče: nahraj ho v telefonu a propoj televizi (Hlas → Propojit s telefonem). Bez něj hraje jen podkres.';

  @override
  String get pairTitle => 'Propojit s telefonem';

  @override
  String get pairSub => 'Hlas rodiče se nahrává v telefonu';

  @override
  String get pairInstructions =>
      'V telefonu otevři Hajánek → Hlas → Propojit televizi a zadej kód';

  @override
  String get pairWaiting => 'Čekám na telefon…';

  @override
  String get pairDone => 'Propojeno. Hlasy se teď stahují do televize.';

  @override
  String get pairExpired => 'Kód vypršel.';

  @override
  String get pairNewCode => 'Nový kód';

  @override
  String get pairClose => 'Hotovo';

  @override
  String get pairPhone => 'Propojit další telefon';

  @override
  String get pairPhoneSub =>
      'Tvůj hlas pak bude číst pohádky i na druhém telefonu';

  @override
  String get pairPhoneHelp =>
      'Na druhém telefonu otevři Hajánek → Hlas → Přijmout hlas z telefonu. Ukáže se šestimístný kód.';

  @override
  String get pairPhoneCode => 'Kód z druhého telefonu';

  @override
  String get pairPhoneBadCode =>
      'Tenhle kód nesedí nebo už vypršel. Zkontroluj ho na druhém telefonu.';

  @override
  String get receiveVoice => 'Přijmout hlas z telefonu';

  @override
  String get receiveVoiceSub => 'Hlas, který rodič nahrál na jiném telefonu';

  @override
  String get receiveInstructions =>
      'Na telefonu s nahraným hlasem otevři Hajánek → Hlas → Propojit další telefon a zadej kód';

  @override
  String get pairPhoneDone => 'Telefony jsou propojené, hlasy se stáhnou samy.';

  @override
  String minutes(int n) {
    return '$n min';
  }

  @override
  String detailAge(String age) {
    return 'věk $age';
  }

  @override
  String playerIntroLeft(String left) {
    return 'Pohádka začne za $left';
  }

  @override
  String get sectionUvod => 'Úvod';

  @override
  String get sectionVstup => 'Vstup';

  @override
  String get sectionPribeh => 'Příběh';

  @override
  String get sectionDojezd => 'Dojezd';

  @override
  String settingsCatalogVersion(int v) {
    return 'Verze katalogu $v';
  }

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String voiceDownloading(int done, int total) {
    return 'Stahuji hlas: $done z $total vět';
  }

  @override
  String voiceDeleteConfirm(String name) {
    return 'Smazat hlas „$name“? Nahrávka i všechny věty se smažou z telefonu i ze serveru.';
  }

  @override
  String recMinHint(int s) {
    return 'dokončit jde po $s s';
  }

  @override
  String get balanceVoiceOnly => 'Jen hlas';

  @override
  String get balanceMoreVoice => 'Víc hlasu';

  @override
  String get balanceEven => 'Vyrovnaně';

  @override
  String get balanceMoreBackground => 'Víc podkresu';

  @override
  String get balanceBackgroundOnly => 'Jen podkres';

  @override
  String get languageTitle => 'Jazyk';

  @override
  String get languageSub => 'Jazyk aplikace, pohádek i hlasu';

  @override
  String get languageSystem => 'Podle telefonu';

  @override
  String get playerChannel => 'Přehrávání';

  @override
  String get languageTalesFallback =>
      'Pohádky v tomto jazyce zatím nejsou, hrají anglicky.';
}
