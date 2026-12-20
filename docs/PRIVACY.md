# Hajánek: zásady ochrany soukromí

Platné od 20. 12. 2026.

Hajánek je aplikace s pohádkami a zvuky na usínání. Je určená rodičům,
kteří ji pouštějí dětem. Je zdarma, bez reklam a bez účtu. Posílá anonymní
statistiky používání, které se dají kdykoli vypnout. Webová verze těchto
zásad: `docs/privacy.html`.

## Anonymní statistiky používání

- **Co se posílá:** appka se otevřela nebo šla do pozadí (a jestli přitom
  hrála pohádka nebo zvuky), která obrazovka se zobrazila a jak dlouho, která
  pohádka se spustila (hlas, rituál, časovač) a jak přehrávání skončilo
  (dohrálo, zastavil ho rodič nebo časovač, kolik procent zaznělo, kolik
  minut to trvalo), jaký časovač se nastavil, první použití funkcí (jukebox,
  oblíbené, uložený mix, časovač…), zobrazené chyby, dočtení pohádky do
  konce, žádost o okno s hodnocením v obchodě a otevření stránky obchodu z
  Nastavení (ne jestli a jak jste hodnotili). K tomu verze appky,
  platforma, jazyk appky, telefon nebo televize a dvě hrubá pásma (kolikrát
  se appka spustila, před kolika dny začalo měření). Úplný seznam:
  [`docs/telemetry.md`](telemetry.md).
- **Proč:** abychom viděli, kolik lidí se dostane k první dohrané pohádce,
  jestli se pohádky dohrávají a kde appka zlobí.
- **Bez identifikátorů:** žádné jméno, e-mail, účet, identifikátor zařízení
  ani reklamní identifikátor, žádný přesný model zařízení ani text, který do
  appky napíšete. Relace má náhodné číslo, které žije jen v paměti; dvě
  relace nejde spojit.
- **Nic o dítěti, nic o nahrávkách:** oslovení dítěte se neposílá. U hlasu
  rodiče se zaznamená jen to, že se funkce použila, nikdy nahrávka, její
  délka, jméno hlasu ani text souhlasu.
- **Kdo je dostává:** vývojář na vlastním serveru v EU (Česko). Nikdo další,
  žádná analytická firma ani jiná třetí strana. IP adresa se neukládá, slouží
  jen k určení země; země je jediný údaj o poloze.
- **Jak dlouho:** 12 měsíců. Offline čeká v zařízení nejvýš 500 záznamů.
- **Jak je vypnout:** Nastavení → Anonymní statistiky používání. Čekající
  záznamy se hned smažou a nic dalšího se neposílá.

## Co appka nesbírá

- Žádný účet, jméno, e-mail ani telefonní číslo (náhodné číslo zařízení
  vznikne jen při propojení kvůli hlasu rodiče, viz níže).
- Žádná reklama, analytika třetích stran, sledování ani reklamní
  identifikátory.
- Nic o dítěti. Dítě appku jen poslouchá.
- Appka z obchodů nepoužívá mikrofon.
- Přesnou polohu (jen zemi, viz výše).

## Co zůstává jen v zařízení

Oblíbené pohádky, vlastní mixy zvuků a nastavení (časovač, hlasitost,
rituál), a pro statistiky den začátku měření, počítadlo spuštění a použité
funkce. Kvůli žádosti o hodnocení v obchodě si appka pamatuje, kolik dní se
používala, kolik pohádek se dočetlo a kdy se naposledy zeptala; okno s
hvězdičkami ukazuje systém a appka se nedozví, jestli a jak jste hodnotili.
Nic z toho se nikam neposílá a smaže se to s odinstalováním appky.

## Stahování nových pohádek

Appka si občas stáhne katalog pohádek ze služby GitHub Pages
(`lioilsources.github.io`). Neposílá při tom nic o sobě ani o vás (statistiky
jdou zvlášť, viz výše). GitHub
ale vidí IP adresu zařízení, stejně jako u každé webové stránky. Zásady
GitHubu:
<https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement>.

## Hlas, který čte pohádky

Pohádky zdarma v češtině čte hlas, který je přibalený přímo v appce (hotové
nahrávky; nic se kvůli němu neposílá). Ostatní pohádky, a všechny, když si
vyberete hlas telefonu, čte řečový engine, který je součástí telefonu nebo televize. Řídí ho
výrobce zařízení (Apple, Google) a platí pro něj jeho zásady. Podle
nastavení zařízení může text pohádky zpracovat i online.

## Hlas z jiného telefonu (hlas rodiče)

Tato část platí jen tehdy, když zařízení s jiným telefonem sami propojíte
(Hlas → Přijmout hlas z telefonu, na televizi Propojit s telefonem). Dokud to
neuděláte, appka se serverem pro hlasy nemluví.

- **Co vznikne na serveru:** náhodné číslo zařízení (bez vazby na jméno,
  e-mail nebo účet; klíč k němu je v zabezpečeném úložišti zařízení), čas
  jeho vytvoření, šestimístný kód pro propojení (platí 10 minut, záznam o něm
  se drží zhruba den, déle jen do dalšího párování) a to, která zařízení
  patří k sobě. Appka si pak od serveru vyžádá pohádky v tom hlasu, takže
  server ví, pro které pohádky se hlas chystá.
- **Co vidí propojená zařízení:** hlasy toho druhého a jejich jména. Smazat
  hlas může jen telefon, na kterém vznikl; zmizí pak i z propojených.
- **K čemu:** jen aby pohádky četl vybraný hlas. Nic z toho se nespojuje se
  statistikami, neprodává ani nepředává k reklamě.
- **Kde:** na vlastním serveru vývojáře v EU (Česko). Spojení jde šifrovaně
  přes síť Cloudflare, která při tom vidí IP adresu. Náš server běžné
  požadavky zaznamenává bez IP adresy; objevit se může jen v záznamu o chybě
  spojení.
- **Jak dlouho:** dokud nepožádáte o smazání. Odinstalování smaže hlas
  v zařízení, číslo zařízení na serveru zůstane. Napište na
  business@olin.now a uveďte přibližný čas propojení, podle něj ho najdeme.

**Nahrávání hlasu** ve verzi z obchodů není a appka o mikrofon nežádá. Je jen
ve zkušební verzi: na server se při něm odešle nahrávka (do 30 s), jméno
hlasu a text souhlasu, který rodič přečte. Hlas vzniká na vlastním počítači
vývojáře, ne u cizí služby, a použije se jen ke čtení pohádek. Nahrávku
i hotový hlas smaže rodič v appce; tím souhlas odvolá.

## Děti

Hajánek ovládá rodič; dítě jen poslouchá. Appka není zařazená do kategorie
Kids v App Store ani do programu Families v Google Play. Statistiky
neobsahují nic, co by identifikovalo člověka.

## Kontakt

Dotazy a žádosti podle GDPR posílejte na business@olin.now, přes
<https://github.com/lioilsources/Hajanek/issues> nebo přes
<https://olin.now/hajanek>.

## Změny

Každá nová položka ve statistikách i funkce, která by sbírala jiná data,
se tu doplní dřív, než se
v appce objeví, a změní se datum nahoře.
