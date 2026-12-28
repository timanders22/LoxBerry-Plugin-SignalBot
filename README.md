# LoxBerry-Plugin Signal Bot

Ein **vollwertiger, lokaler Messenger-Bot** fuer LoxBerry. Nutzer schicken per
Signal einen Befehl im Klartext — `alarmanlage unscharf` — und der Miniserver
fuehrt ihn aus. Umgekehrt meldet Loxone in denselben Chat zurueck.

Alles laeuft auf dem eigenen Geraet: signal-cli haengt sich als Zweitgeraet an
ein bestehendes Signal-Konto, die Nachrichten sind Ende-zu-Ende verschluesselt,
ein Cloud-Dienst ist nicht beteiligt.

## Neu in 0.9.50

- **Ansage „Ausfall“ berichtigt:** Die halbe Stunde bis zur Ansage zählt nur noch Zeit, in der der Bot es wirklich versucht hat. Bisher zählte eine Pause des LoxBerry oder eine Aktualisierung mit; danach genügte ein einziger Fehlversuch. Ohne eingerichtetes Konto kommt keine Ansage mehr.
- Kommt eine Ansage hinzu, während eine andere läuft, wird sie gleich danach gesprochen. Bisher blieb sie bis zum nächsten Anlass liegen. Hat sich die Störung bis dahin erledigt, entfällt sie. Tritt dieselbe Störung bald nach der Entwarnung wieder ein und hält an, kommt die zweite Ansage, sobald die eingestellte Sperre („Dieselbe Ansage höchstens einmal in“) vorbei ist; bisher blieb sie aus. Wird die Ansage eingeschaltet, während die Störung schon besteht, kommt sie nach der üblichen Wartezeit einmal; bisher blieb sie aus.
- **Volle oder gesperrte Speicherkarte:** Auch wenn sich der Datenordner nicht beschreiben lässt, wird ein Ausfall jetzt einmal angesagt. Bisher blieb die Ansage dann aus.
- **Dienst bewusst angehalten:** Solange signal-cli über „Dienst anhalten“ steht, sagt das Plugin keinen Ausfall mehr an, und der Healthcheck gibt dazu nur einen Hinweis statt eines Fehlers. Ein vorher angesagter Ausfall ist mit dem Anhalten erledigt: Hält die Störung nach dem nächsten Start an, wird sie neu angesagt; läuft der Dienst wieder, kommt keine verspätete Entwarnung. Ein Neustart und eine Aktualisierung ändern daran nichts.
- **„Dienst anhalten“ hält jetzt:** Bisher startete die Selbstheilung einen angehaltenen signal-cli-Dienst nach rund einer Minute wieder. Jetzt bleibt er stehen, bis Sie ihn starten oder der LoxBerry neu startet; bis dahin wird nichts gesendet und nichts empfangen. Das steht auch am Knopf im Reiter *Test*. Nach einem Absturz startet die Selbstheilung den Dienst weiterhin.
- Ist unter *Einstellungen* ein signal-cli auf einem anderen Gerät oder in einem Container eingetragen, startet die Selbstheilung bei dessen Ausfall den eigenen Dienst des Plugins nicht mehr. Die Ansage „Ausfall“ kommt wie bisher.
- **Healthcheck bei voller oder gesperrter Speicherkarte:** Lassen sich Daten- oder Konfigurationsordner des Plugins nicht beschreiben, nennt der Healthcheck das jetzt als Warnung.
- **Meldungen von Midea2Lox:** SignalBot nimmt jetzt auch Meldungen eines Plugins an, dessen Ordnername Großbuchstaben enthält. Bisher wies es sie ab; betroffen war Midea2Lox.

## Neu in 0.9.49

- **Healthcheck in allen Plugins gleich:** Der Healthcheck läuft jetzt über ein gemeinsames Modul. Die Meldungen gibt es in Deutsch und Englisch, ein Fehler nennt den Namen des Plugins, und bricht die Selbstprüfung ab, steht das da statt eines Fragezeichens. Neu geprüft werden das MQTT-Gateway und der Meldungs-Leser. Kommen seit mehr als 15 Minuten keine Nachrichten an, ist das ein Fehler, vorher eine Warnung. Ohne verknüpftes Konto steht dort „Noch nicht eingerichtet“.
- Fehlt in der `general.json` die Angabe, ob das MQTT-Gateway von selbst startet (LoxBerry 3.0), gilt es jetzt wie bei LoxBerry selbst als eingeschaltet. Bisher meldete das Plugin dort zu Unrecht, das Gateway sei aus.
- **Einstellungen gehen nicht mehr verloren:** Fehlt die Einstellungsdatei, ist sie leer oder beschädigt, holt das Plugin sie jetzt immer aus seiner Zweitschrift zurück. Bisher legte es bei einer fehlenden oder beschädigten Datei teils neue Vorgaben an oder tat nichts. Eine beschädigte Datei bleibt als `signalbot.json.kaputt` daneben liegen.
- Wird eine abgebrochene Aktualisierung wiederholt, etwa nach einem Stromausfall, kommen Einstellungen und Daten auf den Stand davor zurück.
- Springt die Uhr des LoxBerry während einer Aktualisierung zurück, ruht der Hintergrundlauf trotzdem bis zu ihrem Ende. Bisher konnte er mitten in der Aktualisierung anlaufen.

## Neu in 0.9.48

- **Behoben – doppelte Einträge nach einem Update:** Seit 0.9.45 hängte jedes Update das Ereignisprotokoll und die Warteschlange ein zweites Mal an sich selbst an. Wartete beim Update eine Nachricht, zum Beispiel aus der Nachtruhe, wäre sie danach zweimal gesendet worden. Jetzt wird jeder Eintrag nur einmal zurückgespielt; doppelte Einträge aus früheren Updates verschwinden mit diesem Update.
- **Behoben – unnötige Warnung beim Update:** Der Bot läuft während des Updates weiter, damit keine Nachricht verloren geht, und schreibt dabei seine eigenen Dateien. Das Installationsprotokoll meldete deshalb „ansage_flanke.json hat die neue Installation schon angelegt“. Der gesicherte Stand wird jetzt zurückgespielt, die Warnung entfällt.
- Lässt sich das Protokoll oder die Warteschlange nicht zurückspielen, bleibt die Sicherung liegen, und das Installationsprotokoll nennt den Ort. Bisher wurde sie trotzdem gelöscht.

## Neu in 0.9.47

- **Reiter „Schaubild“:** Er zeigt, ob der Bot empfängt und Befehle annimmt, die letzten 24 Stunden als Zeitleiste (Befehle mit Ergebnis, Abweisungen, Zeiten der Sperre) und je eingerichtetem Befehl, was er auslöst und wann er zuletzt lief. Rufnummern und Nachrichtentexte stehen nicht darin. Sperren und Freigeben lassen sich dort auslösen; ab Werk ist nur das Ansehen und Probieren an, gesendet wird erst mit dem Haken im Reiter. Der Verlauf kommt aus dem vorhandenen Ereignisprotokoll; ist es ausgeschaltet, bleibt er leer.
- Der gelbe Kasten über den Reitern zeigt bei ungültigen Angaben zur Sprachausgabe jetzt den Stand, der wirklich gilt (die Ansage ist aus).
- Der gelbe Kasten und *Einstellungen zurückspielen* nennen jetzt den Grund, aus dem eine Angabe zur Sprachausgabe nicht gilt.
- **Berichtigt – Entfernen eines anderen Plugins:** LoxBerry ruft beim Entfernen eines Plugins auch die Entfernungsskripte der Plugins auf, deren Name gleich beginnt. Dieses Plugin prüft jetzt, ob es selbst gemeint ist, und tut sonst nichts.
- Das Entfernungsskript erkennt das LoxBerry-Verzeichnis nur noch an, wenn darin `config/system/general.json` liegt.
- Beschriftungen sind mit ihrem Eingabefeld verbunden: Ein Klick auf den Text setzt den Cursor in das Feld, und ein Vorleseprogramm nennt es.
- Kommt ein Eingabewert als Liste statt als Text, antwortet das Plugin mit „400“ und einer Erklärung statt mit einer PHP-Meldung.
- Reiter *Test*: Ist ein Eintrag der Sprachausgabe ungültig, nennt die Prüfzeile ihn samt Grund. Bisher stand dort nur, dass die Ansage aus ist.

## Neu in 0.9.46

- Gemeinsames Sprachmodul 1.5.1 (Beitrag von Liver64, AWM-Abfuhr PR #4): Ist das Plugin Sonos4Lox auf demselben LoxBerry installiert und sind dort Zonen eingerichtet, wird die Sonos-Zone (Sprachausgabe und weitere Ausgabeziele) aus einer Liste gewählt statt von Hand eingetippt. Ohne Sonos4Lox bleibt das Eingabefeld. Ein gespeicherter Zonenname, den Sonos4Lox nicht mehr kennt, bleibt erhalten und wählbar.

## Neu in 0.9.44

- **Themen-Präfix auf einem gemeinsamen Bereich (Entscheidung des Hausherrn 23.11.2026 „Nur gemeinsame Bereiche“):** Ein MQTT-Präfix, das einer der gemeinsamen Bereiche unter `haus/` ist oder darin beginnt (`haus/<bereich>` bzw. `haus/<bereich>/…` für abfahrt, abfuhr, alarm, ansage, anwesenheit, energie, fahrzeug, kalender, klima, pv, raumklima, sonne, speicher, strompreis, szene, tag, tuer, usv, wetter), weisen Speichern im Reiter *MQTT* und das Zurückspielen einer Sicherung jetzt mit Namen ab: Dort liefern die Plugins einander Zustände ohne eigenes Präfix. `haus` allein und andere Präfixe unter `haus/` (etwa `haus/fenster`) bleiben erlaubt; Groß und Klein zählen wie bei MQTT. Ist ein solches Präfix schon gespeichert, ändert sich am Betrieb nichts – das Plugin sendet weiter darunter, nennt es einmal im Protokoll, und der Reiter *Test* zeigt die Zeile „Liegt das Themen-Präfix außerhalb der gemeinsamen Bereiche unter haus/?“ rot. Liste und Texte kommen aus dem gemeinsamen Modul `haus_bereiche.php`.
- **Gespeicherte Einstellungen, die beim Laden nicht gelten (Entscheidung des Hausherrn 23./24.11.2026, Regeln/05 „Lade-Beanstandungen“):** Trägt die Datei `signalbot.json` einen ungültigen Wert (von Hand bearbeitet oder aus einer alten Fassung), verwendet der Bot für den Betrieb weiter einen sicheren Wert, sagt es aber jetzt: ein gelber Kasten über den Reitern nennt jedes Feld mit gespeichertem und verwendetem Wert, der Reiter *Test* zeigt die Zeile „Gelten die gespeicherten Einstellungen beim Laden so, wie sie gespeichert sind?“ rot, und das Protokoll nennt die Namen einmal je Änderung. Bis 0.9.43 geschah das still: Eine ungültige Stufe eines Befehls wurde „sofort“ (der PIN-Schutz fiel weg), die Liste der erlaubten Rufnummern wurde gekürzt, ein Aktionstoken außerhalb des Musters wurde durch ein neues ersetzt, und die bereinigten Werte wurden in die Datei zurückgeschrieben. Jetzt bleibt die Datei, wie sie ist: Speichern behält bei einem genannten Feld, das Sie nicht ändern, den gespeicherten Wert; die angezeigten Werte übernimmt nur der Knopf „Angezeigte Werte übernehmen“ mit gesetztem Haken. Ein vorhandenes Aktionstoken wird nie mehr ersetzt (ein neues entsteht nur, wenn es fehlt), und die Datei wird auch mit einem formwidrigen Token vervollständigt. Token und PIN erscheinen in keiner Meldung mit ihrem Wert, das Protokoll nennt keinen Wert. Gemeinsames Sicherungsmodul 1.3.0.
- **Statusmeldungen der anderen Plugins unter `haus/meldung` (Auftrag des Hausherrn 23.11.2026):** Neuer Haken
  „Meldungen unter haus/meldung annehmen“ im Reiter *Einstellungen*, ab Werk aus. Nach einem Update ist er an, wenn unter
  „Meldungen anderer Plugins annehmen von“ schon ein Plugin freigegeben ist (Entscheidung des Hausherrn 24.11.2026), sonst aus. Ist er an, hält
  ein eigener Begleitprozess (`bin/sg_meldung.php`, vom Wecker gestartet wie der Haus-Leser) das Abo `haus/meldung/+`.
  Plugins mit eingeschalteten „Meldungen an SignalBot“ (gemeinsames Modul `meldung.php`) schicken dorthin JSON
  `{"text", "dringend", "anlass", "zeit"}`, nie retained. Angenommen wird nur von Ordnern, die unter „Meldungen anderer
  Plugins annehmen von“ angehakt sind; danach gilt derselbe Weg wie für `<präfix>/befehl/plugin/<ordner>` (Bremse,
  Ziele, Nachtruhe, Ordner in eckigen Klammern). Quittung auf `haus/meldung/<ordner>/quittung`, nie retained:
  `angenommen` oder `abgelehnt: <Grund>`; dieselbe Nutzlast desselben Absenders binnen 60 s wird als `wiederholt`
  abgelehnt, eine zurückbehaltene Meldung ohne Quittung verworfen. Der Reiter *Test* zeigt, ob der Leser verbunden ist
  und was zuletzt ankam. Der alte Weg über die Befehlsbrücke bleibt unverändert.
- **Ordnernamen mit Bindestrich:** „Meldungen anderer Plugins annehmen von“ listet und nimmt jetzt auch Plugins wie
  `chromecast-4lox-ng` und `smartmeter-classic` an (bisher nur `a-z`, `0-9`, `_`). Über die Befehlsbrücke
  (`plugin/<ordner>`) erreichen sie SignalBot weiter nicht, unter `haus/meldung/<ordner>` schon.
- **Formwidriges Aktionstoken gilt weiter (Entscheidung des Hausherrn 24.11.2026):** Ein gespeichertes Aktionstoken, das nicht aus mindestens 24 Buchstaben und Ziffern besteht, sperrte bisher den Endpunkt für Loxone (503 `NICHT_EINGERICHTET`, auch auf das richtige Token). Jetzt sperrt nur ein fehlendes oder leeres Token; ein formwidriges gilt weiter, bleibt unverändert und steht als Hinweis im Reiter *Test*.

## Neu in 0.9.43

- Gemeinsames Sprachmodul 1.5.0 (Entscheidung des Hausherrn 22.11.2026): Die Nachtruhe der Ansagen kann an Nicht-Schultagen (Samstag, Sonntag, Feiertage, Ferien) später enden. Neues Feld „Nachtruhe an Nicht-Schultagen bis“ bei „Wann gesprochen wird“, ab Werk leer: Dann gilt die Zeit, die im Plugin Ferien und Feiertage eingestellt ist (MQTT-Thema `haus/ansage/nachtruhe_frei_bis`); ohne sie endet die Nachtruhe wie an Schultagen. Ob heute ein Schultag ist, sagt `haus/kalender/heute/frei` (nur bei `haus/kalender/datum` = heute); ohne diese Aussage zählen nur Samstag und Sonntag. Dringende Ansagen übergehen die Nachtruhe wie bisher. Ohne Vorgabe und ohne eigene Zeit ändert sich nichts.
- Reiter Test: neue Zeile zum Ende der Nachtruhe an Nicht-Schultagen (Quelle der Zeit, Art des heutigen Tages).

## Neu in 0.9.42

- **Berichtigt – unverändertes Speichern des HTTP-Endpunkts:** Im Reiter *Einbindung in Loxone* schrieb ein Speichern ohne Änderung bis 0.9.41 trotzdem „Endpunkt aus“ (bzw. „Endpunkt an“) ins Ereignisprotokoll und „ausgeschaltet“ (bzw. „eingeschaltet“) ins Protokoll. Jetzt entstehen Ereignis und Protokollzeile nur, wenn der Haken wirklich umgestellt wird, mit dem Wortlaut des neuen Zustands; die Meldung oben nennt wie bisher den Zustand. Gemessen auf dem Arbeitsrechner (LoxBerry-Attrappe, PHP 7.4 und 8.4); am Gerät nicht gemessen.

## Neu in 0.9.41

- Die Kopfzeile zeigt jetzt die installierte Fassung, einheitlich in allen Plugins.

## Neu in 0.9.40

- **Geändert – gemeinsame Abfrage der Upgrade-Marke:** Der Minutentakt ruht während einer Aktualisierung jetzt mit dem gemeinsamen Block statt mit der eigenen Abfrage. Inhaltlich gleich; nur die Form ist jetzt die gemeinsame. Ist die Marke eine Stunde oder älter, liegt sie in der Zukunft oder enthält sie keine Unixzeit, gilt sie nicht, damit eine abgebrochene Aktualisierung den Takt nicht dauerhaft stilllegt. Alle Plugins dieser Reihe fragen die Marke mit demselben Block ab. Es wirkt schon beim Update auf diese Fassung, denn der Installer legt die Takte der neuen Fassung vor der Lücke an, und das `preupgrade.sh` der neuen Fassung legt die Marke an. Gemessen in einer Nachstellung des Update-Ablaufs auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Geändert – Befehlsbrücke 1.0.3:** Während einer Aktualisierung legen Wächter und Start der Befehlsbrücke nichts mehr an. Bis 1.0.2 entstanden in der Lücke `befehle/`, die Optionsdateien und die Sperrdatei, bevor die Marke den Start abwies. Gemessen in einer Nachstellung auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Gemeinsames Sprachmodul 1.4.4:** Das Modul bringt einen gemeinsamen Weg mit, die Einstellungen der Sprachausgabe in der Konfiguration zu prüfen: unbekannte Einträge verwerfen, jeden ungültigen Eintrag einzeln nennen und alles mit denselben Sätzen melden. Dieses Plugin ruft diesen Weg nicht auf; an seinem Verhalten ändert sich dadurch nichts. Gemessen auf dem Arbeitsrechner: Abschrift byte-gleich mit der Stammfassung 1.4.4, Abschnitt [ANSAGE] der Sprachdateien um die drei Sätze dieses Wegs ergänzt und gleich der Textdatei 1.4.4 (317 Schlüssel), Syntax unter PHP 7.4 und 8.4; am Gerät nicht gemessen.

## Neu in 0.9.39

- **Verhalten geändert – Einstellungen sichern und zurückspielen über das gemeinsame Sicherungsmodul 1.2.11:** Sichern und Zurückspielen verhalten sich jetzt wie in den übrigen Plugins dieser Reihe.
  - „Einstellungen zurückspielen“ wirkt nur noch mit gesetztem Haken „Ja, die geltenden Einstellungen durch die Sicherung ersetzen“ direkt vor dem Knopf. Ohne Haken wird die Datei nicht gelesen und nichts geändert.
  - Die Sicherung trägt im Kopf das Kennzeichen `LoxBerry-Plugin-SignalBot` und die Fassung. Eine Datei mit fremdem Kennzeichen wird als Ganzes abgewiesen; bis 0.9.38 wurde das Kennzeichen gar nicht geprüft.
  - Sicherungen von 0.9.25 bis 0.9.38 (Kennzeichen „Signal Bot (…)“) werden weiter angenommen. Einstellungen, die eine ältere Sicherung noch nicht kannte, behalten wie bisher ihren geltenden Wert, und die Meldung nennt sie.
  - Sicherungen von 0.9.18 bis 0.9.24 trugen keinen Kopf und werden jetzt abgewiesen; sie sind von einer fremden Datei nicht sicher zu unterscheiden. Bis 0.9.38 wurden sie angenommen.
  - Eine unbekannte Einstellung in einer eigenen Sicherung wird verworfen und mit ihrem Namen genannt; die übrigen Einstellungen werden zurückgespielt. Bis 0.9.38 wurde die ganze Datei abgewiesen.
  - Ein leerer Wert in der Sicherung überschreibt keinen gesetzten mehr; er bleibt stehen und wird genannt. Das gilt auch für die PIN: Eine Sicherung ohne PIN löscht eine gesetzte PIN nicht mehr (bis 0.9.38 hieß es dann „PIN entfernt“). Ebenso bleiben verknüpftes Konto, Gruppen-Kennung und Nachtruhe stehen, wenn sie in der Sicherung leer sind.
  - Einträge der geltenden Einstellungen, die diese Fassung nicht kennt (etwa aus einer Bearbeitung von Hand), fallen beim Zurückspielen weg und werden mit ihrem Namen genannt, nie mit ihrem Wert.
  - Eine Sicherungsdatei, die ein Editor mit einer unsichtbaren Markierung am Anfang (UTF-8-BOM) gespeichert hat, wird gelesen wie ohne sie.
  - Nach dem Zurückspielen sagt die Meldung, dass der Bot nicht neu gestartet wurde; er liest die Einstellungen bei jeder Nachricht und jeder neuen Verbindung zu signal-cli neu. Abo-Datei und Befehlsbrücke folgen wie bisher sofort.
  - Wie bisher: Jeder Wert wird mit derselben Prüfung wie in den Formularen geprüft, eine halb gültige Datei ändert nichts, das Sprechtoken steht nie in der Sicherung, eine PIN im Klartext aus einer alten Sicherung wird als Hash gespeichert.
- **Knopf „Dokumentation“:** `plugin.cfg` nennt jetzt `WEBSITE=` mit diesem Repository; LoxBerry übernimmt die Adresse bei der Installation und zeigt sie in der Plugin-Verwaltung als Knopf.
- Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4, der über einen Webserver die echten Knöpfe drückt und die Sicherungen aller Vorfassungen mit Kopf zurückspielt. Am Gerät nicht gemessen.
- **Sicherungsmodul 1.2.11:** Wandelt ein Plugin beim Zurückspielen eine Sicherung aus einer Textdatei um, sagt die Meldung das jetzt mit einem gemeinsamen Satz, und Mängel darin werden in allen Plugins mit denselben Bezeichnungen genannt. Dieses Plugin wandelt keine Textdateien um; an seinem Verhalten ändert sich dadurch nichts. Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4. Am Gerät nicht gemessen.

## Neu in 0.9.38

- **Schnittstelle für andere Plugins beschrieben:** Im Reiter *Einbindung in Loxone* steht unten der neue Abschnitt *Für andere Plugins: Meldungen in den Chat schicken*, dazu unten in dieser Datei der Abschnitt *Für andere Plugins*. Beschrieben sind beide Wege, auf denen andere Plugins heute Meldungen schicken – MQTT über die Befehlsbrücke ohne Token (so Renault NG und Skoda Connect) und der HTTP-Endpunkt mit Token (so Intercom und Pumpenwacht) –, mit Thema, Nutzlast, Quittung, Antworten, Grenzen und den Haken, die dafür hier gesetzt sein müssen; der Abschnitt zeigt den geltenden Präfix und den Stand dieser Haken. Am Verhalten ändert sich nichts: Themen, Felder und Antworten sind dieselben wie seit 0.9.30.
- **Berichtigt: ein Hilfeabschnitt fehlte.** Der Hilfetext „Zwei Wege zum Bot“ (eigene Nummer als verknüpftes Gerät oder eigene Nummer für den Bot) stand seit 0.9.30 in den Sprachdateien, aber nicht in der Hilfeseite – angezeigt wurde er nie. Jetzt steht er dort, dazu ein Verweis auf den neuen Abschnitt.
- **Berichtigt: zwei Meldungen in Umschrift.** Die Meldungen beim Laden und Auspacken der nativen Bibliothek schrieben „liess“ statt „ließ“.
- Gemessen auf dem Arbeitsrechner: die Oberfläche unter PHP 7.4 und 8.4 gerendert (ohne Konfiguration, mit `{}` und mit der Konfiguration der Vorfassung), die Hilfeseite gegen beide Sprachdateien gezählt. Nicht gemessen an einem LoxBerry.

## Neu in 0.9.37

- **Konfiguration wird vervollständigt:** Fehlen in `signalbot.json` Einstellungen, die eine neuere Fassung mitbringt, trägt der Bot sie jetzt einmal mit ihrer Vorgabe in die Datei ein, beim Start von `bin/sg_bot.php`. Der Wecker startet diese Datei jede Minute; läuft der Bot schon, endet der Aufruf gleich danach. Bisher ergänzte das Plugin fehlende Einstellungen nur beim Lesen; in die Datei kamen sie erst beim nächsten Speichern im Formular. Das Protokoll nennt die ergänzten Namen in einer Zeile, nie die Werte.
- Geschrieben werden die Werte, die in der Datei stehen, plus die fehlenden Vorgaben, unter der Sperre der Konfiguration, mit Rechten 0600 und samt Zweitschrift. Einstellungen, die das Plugin nicht kennt, bleiben stehen; geschrieben wird nur, wenn etwas fehlt. Fehlt in einer eingerichteten Datei `endpunkt_ein`, wird wie beim Lesen 1 eingetragen, der HTTP-Endpunkt bleibt also an; am Verhalten ändert sich nichts.
- Nicht angefasst werden eine fehlende, leere oder beschädigte Datei und eine Datei ohne gültiges Aktionstoken; das bleibt Sache der Selbstheilung. Solange die Marke einer Aktualisierung liegt, geschieht nichts; der erste Weckruf nach dem Ende der Installation holt es nach. Das Aktionstoken selbst wird nie eingetragen.
- Gemessen ist das im Prüfstand unter PHP 7.4 und 8.4 auf dem Arbeitsrechner. Nicht gemessen ist es an einem LoxBerry und nicht an einem echten Start des Bots; die Aufrufstelle ist nur im Quelltext geprüft.
- Leere Objekte (`{}`) in der Datei bleiben beim Vervollständigen erhalten, auch verschachtelte und solche unter unbekannten Schlüsseln; sie werden dabei nicht zu leeren Listen (`[]`).

## Neu in 0.9.36

- Gemeinsames Sprachmodul 1.4.3: Als LoxBerry-Wurzel aus `LBHOMEDIR` gilt für die Sprachausgabe nur noch ein Ordner mit `config/plugins`, `data/plugins` und `config/system/general.json`; bis 1.4.2 genügte `config/system`, und ein Prüfstand oder Rest mit diesem Ordner wurde wie ein LoxBerry gelesen. Auf einem LoxBerry ändert sich nichts.

## Neu in 0.9.35

- Gemeinsames Sprachmodul 1.4.2: Wird eine Ansage bewusst nicht gesprochen (gerade eben schon gesagt, gesperrt oder Ruhezeit), steht das im Protokoll jetzt so – und nicht mehr als Fehler.

## Neu in 0.9.34

- **Update:** Scheitert die Sicherung oder die Marke, bricht das Update ab und die bisherige Fassung bleibt.
- **Sprechtoken:** Ein von Hand eingetragenes Alexa- oder Google-Token wird nicht mehr vom Token des Nachbar-Plugins überschrieben.
- **Formular:** Ein beanstandeter Tafel- oder HomePod-Name bleibt zur Korrektur im Feld stehen.

## Neu in 0.9.33

- Vor einem Download wird jeder offene Ausgabepuffer geleert: PHP-Warnungen oder Reste landen nicht mehr in der heruntergeladenen Datei.

## Neu in 0.9.32

**Ab dieser Fassung sind die Sprachansagen ab Werk an, auch nach einem Update, wenn Sie die Ausgabeart nie gespeichert haben.** Eine gespeicherte Einstellung bleibt, wie sie ist, auch „aus“. **Ausschalten:** Reiter *Einstellungen*, Abschnitt *Sprachansagen*, Ausgabeart **„aus“** wählen und speichern; das bleibt auch nach jedem weiteren Update aus.

* **Was angesagt wird:** nur der Ausfall: Der Empfang über signal-cli steht seit 30 Minuten, und wieder da (nur nach einer angesagten Störung); nachts schweigt das. Nachrichten werden nie vorgelesen.
* **Wohin:** ab Werk zugleich Loxone Music Server (braucht seine Adresse), Google-Lautsprecher über Chromecast4lox (braucht dort ein Standardgerät oder hier den Namen) und Amazon Echo über Alexa-NG. Ein Ziel, das nicht bereitsteht, wird ohne Fehler übergangen; der Abschnitt *Sprachansagen* sagt, was ihm fehlt. Das Sprechtoken der beiden Plugins müssen Sie nicht abschreiben: Es wird übernommen, in der Konfiguration gespeichert und nachgezogen; ein von Hand eingetragenes bleibt.
* **Wann nicht:** Nachtruhe 22 bis 7 Uhr (einstellbar, wird nicht nachgeholt; Dringendes spricht trotzdem), dieselbe Ansage höchstens einmal in 30 Minuten (einstellbar) und solange Loxone das retained MQTT-Thema `haus/ansage/ruhe` auf 1 setzt (das gilt auch für Dringendes). Die Testansage spricht immer. Ausgabeart, Ziele und Regeln reisen in der Sicherung mit, das Sprechtoken nie.
* **Der Dienst wartet nicht auf Lautsprecher:** Gesprochen wird in einem eigenen Vorgang.


## Neu in 0.9.31

Pflegefassung der Nachtwelle (29.10.2026), ohne neue Funktion und ohne Änderung am Verhalten:

* **Befehlsbrücke 1.0.2** (gemeinsame Stammfassung). Die Vorlage „SignalBot MQTT-Befehle“
  (`VQ_signalbot_mqtt.xml`, Reiter Einbindung) baut das Plugin selbst; sie kommt jetzt ebenfalls mit
  Windows-Zeilenenden (CRLF) wie die Ausfuhren der Loxone Config. Titel, Adresse und die sechs Befehle sind
  unverändert, ein Neuimport ist nicht nötig.

## Neu in 0.9.30

Gruppe 32 (Entscheidungen 1–4 des Hausherrn, Entwurf `entwurf_gruppe32_sg.txt`). Gemessen mit Attrappen (Broker,
signal-cli-Ereignisstrom, LoxBerry-Baum) unter PHP 7.4, 8.4 und 8.5; nicht am Gerät, nicht mit echtem Signal.

* **Status über das MQTT-Gateway V2 (Hausform).** Der Bot sendet jede Minute `signalbot/status/zaehler` (0–999, läuft
  um) und `signalbot/status/ok` (1 = Nachrichten kommen an), dazu `rpc`, `daemon` (−1 = kein eigener Dienst), `konto`,
  `erlaubte`, `befehle`, `gesperrt`, `abgewiesen`, `pinfehl`, `offen`, `zustaende` bei Änderung und alle 30 Minuten,
  `letzter_min` jede Minute – alles flüchtig. Das Gateway V2 abonniert nur angehakte Themen: die Hakenliste steht im
  Reiter MQTT, die Namen der Virtuellen Eingänge im Reiter Einbindung. `online` geht noch eine Fassung lang weiter
  (veraltet).
* **Meldungen aus Loxone über die Befehlsbrücke 1.0.1:** `publish signalbot/befehl/senden <Text>`, `senden/<Nummer>`,
  `dringend`, `zustand/<name>`, `sperren`, `entsperren` (nur mit zweitem Haken), `plugin/<ordner>` – ohne Token. Die
  Brücke reiht ein, der Bot stellt zu (≤ 10 s). Ab Werk aus (Reiter MQTT).
* **HTTP-Endpunkt:** bei einer Neuinstallation aus (`ENDPUNKT_AUS`), bestehende Anlagen behalten ihn (Reiter
  Einbindung, „Bestehende Anlagen“). Antworten byte-gleich zu 0.9.29.
* **Lebenszeichen nur bei nutzbarem Ereignisstrom:** Antwortet signal-cli mit 200 und schließt sofort (kein Konto),
  gilt das als Fehlschlag mit Rückzug und Protokollzeile; `OK=1` heißt „Nachrichten kommen an“.
* **„Notiz an mich“ als Befehlsweg (Weg A, nach dem Gerätetest):** Läuft der Bot als verknüpftes Gerät unter der
  eigenen Nummer, gelten Nachrichten im Chat „Notiz an mich“ als Befehle des Kontoinhabers – nur wenn die eigene
  Nummer unter den erlaubten Absendern steht (Haken ab Werk an). Eigene Antworten und Meldungen des Bots sowie
  Nachrichten an Dritte und Gruppen werden nie ausgewertet. Der Reiter Einstellungen erklärt beide Wege (A
  verknüpft, B eigene Nummer für den Bot – registrieren statt verknüpfen) und zeigt den aktiven.
* **Gäste mit „gültig bis“**, **Haus-Werte im Chat** (`status strom` …, ab Werk aus), **Meldungen anderer Plugins**
  (Freigabeliste, ab Werk leer), **bin/healthcheck** für den LoxBerry-Healthcheck.
* Korrekturen: MQTT-Probe ohne Kennwort auf der Befehlszeile (eigener Client), Klartext-PIN aus einer Sicherung wird
  gehasht (die Sicherung enthält nie Klartext), Leeren der Protokolle nur mit Häkchen, neue PIN und „PIN löschen“
  zugleich wird beanstandet, Reiter Test misst beim Öffnen, Webserver-Port, Sperre `'ce'`.
* **Was sich für bestehende Anlagen ändert:** Befehlsthemen, die der Bot jetzt selbst belegt (`status/…`, `befehl/…`,
  `gesperrt` …), werden nicht mehr gesendet und im Reiter Befehle beanstandet – bitte umbenennen. Eine Sicherung von
  0.9.29 lässt sich einspielen; die neuen Einstellungen behalten ihren Wert.

## Neu in 0.9.29

Die Gruppen-Kennung wirkt (Entwurf Welle 18, Entscheidung E13, Weg A).
Gemessen mit einer signal-cli-Attrappe unter PHP 7.4, 8.4 und 8.5, Oberfläche deutsch und englisch; nicht am Gerät, nicht mit echtem Signal.

* **Bisher wirkte die Einstellung „Gruppen-Kennung für Meldungen“ nie:** Der Endpunkt schickte
  jede Meldung einzeln an alle erlaubten Absender, auch wenn eine Gruppe eingetragen war.
* **Jetzt geht ein Rundruf aus Loxone (ohne `&an=`) einmal in die Gruppe**, auch mit Bild, auch nach
  der Nachtruhe. Die Antwort an Loxone trägt dann `EMPFAENGER=1;GRUPPE=1`. Eine Meldung mit `&an=`
  bleibt eine Einzelmeldung an diese Nummer. Ist keine Gruppe eingetragen, ändert sich nichts.
* **Dringende Gruppenmeldungen:** Sie werden in der Gruppe wiederholt, bis ein erlaubter Absender
  `quittiert` schreibt, privat oder in der Gruppe. Diese erste Quittung gilt für alle. Danach meldet der Bot in der Gruppe
  „Quittiert von +491…01 – keine Wiederholung mehr.“ (Nummer maskiert). Fremde Nummern können
  nicht quittieren.
* **In Gruppen hört der Bot nur noch auf `quittiert`, `quittieren` und `ack`.** Alles andere aus einer
  Gruppe übergeht er still, ohne Antwort und ohne Eintrag im Ereignisprotokoll. Bisher bekam jeder Satz im
  Gruppenchat privat „Das kenne ich nicht“, und jedes Mitglied ohne Freigabe wurde als „abgewiesen“
  protokolliert. Befehle und `hilfe` gehen im privaten Chat wie bisher.
* Eine wartende Meldung behält die Gruppe, für die sie eingereiht wurde, auch wenn die Einstellung
  inzwischen geändert wurde. Protokoll und Ereignisse nennen „Gruppe“, nicht die Kennung.
* **Wer bisher eine Gruppe eingetragen hatte:** Ab diesem Update gehen Meldungen ohne `&an=` in die
  Gruppe statt einzeln. Das Konto des Bots muss Mitglied der Gruppe sein. Wer weiter einzeln
  benachrichtigt werden will, leert das Feld.

## Neu in 0.9.28

Einbindung in Loxone in Vollausstattung: zwei Seiten aus dem gemeinsamen Musterprojekt mit Bildern und
Schritt-für-Schritt-Anleitung; Ausgangsvorlage mit Klingelmeldung und festen deutschen Titeln.

* **Reiter „Einbindung in Loxone“, Schritt 8:** Statt der bisherigen Liste mit 7 Zeilen stehen dort die zwei
  Seiten des [LoxBerry-Plugins Musterprojekts](https://github.com/timanders22/LoxBerry-Plugins-Musterprojekt), je mit
  Kasten „So übernehmen Sie diese Seite“, Tabelle, Hinweisen und Bild: „SignalBot“ (23 Zeilen: alle Felder der
  Statuszeile, Ausfall über `SIGNAL_OK` und das Lebenszeichen `SIGNAL_ALTER` mit einer Analogwertvalidierung,
  Störmeldung nach 10 Minuten, Sicherheitswarnung bei falschen PINs oder vielen abgewiesenen Nachrichten) und
  „SignalBot Befehle und Meldungen“ (26 Zeilen: vier Beispielbefehle aus dem Chat in allen Stufen, Testmeldung,
  Klingel bei Abwesenheit, dringender Alarm, Zustand „alarm“, Rückmeldung des Heizungs-Sollwerts, Kill-Schalter
  als Schalter, unquittierte Alarmmeldung zusätzlich als App-Meldung).
* **Wer die alte Liste gebaut hat:** Sie fasste drei Bausteine in einer Zeile zusammen (Formel + Vergleicher +
  Benachrichtigung) und erkannte den Ausfall am MQTT-Zeitstempel `online`, der über den UDP-Eingang des Gateways
  geht und verloren gehen kann. Der Kill-Schalter hing an einem Taster – der sperrte und gab eine Sekunde später
  wieder frei. Die neuen Seiten vermeiden das.
* **Ausgangsvorlage:** neue sechste Zeile „Signal - Türklingel“ mit festem Klingeltext („Es hat an der Haustür
  geklingelt – niemand zu Hause“, bei englischer Oberfläche englisch). Der Behälter heißt bei neuem Import „Signal
  Bot Meldungen“ (bisher „Signal Bot Befehle“ – „Befehle“ sind in diesem Plugin die Chat-Befehle). Die fünf
  bisherigen Zeilen und ihre Adressen bleiben gleich; wer die Klingelmeldung nutzen will, liest die Vorlage neu
  ein.
* **Vorlagentitel fest deutsch:** Behälter und Befehle heißen auch bei englischer Oberfläche „Signal Bot“, „Signal
  Bot Meldungen“, „Signal - Meldung senden“ …, wie Liste, Bild und Musterprojekt; Kommentare und Meldungstexte
  bleiben übersetzt. Eingangsvorlage und Statuszeile sind unverändert.
* **Texte berichtigt:** Die Schritte im Reiter sind durchgezählt (1 bis 9; Schritt 6 steht auch bei
  ausgeschalteten Zuständen da und sagt, wo man sie einschaltet). Schritt 7 nennt die Ausfallerkennung des
  Musterprojekts über HTTP, die Erklärung der Vorlagen nennt beide Knöpfe.
* Kein Verhalten des Bots oder des Endpunkts geändert. Gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät
  angesehen.

## Neu in 0.9.27

Kopf wie alle Hausplugins: Statusübersicht über den Reitern, Zusammenfassung oben im ersten Reiter.

* **Statusübersicht über den Reitern** als Tabelle: signal-cli läuft/gestoppt, Konto (maskiert),
  Zahl der erlaubten Absender, Bot frei/gesperrt. Dieselben Werte standen bisher als Kacheln oben im
  Reiter Einstellungen; dort sind sie entfallen.
* **Zusammenfassung** des Plugins in einem grünen Kasten oben im Reiter Einstellungen.
* Nur Oberfläche; gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.9.26

Befehle mit Bestätigung durch den Broker (Verbesserungsliste SignalBot-q1, Entscheidung 28).
Gemessen mit eigenem Broker und Gateway-Attrappe unter PHP 7.4, 8.3 und 8.5; nicht am Gerät, nicht mit echtem Signal.

* **Befehle gehen direkt an den MQTT-Broker, mit Bestätigung:** Der Bot meldet sich mit den Zugangsdaten aus den MQTT-Einstellungen des LoxBerry beim Broker an. Jeden Befehl sendet er mit QoS 1, nicht retained. Erst wenn der Broker den Empfang bestätigt, antwortet er „an Loxone übergeben, vom MQTT-Broker bestätigt“. Zum Miniserver reicht ihn wie bisher das MQTT-Gateway weiter.
* **Rückfall:** Ist der Broker nicht erreichbar oder weist er die Anmeldung ab, geht der Befehl wie bisher über den UDP-Eingang des Gateways. Die Antwort lautet dann „an Loxone übergeben“, ohne Bestätigung; das Protokoll nennt den Grund.
* **Keine Doppelauslösung:** Bestätigt der Broker einen Befehl nicht, schickt der Bot nichts nach. Er antwortet „… nicht bestätigt. Bitte erst in Loxone nachsehen, dann den Befehl wiederholen.“
* **Reiter Test:** Die neue Zeile „Auf welchem Weg gehen Befehle hinaus?“ zeigt den Sendeweg. Die MQTT-Probe nimmt denselben Weg wie die Befehle und zeigt, ob der Broker bestätigt hat.

**In Loxone:** Es ist nichts zu ändern. Themen, Werte und Impulse bleiben gleich. Das Lebenszeichen `online` geht weiter über den UDP-Eingang.

## Neu in 0.9.25

Durchgang mit vier Prüfern (Befunde: `Pruefung-Durchgang-2026-09-29/SignalBot_BEFUNDE_UND_VERBESSERUNGEN.md`, Entscheidungen 1, 8, 16, 19, 26, 27 und 28).
Gemessen mit Attrappen für signal-cli, Broker und Gateway unter PHP 7.4 und 8.5 sowie im Installer-Prüfstand; nicht am Gerät, nicht mit echtem Signal.

* **Sperr-Adresse bitte neu abschreiben:** Die bisher angezeigte Adresse zum Sperren
  entsperrte in Wahrheit. Sperren und Entsperren stehen jetzt in getrennten Blöcken.
* **Berechtigungen fallen nicht mehr offen aus:** Ein Tippfehler in „Wer darf“ machte
  bisher alle Erlaubten zuständig; eine ungültige zweite Freigabe wurde geleert und
  der Befehl blieb scharf. Jetzt wird nichts gespeichert und das Feld markiert.
* **Feste Befehle senden einen Impuls** (`1`, nach 1 s `0`); Zahl-Befehle senden den
  Wert. Die Antwort heißt „an Loxone übergeben“ statt „erledigt“. Loxone-Eingänge auf
  Flanke prüfen; wer mit zwei festen Befehlen einen Pegel gebaut hat, nimmt einen
  Zahl-Befehl.
* **Status** mit `OK`, `BOT` und `ALTER`; `OK=0` ohne Bot oder ohne Lebenszeichen über
  180 s. Der Takt läuft nach der Uhr, auch bei Wachhaltezeilen. Ausfallerkennung in
  Loxone auf `I1-I2` umbauen, Vorlage neu importieren.
* **Endpunkt:** Ein nicht eingerichtetes Plugin antwortet 503 und legt nichts an.
  `bild=` nimmt nur noch Bilder aus dem Datenordner.
* **Speichern:** PRG, bei einer Beanstandung wird nichts gespeichert, die Eingaben
  kommen markiert zurück, nichts wird still verbogen; F5 nach „Token neu erzeugen“
  würfelt kein zweites Token. „Einstellungen sichern“ warnt; Zurückspielen prüft
  jeden Wert, Token als Liste oder leer werden abgewiesen.
* **Neuinstallation:** Altes Token, PIN und Weissliste einer früheren Installation
  werden nach `.alt` gelegt statt eingespielt (`.nativ` bleibt). **Update:**
  Ereignisprotokoll und Warteschlange bleiben erhalten, ein angehaltenes signal-cli
  bleibt angehalten.
* **MQTT:** Abodatei, echte Messung im Reiter Test, Spalte „retained“ in der
  Themenliste, `online` ist reserviert.
* Reiter Test mit 25 Zeilen, englische Oberfläche ohne feste deutsche Texte, PHP 8.5
  ohne Verfallsmeldung. Nach dem Update den Reiter Test ansehen: alte Einträge, die
  jetzt beanstandet werden, dort berichtigen.

## Neu in 0.9.24

Sammelnachzug vom 30.09.2026, sonst keine Änderung: `curl_close()` wird nur
noch unter PHP 7 aufgerufen. Ab PHP 8.0 wirkt der Aufruf nicht mehr, und
PHP 8.5 meldet ihn zur Laufzeit als veraltet. Bei eingeschalteter
Fehleranzeige konnte diese Meldung vor einer Antwort an Loxone landen. Am
LoxBerry mit PHP 7.4 ändert sich nichts.

## Neu in 0.9.23

- **Die Installation erkennt ihren eigenen Bot jetzt argumentweise.** Bis
  0.9.22 machten `postinstall.sh` und `uninstall/uninstall` aus der
  Befehlszeile eines Prozesses eine einzige Zeichenkette und suchten darin
  den Dateinamen. Jeder fremde Prozess, in dessen Befehlszeile `sg_bot.php`
  irgendwo vorkam, galt damit als eigener. In WSL Ubuntu gemessen am
  18.09.2026 mit dem Köder `tail -f <botpfad>`:
  `<OK> Alter Bot-Lauf (PID 683316) beendet.` und
  `<OK> Bot-Lauf (PID 684972) beendet.` — beide Male starb der Köder, nicht
  der Bot. Ebenso getroffen: der Bot eines **zweiten** Plugin-Ordners und
  der Einmallauf `sg_bot.php einmal`.
- Geprüft wird jetzt: `argv[0]` ist ein PHP-Interpreter, `argv[1]` ist
  **genau** der eigene Botpfad (bei relativem Start über `/proc/<pid>/cwd`
  aufgelöst), ein drittes Argument schließt aus, und der Prozess gehört dem
  Benutzer `loxberry`. Vor jedem Signal wird neu geprüft, auch vor dem
  harten; hinterher wird die Wirkung nachgesehen statt der Rückgabewert.
- **Ein Bot ohne Sperrdatei geht jetzt mit.** Bisher war die Sperrdatei die
  einzige Quelle. Gemessen (Fall F6): mit gelöschter Sperrdatei lief der
  alte Bot durch die ganze Installation weiter, hinterher liefen **zwei**;
  beim Entfernen des Plugins blieb er hängen. Gesucht wird jetzt über
  `/proc`, und **alle** Treffer werden behandelt, nicht nur der erste
  (Fall F7: zwei Läufe, Sperrdatei kannte nur einen).
- **Während einer Aktualisierung startet der Wecker den Bot nicht mehr.**
  Zwischen der neu abgelegten Datei unter `cron.01min` und `postinstall.sh`
  liegt am Gerät fast eine Minute, und `purge_installation` hat in dieser
  Lücke `config/plugins/<ordner>/` gerade gelöscht. In WSL nachgestellt
  (Fälle G1 und G2): der Bot lief an und legte die Konfiguration neu an.
  Lag die Zweitschrift neben dem Ordner, heilte er daraus — Token und
  Weißliste blieben. Fehlte sie, schrieb er eine Vorgabe mit **neuem
  Aktionstoken** und **leerer Weißliste** und zog die Zweitschrift darauf
  nach; alle Adressen im Miniserver, die das alte Token tragen, wären damit
  tot gewesen.
- Neu dafür: `preupgrade.sh` legt als Erstes `data/plugins/<ordner>.upgrade_laeuft`
  neben den Datenordner, `cron/cron.01min` startet nicht, solange diese
  Marke jünger als eine Stunde ist, `postroot.sh` entfernt sie über einen
  `EXIT`-Trap — also auch dann, wenn die Installation vorzeitig aussteigt —,
  und `uninstall` räumt sie weg. Älter als eine Stunde, aus der Zukunft oder
  unlesbar zählt die Marke nicht; ohne lesbare Uhr fällt die Prüfung
  geschlossen aus und der Bot bleibt aus.
- Der Doppelstart-Schutz des Bots selbst (`flock` in `bin/sg_bot.php`)
  bleibt unverändert — die Marke tritt neben ihn, nicht an seine Stelle.

## Neu in 0.9.22

- **Keine Absturzschleife mehr, solange die Bibliothek fehlt.** Am Gerät
  gemessen am 17.09.2026 (Raspberry Pi, arm64, 0.9.21): der Ordner
  `signalbot.nativ` war leer, der Dienst `signal-cli-loxberry` aber
  eingeschaltet. Er lief alle zwanzig bis dreißig Sekunden an und stürzte mit
  `no signal_jni in java.library.path` wieder ab — 212 Neustarts in 56
  Minuten, jeder 11 bis 21 Sekunden Rechenzeit. Angestoßen hat ihn zuletzt
  der Bot selbst: seine Selbstheilung startete den Dienst alle drei Stunden
  neu, und `Restart=always` hielt die Schleife danach am Leben.
- Die Unit trägt jetzt auf ARM die Startbedingung
  `ConditionPathExists=…/signalbot.nativ/libsignal_jni.so` und eine
  Startgrenze (fünf Starts in fünf Minuten). Ohne die Datei wird ein Start
  übersprungen, ohne Fehler und ohne Neustart; der Autostart darf
  eingeschaltet bleiben. Liegt die Bibliothek im JAR, entfällt die Bedingung.
- Die Installation hält einen laufenden Neustartzyklus an, wenn die
  Bibliothek fehlt — die neue Bedingung allein beendet ihn nicht.
- Die Selbstheilung des Bots setzt aus, solange die Datei fehlt, und sagt das
  höchstens alle sechs Stunden im Protokoll.
- *Dienst starten* und *Dienst neu starten* im Reiter Test melden in diesem
  Fall nicht mehr „ausgeführt“, sondern was fehlt.
- Die fünf Dateien, die noch Windows-Zeilenenden trugen, führen jetzt LF
  (Hausregel seit 13.09.2026; am Gerät ändert das nichts, der Installer
  wandelt ohnehin).

## Neu in 0.9.20

- **Das Auswahlfeld zeichnet seinen Pfeil selbst.** Bis 0.9.19 kam er von der
  Oberfläche des LoxBerry. Am 05.09.2026 am Gerät gemessen (LoxBerry 4.0.0.15,
  `system/css/components.css`): deren Regel `.lb-content select`
  gibt es erst seit der neuen Oberfläche, und jede eigene Feldregel mit der
  Kurzform `background:` löscht sie wieder. Darauf soll sich eine
  Plugin-Oberfläche nicht verlassen (`Regeln/04`). Sonst ist an dieser
  Fassung nichts geändert.

### `cron.log` heißt jetzt `signalbot_start.log`

Der Name war irreführend: die Datei sammelt nicht den Cron, sondern
ausschließlich das, was beim Wecken des Bots schiefgeht. Das Protokoll des
Bots ist und bleibt `signalbot.log`, geschrieben von `sg_bot.php` selbst,
Zeile für Zeile.

**Eine Restlücke bleibt, und sie steht jetzt im Skript.** Am Gerät gemessen
(06.09.2026): der überlebende Bot (PID 822) erbt die Deskriptoren 1 und 2 auf
diese Datei und hält sie, so lange er läuft. Wird die Ramdisk geleert,
schreibt er in einen gelöschten Inode. Der nächste Minutenlauf legt die Datei
zwar neu an — der bereits laufende Bot findet aber nicht mehr hin. Aus der
Shell ist das nicht zu schließen: einem laufenden Prozess lassen sich seine
Deskriptoren nicht tauschen. Betroffen ist nur dieser Nebenkanal, **nicht das
Protokoll**; deshalb bleibt es bei der Richtigstellung des Namens.

Der Befund stammt aus einem Durchgang über alle laufenden Dienste dieser
Anlage; sieben hielten eine gelöschte Protokolldatei offen.

## Neu in 0.9.14

**Auf ARM laeuft signal-cli jetzt ohne root.** Am Geraet gemessen
(23.08.2026, Raspberry Pi 4, LoxBerry 4.0.0.13): libsignal faellt auf
`System.loadLibrary("signal_jni")` zurueck und durchsucht den
`java.library.path` -

    Failed to call libsignal-client: no signal_jni in java.library.path: ...
    LD_LIBRARY_PATH=$HOME/nativ signal-cli --config /tmp/sigtest listAccounts
    -> Rueckgabewert 0

Am JAR muss also niemand operieren. `postroot.sh` legt deshalb den Ordner

    <home>/data/plugins/<ordner>.nativ

an - er gehoert dem Benutzer `loxberry` - und traegt ihn als
`Environment=LD_LIBRARY_PATH=...` in die Unit ein. Wer dort eine passende
`libsignal_jni.so` ablegt, startet den Dienst anschliessend im Reiter *Test*,
**ohne root**. Die Fassung muss zu der im JAR passen: signal-cli 0.14.7
enthaelt libsignal 0.99.1. Der Reiter *Test* sagt, ob die Datei erkannt wurde,
und nennt sonst den Ordner. `ProtectHome` steht dafuer auf `read-only` statt
`true` - auf vielen Anlagen ist `/opt/loxberry` ein Verweis nach
`/home/loxberry`, und mit `true` waere der Ordner fuer den Dienst unerreichbar.

**Die Verknuepfung laesst sich wieder loesen.** Im Reiter *Einstellungen*
erscheint der Abschnitt, sobald ein Konto eingetragen ist. Er nennt beide
Schritte in der richtigen Reihenfolge: erst am Handy unter *Gekoppelte
Geraete* den Eintrag loeschen - nur das Hauptgeraet kann eine Verknuepfung
wirklich aufheben -, dann hier die oertlichen Schluessel entfernen
(`deleteLocalAccountData`). Ein Haekchen muss gesetzt sein, sonst passiert
nichts, und wenn signal-cli nicht antwortet, bleibt das Kontofeld stehen
statt halb geleert. `unregister` und `--delete-account` benutzt das Plugin
bewusst NICHT: das erste ist laut Handbuchseite fuer verknuepfte Geraete der
falsche Befehl, das zweite loescht das Konto beim Anbieter.

## Neu in 0.9.13

**Die Oberflaeche liess sich gar nicht oeffnen — HTTP 500, von Anfang an.**

Der LoxBerry-Kern wird per `require_once` eingebunden, und eine eingebundene
Datei laeuft im Variablenraum des Aufrufers. `libs/phplib/loxberry_system.php`
setzt in seinem Dateikoerper 31 Variablen, darunter in Zeile 18:

```php
$p = explode("/", substr($scriptPath, strlen(LBHOMEDIR)));
```

Das Plugin hielt in `$p` seine eigenen Pfade aus `sg_paths()`. Nach der ersten
der beiden `require_once`-Zeilen war `$p` ein Feld von Pfadstuecken, `$p['home']`
leer — und die zweite Zeile suchte `/libs/phplib/loxberry_web.php` im
Wurzelverzeichnis:

    Failed opening required '/libs/phplib/loxberry_web.php'
    in .../plugins/signalbot/index.php on line 16

Behoben: der Wert wird **vor** dem Einbinden in eine eigene Variable gerettet,
jede der beiden Kerndateien wird **einzeln** geprueft, geladen wird mit
`include_once` ueber den `include_path`, wenn die Wurzel nichts taugt — und
`$p` wird nach dem Einbinden neu geholt. Der Kern ist fuer dieses Plugin
ohnehin nicht zwingend: alle Aufrufe stehen hinter `class_exists('LBWeb')`.
Ein optionaler Bestandteil darf die Seite nicht toeten.

Dazu abgesichert: `simplexml_load_string()` im Reiter *Test* laeuft jetzt nur
noch, wenn es die Erweiterung gibt. Fehlt sie, meldet die Selbstpruefung
"nicht pruefbar", statt die ganze Seite mitzunehmen — dieselbe Klasse, nur
eine Erweiterung weiter.

**Warum das keine Pruefung gefunden hat:** Die Attrappe des Kerns belegte
diese Variablennamen nicht. Sie tut es seit dem 17.08.2026; seither meldet
`rendern.py` fuer 0.9.12 `FATAL` und `AUSGABE ZU KURZ (0 Zeichen)`.

## Neu in 0.9.12

Diese Fassung behebt fuenf Fehler, von denen zwei das Plugin an einer echten
Anlage unbrauchbar gemacht haben, raeumt die Abweichungen vom
Oberflaechen-Hausstandard aus und bringt zwoelf neue Funktionen. Jeder Punkt
wurde nachgemessen, nicht abgeleitet.

### Behoben

**Der Endpunkt fuer Loxone war installiert vollstaendig tot.**
`webfrontend/html/index.php` suchte `sg_lib.php` ueber `dirname(__DIR__)`. Im
entpackten Archiv geht das auf, auf dem installierten LoxBerry liegen `html/`
und `htmlauth/` aber in getrennten Baeumen - jeder Aufruf endete in HTTP 500
mit leerem Rumpf, weil zwei Zeilen darueber `display_errors` abgeschaltet wird.
Damit war die ganze Richtung Loxone &rarr; Chat tot: Meldungen, Zustaende und
Statusabfrage gleichermassen. In Loxone sieht das aus wie "kein Wert", nicht
wie ein Defekt. Die Bibliothek wird jetzt ueber eine Kandidatenliste gesucht;
findet keiner sie, antwortet der Endpunkt mit `SIGNAL;OK=0;GRUND=BIBLIOTHEK_FEHLT`
statt zu schweigen.

**Das MQTT-Gateway galt immer als "nicht auf Autostart".** Gesucht wurde der
Schluessel `Autostart`; er heisst `Gatewayautostart`. Auf jeder einwandfrei
eingerichteten Anlage stand deshalb dauerhaft eine Warnung im Reiter MQTT und
ein rotes Kreuz im Reiter Test.

**Der "Trockenlauf" im Reiter Test hat wirklich geschaltet.** Ein Befehl der
Stufe *sofort* wurde ausgefuehrt, und bei *Rueckfrage* legte der Probelauf eine
Wartedatei fuer die echte Rufnummer des ersten erlaubten Absenders an -
antwortete diese Person spaeter aus einem anderen Grund "ja", fuehrte der Bot
den Befehl aus, den der Verwalter ins Testfeld getippt hatte. Jetzt gibt es
einen echten Trockenlauf: nichts wird gesendet, nichts gemerkt, nichts gezaehlt.

**Eine leere Konfiguration hat Weissliste, PIN und Token ueberschrieben - samt
Zweitschrift.** Der Schutz hing an `is_array()`, und eine leere Datei ergibt ein
leeres Feld, was ein Feld *ist*. Jetzt gilt eine vorhandene, aber leere Datei
als unlesbar, und zurueckgeholt wird nur eine Sicherung, die auch Inhalt hat.

**Nach Deinstallation und Neuinstallation gab es keinen Dienst.**
`postroot.sh` stieg mit `exit 0` aus, sobald signal-cli im Pfad lag - dahinter
lagen Systembenutzer, Unit-Datei und sudo-Regel. Jetzt umschliesst die Pruefung
nur noch das Beschaffen.

Dazu: `?selftest=1` am Endpunkt (Hausstandard), UDP ohne `php-sockets`,
`sg_daemon_lebt()` wertet die HTTP-Statuszeile aus statt jede Antwort als
"lebt" zu zaehlen, die Bremse faellt geschlossen aus statt offen, die
Rueckfrage haengt am Befehlswort statt an der Zeilennummer, ein ungueltiges
`&an=` wird abgewiesen statt zum Rundruf an alle zu werden, `preinstall.sh`
und die beiden Upgrade-Skripte sind entfallen (sie sicherten in einen Ordner,
den der Installer eine Sekunde spaeter loescht), `ARCHITECTURE=false`,
`php-mbstring` wird zur wirklich laufenden PHP-Fassung passend nachinstalliert,
signal-cli ist auf eine gemessene Fassung gebunden statt "latest", und der alte
Dauerlaeufer wird beim Update beendet, statt bis zum naechsten Neustart
weiterzulaufen.

### Neu

| Funktion | Kurz |
|---|---|
| Kill-Schalter | Sperrt den Bot - aus der Oberflaeche oder aus Loxone. Fuer den Fall, dass ein Handy abhandenkommt. |
| Werte je Befehl | `heizung 21` statt nur fester Nutzlast, mit Bereichsgrenzen je Zeile. |
| Zustaendigkeit je Befehl | Die Weissliste sagt, wer reden darf; die neue Spalte, wer *diesen* Befehl ausloesen darf. |
| Vier-Augen | Eine zweite Rufnummer muss freigeben, bevor geschaltet wird. |
| PIN-Sperre | Nach N Fehlversuchen ist die PIN fuer diesen Absender gesperrt. Die PIN steht jetzt als Hash in der Konfiguration. |
| Ereignisprotokoll | Wer hat wann was ausgeloest - getrennt vom Betriebsprotokoll, im Reiter Logdateien. |
| Herzschlag | Zeitstempel jede Minute auf `<praefix>/online`, damit Loxone einen Ausfall ueberhaupt erkennen kann. |
| Selbstheilung | Nach mehreren vergeblichen Anlaeufen startet der Bot den signal-cli-Dienst neu. |
| Nachtruhe | Gewoehnliche Meldungen warten bis zum Morgen, dringende gehen sofort. |
| Dringend mit Quittung | Wird wiederholt, bis der Empfaenger `quittiert` schreibt. |
| Gruppen und Anhaenge | Meldung in eine Signal-Gruppe, wahlweise mit Bild - etwa dem Kamera-Schnappschuss zum Alarm. |
| Vorlage fuer virtuelle Ausgaenge | `VQ_signalbot.xml` mit Adresse, Token und URL-Kodierung fertig. |
| `status alarm` | Ein einzelner Zustand statt aller, dazu ein Vorschlag bei Tippfehlern. |

### Was sich fuer bestehende Anlagen aendert

Die Adressen im Miniserver bleiben gueltig; die Statuszeile bekommt drei
Felder **hinzu** (`GESPERRT`, `OFFEN`, `LETZTER`), vorhandene
Befehlserkennungen greifen weiter. Eine im Klartext gespeicherte PIN wird beim
ersten Speichern in der Oberflaeche in einen Hash umgeschrieben; bis dahin
wird sie weiter angenommen. Neue Funktionen sind ab Werk aus: Nachtruhe ist
leer, die Gruppen-Kennung ist leer, kein Befehl hat eine Zustaendigkeit oder
eine zweite Freigabe.

## Neu in 0.9.10

**Der Bot-Dienst konnte nie starten.** `bin/sg_bot.php` suchte seine Programmbibliothek
ueber `dirname(__DIR__) . '/webfrontend/htmlauth/…'`. Im entpackten Archiv
liegen `bin/` und `webfrontend/` nebeneinander, auf dem installierten
LoxBerry in getrennten Baeumen — der Aufruf endete dort bei jedem Cron-Lauf
mit `Failed opening required`. Weil die Cron-Zeile nach `/dev/null` schreibt,
stand das nirgends. Damit hat der Bot seit der Einfuehrung nie gelauscht.

Die Bibliothek wird jetzt ueber eine Kandidatenliste gesucht; findet keiner
sie, schreibt der Dienst auf die Fehlerausgabe, **welche Datei er wo gesucht
hat**, und endet mit Rueckgabewert 1 statt stillschweigend.

Nach dem Update einmal von Hand pruefen:

```bash
php /opt/loxberry/bin/plugins/<ordner>/sg_bot.php; echo "Rueckgabewert: $?"
```

## Zwei Richtungen

| Richtung | Weg | Beispiel |
|---|---|---|
| Chat &rarr; Loxone | MQTT-Impuls auf ein Thema (fester Wert, nach 1 s `0`; ein Zahl-Befehl bleibt stehen) | `licht aus` &rarr; `signalbot/befehl/licht_aus` = 1, nach 1 s 0 |
| Loxone &rarr; Chat | Token-Endpunkt, den ein virtueller Ausgang aufruft | Alarm ausgeloest &rarr; Nachricht an alle Erlaubten |

## Die drei Sicherungsschichten

Ein Bot, der die Alarmanlage entschaerfen darf, ist ein Schluessel — und er
liegt in einem Chat auf einem Handy, das verloren gehen kann. Drei Schichten
greifen unabhaengig voneinander:

1. **Weissliste.** Nur eingetragene Rufnummern werden ueberhaupt gehoert. Wer
   nicht daraufsteht, bekommt wahlweise gar keine Antwort — eine Antwort wuerde
   Fremden bestaetigen, dass hier ein Bot lauscht.
2. **Stufe je Befehl.** `sofort` fuer Licht und Rollaeden, `rueckfrage` fuer
   alles, was nicht versehentlich passieren soll, `pin` fuer Alarmanlage und
   Haustuer. Eine offene Rueckfrage verfaellt nach 90 Sekunden.
3. **Bremse.** Mehr als N Befehle je Minute und Absender werden abgewiesen.
   Das begrenzt vor allem das Durchprobieren einer PIN.

Der HTTP-Endpunkt fuer Loxone kann **bewusst keine Chat-Befehle ausloesen**. Er
darf melden und senden, nicht schalten — sonst waere die ganze Absicherung
ueber einen einzigen HTTP-Aufruf zu umgehen.

## Vor dem Einbau lesen: zwei harte Voraussetzungen

Diese beiden Punkte entscheiden, ob das Plugin auf dem jeweiligen Geraet
ueberhaupt laufen kann. Beide werden bei der Installation und im Reiter *Test*
geprueft und benannt — sie scheitern nicht stillschweigend.

* **signal-cli verlangt Java 25.** Aeltere Laufzeiten starten den Dienst und
  lassen ihn sofort wieder fallen. `postroot.sh` installiert die beste
  verfuegbare Laufzeit und warnt, wenn sie zu alt ist.
* **Die native Bibliothek `libsignal-client` liegt dem Archiv nur fuer x86_64
  bei.** Auf jedem Raspberry Pi fehlt sie, und signal-cli bricht beim ersten
  Zugriff mit einem `UnsatisfiedLinkError` ab. Zwei Wege: die Bibliothek fuer
  die eigene Architektur beschaffen (signal-cli-Wiki, *Provide native lib for
  libsignal*), oder signal-cli in einem ARM-faehigen Docker-Abbild betreiben
  und im Plugin nur dessen Adresse eintragen (`rpc_url`).

Der zweite Weg ist auf dem Pi der bequemere und wird vom Plugin vollstaendig
unterstuetzt: dann ist LoxBerry Bedienoberflaeche und Bruecke, signal-cli
laeuft daneben.

## Einrichten

1. *Einstellungen* &rarr; **Verknuepfung starten**, QR-Code am Handy scannen
   (Signal &rarr; Einstellungen &rarr; Gekoppelte Geraete), dann **Verknuepfung
   abschliessen**.
2. Erlaubte Absender eintragen, eine Rufnummer je Zeile, international.
3. PIN vergeben, wenn kritische Befehle geplant sind.
4. *Befehle* &rarr; Tabelle fuellen: Wort, MQTT-Thema, Stufe.
5. *MQTT* &rarr; das Abo traegt das Plugin selbst ein
   (`config/plugins/<ordner>/mqtt_subscriptions.cfg`, auch nach einer
   Aenderung des Praefixes); das MQTT-Gateway liest die Datei. Der Reiter
   *Test* zeigt bei geoeffnetem Reiter, auf welchem Weg Befehle hinausgehen,
   schickt eine Probe denselben Weg und liest sie beim Broker zurueck.
6. *Einbindung in Loxone* &rarr; virtuelle Eingaenge auf die Themen legen, die
   beiden XML-Vorlagen erzeugen und die Seiten aus Schritt 8 nachbauen (siehe
   unten, *Einbindung in Loxone*).
7. *Test* &rarr; Selbstpruefung ansehen, einen Befehl trocken durchspielen.

## Einbindung in Loxone

Der Reiter *Einbindung in Loxone* führt in neun Schritten durch beide Richtungen, mit den zwei Vorlagen zum
Einlesen (virtuelle Eingänge „Signal Bot“, virtuelle Ausgänge „Signal Bot Meldungen“) und in Schritt 8 den
**Baustein-Listen** der zwei Seiten zum Nachbauen. Fertig verbunden stehen die Bausteine auf den Seiten
„SignalBot“ und „SignalBot Befehle und Meldungen“ im [LoxBerry-Plugins Musterprojekt](https://github.com/timanders22/LoxBerry-Plugins-Musterprojekt) –
die ganze Projektdatei mit allen Plugin-Seiten und Vorlagen.

## Für andere Plugins

Andere LoxBerry-Plugins schicken Meldungen auf einem von zwei Wegen. Beide gibt es seit 0.9.30; Themen, Felder und
Antworten behalten ihre Bedeutung, eine Erweiterung kommt unter neuem Namen daneben. Was ein Plugin schickt, wird nie
als Chat-Befehl ausgeführt. Ohne *dringend* wartet eine Meldung in der Nachtruhe (falls eingestellt) bis zu deren Ende.
Den geltenden Präfix und den Stand der Haken zeigt der Reiter *Einbindung in Loxone*, Abschnitt *Für andere Plugins*.

**Weg 1 – MQTT, ohne Token (empfohlen).** Das sendende Plugin veröffentlicht auf

```
<präfix>/befehl/plugin/<ordner>
```

`<präfix>` ist der Präfix dieses Plugins (ab Werk `signalbot`), `<ordner>` der Ordnername des sendenden Plugins
(`[a-z0-9_]`, höchstens 40 Zeichen); im Chat steht er in eckigen Klammern vor der Meldung. Nutzlast: Klartext oder
JSON `{"text": "...", "dringend": 0|1, "bild": "<pfad>"}`, Pflicht ist nur `text`; `bild` liegt im Datenordner des
sendenden Plugins (`data/plugins/<ordner>/`, jpg, png, gif oder webp, höchstens 5 MB). **Nie retained senden** – eine
zurückbehaltene Meldung wird ohne Quittung verworfen.

Voraussetzungen hier: Reiter *MQTT* „Befehle per MQTT an Loxone senden“ und „Befehle über MQTT annehmen“ an, Reiter
*Einstellungen* unter „Meldungen anderer Plugins annehmen von“ den Ordner des sendenden Plugins angehakt.

Quittung auf `<präfix>/befehl/plugin/<ordner>/quittung`, nie retained: `angenommen` (eingereiht, der Bot stellt binnen
etwa 10 s zu) oder `abgelehnt: <Grund>`, etwa `ABSENDER_NICHT_FREIGEGEBEN`, `NUTZLAST_UNGUELTIG`, `BILD_UNZULAESSIG`,
`BILD_ZU_GROSS`, `TEXT_FEHLT`, `GEBREMST`, `wiederholt (vor n s)`, `ausgeschaltet`. Ist die Annahme aus, kommt
`abgelehnt: ausgeschaltet` oder gar keine Quittung.

Grenzen: höchstens 4000 Byte Nutzlast (im Chat höchstens 2000 Zeichen, sonst gekürzt); dieselbe Nutzlast desselben
Plugins binnen 60 s wird als `wiederholt` abgelehnt; höchstens 20 Meldungen je Minute über alle Plugins zusammen; Ziel
ist die eingestellte Gruppe, sonst alle erlaubten Absender – nie eine einzelne Nummer.

**Weg 2 – HTTP-Endpunkt mit Token.**

```
http://<loxberry>/plugins/<ordner dieses plugins>/index.php?token=<Aktionstoken>&aktion=senden&text=<Text, URL-kodiert>
```

Wahlweise `&an=+49...` (genau eine Nummer der Weißliste), `&dringend=1`, `&bild=<pfad im Datenordner dieses Plugins>`.
Das Aktionstoken wird im sendenden Plugin eingetragen und wie ein Kennwort behandelt. Der Weg wirkt nur mit dem Haken
„HTTP-Endpunkt für Loxone annehmen“ (Reiter *Einbindung in Loxone*, „Bestehende Anlagen“); er gilt für jeden Aufruf,
auch den eines Plugins, und ist bei einer Neuinstallation ab Werk aus, nach einem Update an. Antwort, erste Zeile:
`SIGNAL;OK=1;AKTION=senden;EMPFAENGER=<n>;DRINGEND=<0|1>` mit HTTP 200 (dahinter wahlweise `;GRUPPE=1`,
`;GEKUERZT=1`), sonst `SIGNAL;OK=0;GRUND=<Grund>` mit HTTP 400, 403, 502 oder 503, etwa `TOKEN`, `ENDPUNKT_AUS`,
`TEXT_FEHLT`, `KEIN_EMPFAENGER`, `EMPFAENGER_NICHT_ERLAUBT`, `SENDEN_FEHLGESCHLAGEN`, `NICHT_EINGERICHTET`. Ob Adresse
und Token stimmen, beantwortet `&selftest=1` ohne Wirkung mit `SELFTEST;OK=1;TOKEN=OK`, auch bei ausgeschaltetem
Endpunkt.

## Eingebaute Woerter

`hilfe` (auch `help`, `?`) listet alle aktiven Befehle, `status` / `zustand`
die gemeldeten Zustaende, `ja` / `nein` / `yes` / `no` / `ok` / `abbrechen` /
`stop` beantworten eine Rueckfrage, `quittiert` / `quittieren` / `ack`
quittieren eine dringende Meldung. Diese Woerter sind nicht als Befehl
belegbar; das Speichern weist sie ab, die Selbstpruefung meldet sie.

Ein fester Befehl sendet einen echten Impuls (Wert, nach einer Sekunde `0`),
ein Zahl-Befehl die Zahl ohne Rueckstellung. Befehle gehen direkt an den
MQTT-Broker des LoxBerry (Anmeldung aus `config/system/general.json`, QoS 1,
nicht retained); bestaetigt er den Empfang (PUBACK), antwortet der Bot „an
Loxone uebergeben, vom MQTT-Broker bestaetigt“. Weiter zum Miniserver reicht
den Befehl das MQTT-Gateway, das das Thema abonniert hat - das sieht der Bot
nicht. Ist der Broker nicht erreichbar oder weist er die Anmeldung ab, geht der
Befehl ueber den UDP-Eingang des Gateways (Antwort „an Loxone uebergeben“,
unbestaetigt, mit einer Zeile im Protokoll). Bleibt nur die Bestaetigung aus,
wird nichts nachgeschickt - der Befehl koennte sonst doppelt ankommen -, und der
Bot antwortet „nicht bestaetigt“.

## Datenschutz

Rufnummern erscheinen im Protokoll nur verkuerzt. Ein Log, das monatelang
vollstaendige Rufnummern aufhebt — auch die von Fremden, die sich verwaehlt
haben — waere ein Datenbestand, den niemand anlegen wollte.

## Verzeichnis

```
bin/sg_bot.php                     Dauerlaeufer am Ereignisstrom
cron/cron.01min                    Wiederbeleber (kein Taktgeber)
webfrontend/htmlauth/index.php     Bedienoberflaeche, sechs Reiter
webfrontend/htmlauth/sg_lib.php    Konfiguration, Befehlslogik, RPC, Vorlage
webfrontend/htmlauth/sg_test.php   Selbstpruefung und Test-Aktionen
webfrontend/html/index.php         Token-Endpunkt fuer den Miniserver
preinstall.sh                      Neuinstallation: alte Zweitschrift und
                                   alten Bestand nach .alt legen
preupgrade.sh                      Marke "Aktualisierung laeuft" anlegen,
                                   Bestand (Ereignisse, Warteschlange) und
                                   fehlende Zweitschrift anlegen
postinstall.sh                     alten Bot beenden, Bestand zurueck-
                                   spielen, neuen Bot starten
postroot.sh                        Java, signal-cli, systemd-Dienst, sudoers,
                                   Marke wieder entfernen
uninstall/uninstall                Dienst, sudo-Regel, Zweitschrift, .alt,
                                   Bestand, Marke
```

## Was in 0.9.2 nachgemessen und geaendert wurde

> Diese Fassung enthaelt auch die nie einzeln veroeffentlichte 0.9.1.

0.9.1 hat die Bremse und das Protokoll gegen gleichzeitige Zugriffe
abgesichert. Zwei Dateien, an denen dieselbe Ueberlegung haengt, waren dabei
uebersehen worden — und ausgerechnet die wichtigste war darunter.

**Die Konfiguration wurde nicht unteilbar geschrieben.** An ihr haengt ein
Dauerlaeufer: `sg_bot.php` ruft `sg_config()` bei jeder eingehenden Nachricht
auf, und `sg_erlaubt()`, `sg_bremse_frei()` und `sg_senden()` rufen es jeweils
erneut. Speichert die Oberflaeche in genau diesem Augenblick, laesst
`file_put_contents` die Datei zuerst auf null Byte schrumpfen. Nachgemessen,
Konfiguration von 2400 Byte, 3000 Speichervorgaenge bei laufendem Leser:

| Verfahren | Lesevorgaenge | davon leer gelesen |
|---|---|---|
| bisher (`file_put_contents`) | 34 187 | **19 375** |
| Nebendatei + `rename()` | 38 431 | **0** |

Ein leeres Lesen ist **nicht gefaehrlich**: der Bot faellt auf die Vorgaben
zurueck, und die haben eine leere Weissliste und keine PIN — er weist also ab
statt durchzulassen. Aber es ist laestig, weil ein berechtigter Befehl dann
nicht ausgefuehrt wird, und es kann Einstellungen kosten: `sg_config()` holt
bei leerem Lesen die Sicherung zurueck — mitten in das Speichern hinein.

Dazu zwei kleinere Sicherungen an derselben Stelle: Die Rechte `0600` werden
jetzt **vor** dem Umbenennen gesetzt, sonst stuende die Datei mit PIN und
Token einen Augenblick lang mit den Rechten aus der umask da. Und wenn die
Konfiguration einmal nicht lesbar ist, wird **nichts mehr geschrieben** —
bisher waeren aus einem misslungenen Lesen Vorgaben geworden, und die haetten
sich ueber die echte Konfiguration *und* ueber die Sicherung gelegt.

**`zustaende.json` verlor Eintraege.** Jeder Aufruf von
`index.php?aktion=zustand` laeuft in einem eigenen PHP-Prozess; Loxone schickt
Zustaende gern mehrere auf einmal. Ohne Sperre lesen zwei Prozesse denselben
Stand, aendern je einen Namen und schreiben beide zurueck. Zwei Prozesse mit je
400 Namen, erwartet 800:

| Verfahren | angekommen |
|---|---|
| bisher (lesen, aendern, schreiben) | **32** |
| mit Sperre + `rename()` | **800** |

Dieselbe Lehre wie bei der Bremse in 0.9.1, nur eine Datei weiter: Unteilbares
Umbenennen allein genuegt nicht, die Sperre muss ueber Lesen *und* Schreiben
liegen. Sie liegt auf einer eigenen Datei — `rename()` haengt eine neue Datei
in den Namen, eine Sperre auf der alten bewachte danach nichts mehr.

**An den Loxone-Adressen und am Verhalten des Bots aendert sich nichts.**

## Was in 0.9.1 nachgemessen und geaendert wurde

Drei Beanstandungen aus einer Durchsicht wurden nachgestellt, bevor etwas
geaendert wurde. Zwei trafen zu, eine nicht.

**Ereignisstrom: keine rasende Schleife.** Behauptet war, `continue` nach einer
Zeitgrenze in `sg_lauschen()` ergebe eine Schleife mit voller Prozessorlast.
Gemessen gegen ein Gegenstueck, das die Kopfzeilen schickt und dann schweigt,
bei einer Zeitgrenze von einer Sekunde: **6,0 s Laufzeit, 6 Schleifenrunden,
also 1,0 Runden je Sekunde** — in PHP 7.4 wie in 8.1. `fgets` blockiert nach
einer Zeitgrenze erneut. Die Stelle wurde trotzdem geaendert, aber aus einem
anderen Grund: Ein Strom kann tot sein, ohne dass das Betriebssystem es merkt
(signal-cli neu gestartet, NAT-Eintrag abgelaufen). Dann wartet der Bot stumm
weiter, und genau dann gehen Nachrichten verloren. Nach fuenf stillen Minuten
wird jetzt neu verbunden, mit einer Meldung, die hoechstens einmal je Stunde
im Protokoll landet.

**Bremse: atomares Umbenennen reicht nicht.** Vier Prozesse haben gleichzeitig
je 400 Eintraege in die Bremsdatei geschrieben, erwartet waren 1600:

| Verfahren | angekommen |
|---|---|
| bisher (lesen, aendern, schreiben) | 34 |
| nur atomar umbenannt | 437 |
| mit `flock` ueber Lesen *und* Schreiben | **1600** |

Das mittlere Ergebnis ist der Kern: Ein atomarer Austausch der Datei
verhindert eine halb geschriebene Datei, aber nicht den verlorenen Schreibzugriff
— wer auf einem veralteten Stand aufsetzt, ueberschreibt fremde Eintraege
vollstaendig. Ohne Sperre haette ein Angreifer die PIN-Bremse durch
gleichzeitige Versuche einfach leerlaufen lassen. Gegenprobe mit Grenze 5:
5 durchgelassen, 15 abgewiesen.

**Adresse des RPC-Dienstes.** `rpc_url` wird jetzt auf Schema, Rechner und Port
zurueckgeschnitten, bevor sie gespeichert wird; ein angehaengter Pfad wird
verworfen, `file://` und alles andere ausser `http`/`https` abgelehnt (9 Faelle
geprueft). Der Einwand, das Plugin haenge ohnehin `/api/v1/rpc` an und ein
fremder Pfad sei deshalb harmlos, geht daneben: Rechner und Port sind frei
waehlbar, und ein Aufruf, den der Server nicht versteht, sagt einem Angreifer
ueber die Antwortzeit trotzdem, ob dort etwas horcht.

**Nebenbefund: php-mbstring war nicht angemeldet.** Fuenf Stellen riefen
`mb_strtolower`/`mb_strlen`/`mb_substr` direkt auf. Mit einem PHP ohne diese
Erweiterung nachgestellt: weisse Seite in der Oberflaeche *und* ein toter
Endpunkt — Loxone haette auf jede Meldung eine leere Antwort bekommen.
`php-mbstring` steht jetzt in `dpkg/apt`; Laenge und Ausschnitt kommen
zusaetzlich ohne die Erweiterung aus (PCRE mit `/u`), damit eine misslungene
Nachinstallation den Bot nicht stumm schaltet.

**Protokoll leeren.** Kuerzen und Leeren laufen jetzt beide ueber
`sg_log_setzen()` mit `flock` und `ftruncate`. Gegenprobe: rund 4100
Protokollzeilen aus drei Prozessen, waehrenddessen 148 Leerungen —
**0 zerrissene Zeilen** in PHP 7.4 und 8.1.

## Lizenz

Dieses Plugin steht unter der **GPL-3.0**. signal-cli ist ein eigenstaendiges
Projekt (ebenfalls GPL-3.0) und wird bei der Installation heruntergeladen, nicht
mitgeliefert.
