#!/bin/bash
# Laeuft als Benutzer loxberry, nach der Installation.
# [upgrade_daten] Gemeinsamer Baustein (Werkzeuge/gemeinsam/upgrade_daten.sh): vor allem anderen den Datenordner
# [upgrade_daten] aus der Sicherung von preupgrade.sh zurueckspielen, ohne eine Datei der neuen Installation zu
# [upgrade_daten] ueberschreiben. Ohne Sicherung (Neuinstallation) geschieht still nichts.
if [ -f "$(dirname "$0")/upgrade_daten.sh" ] && . "$(dirname "$0")/upgrade_daten.sh"; then
    upgrade_daten_zurueck "$3" "$5" "$(dirname "$0")" || :
else
    echo "<WARNING> Der Baustein upgrade_daten.sh fehlt neben $(basename "$0") - der Datenordner wurde nicht zurueckgespielt."
fi

ARGV3=$3
ARGV5=$5
mkdir -p "$ARGV5/data/plugins/$ARGV3" "$ARGV5/log/plugins/$ARGV3" "$ARGV5/config/plugins/$ARGV3"
chmod 0775 "$ARGV5/data/plugins/$ARGV3" "$ARGV5/log/plugins/$ARGV3"
# Die Konfiguration traegt Token, PIN-Hash und die Liste erlaubter Rufnummern.
[ -f "$ARGV5/config/plugins/$ARGV3/signalbot.json" ] && chmod 0600 "$ARGV5/config/plugins/$ARGV3/signalbot.json"
[ -f "$ARGV5/config/plugins/$ARGV3.backup.signalbot.json" ] && chmod 0600 "$ARGV5/config/plugins/$ARGV3.backup.signalbot.json"

BOT="$ARGV5/bin/plugins/$ARGV3/sg_bot.php"
BOT_R=$(readlink -f "$BOT" 2>/dev/null)
[ -n "$BOT_R" ] || BOT_R="$BOT"
BOT_UID=$(id -u loxberry 2>/dev/null)
[ -n "$BOT_UID" ] || BOT_UID=$(id -u)
SPERRE="/tmp/$ARGV3/bot.lock"
MARKE="$ARGV5/data/plugins/$ARGV3.upgrade_laeuft"
BESTAND="$ARGV5/data/plugins/$ARGV3.bestand"

# ---- Den alten Dauerlaeufer beenden ----
#
# Der Bot laeuft dauerhaft und haelt eine Sperrdatei. Ein Update tauscht die
# Dateien unter ihm aus - LoxBerry loescht bin/plugins/<ordner>/ sogar
# vollstaendig -, der alte Prozess laeuft aber weiter und haelt die Sperre.
# Der naechste Cron-Aufruf sieht "laeuft schon" und beendet sich. Ergebnis:
# neue Oberflaeche, alter Bot, bis jemand den Rechner neu startet.
#
# WIE EIN EIGENER PROZESS ERKANNT WIRD - GEAENDERT IN 0.9.23
#
# Bis 0.9.22 wurde die Befehlszeile aus /proc/<pid>/cmdline mit einem
# Zeichentausch zu EINER Zeichenkette gemacht und per Teilzeichenkette
# durchsucht. Damit galt jeder fremde Prozess als eigener, in dessen
# Befehlszeile der Dateiname irgendwo vorkam. In WSL Ubuntu gemessen am
# 18.09.2026 mit dem Koeder "tail -f <botpfad>":
#
#     <OK> Alter Bot-Lauf (PID 683316) beendet.
#
# Gemeint war der Bot, beendet wurde der Koeder. Dieselbe Messung traf auch
# den Bot eines ZWEITEN Plugin-Ordners und den Einmallauf "sg_bot.php
# einmal" (Faelle F3 und F4 in Pruefung-SignalBot-0.9.23).
# Quelle: Bestand-2026-09-18/klasse-F-nachmessung, Zeile 11.
#
# Jetzt argumentweise: die Befehlszeile wird am Nullbyte zerlegt, argv[0]
# muss ein PHP-Interpreter sein, argv[1] GENAU der eigene Botpfad, und ein
# drittes Argument schliesst aus - "sg_bot.php einmal" und "sg_bot.php test
# ..." sind Einmallaeufe und kein Dienst. Wird relativ gestartet (die Datei
# traegt "#!/usr/bin/env php", dann steht in argv[1] der Pfad so, wie er
# aufgerufen wurde), wird ueber /proc/<pid>/cwd aufgeloest.
#
# Dieselbe Funktion steht in uninstall/uninstall - wer sie hier aendert,
# aendert sie dort mit.
sg_ist_dienst() {
    [ -r "/proc/$1/cmdline" ] || return 1
    {
        IFS= read -r -d '' sg_a0 || return 1
        IFS= read -r -d '' sg_a1 || return 1
        case "${sg_a0##*/}" in
            php|php[0-9]|php[0-9].[0-9]|php[0-9].[0-9][0-9]) ;;
            *) return 1 ;;
        esac
        if [ "$sg_a1" != "$BOT" ]; then
            case "$sg_a1" in
                /*) sg_voll="$sg_a1" ;;
                *)  sg_voll="$(readlink -f "/proc/$1/cwd" 2>/dev/null)/$sg_a1" ;;
            esac
            [ "$(readlink -f "$sg_voll" 2>/dev/null)" = "$BOT_R" ] || return 1
        fi
        IFS= read -r -d '' sg_a2 && return 1
        return 0
    } < "/proc/$1/cmdline"
}

# Alle eigenen Dienste, aufsteigend und ohne Dubletten. Zwei Quellen, weil
# keine allein reicht:
#   - die Suche ueber /proc findet auch einen Bot OHNE brauchbare
#     Sperrdatei. In WSL gemessen (Fall F6): mit geloeschter Sperrdatei lief
#     der alte Bot durch die ganze Installation weiter, hinterher liefen
#     ZWEI. Und Fall F7: die Sperrdatei kennt nur EINE Nummer, der zweite
#     Lauf blieb stehen.
#   - die Sperrdatei findet auch einen Bot, der einem anderen Benutzer
#     gehoert (von Hand als root gestartet) und deshalb durch den
#     Benutzerfilter faellt.
sg_dienste() {
    {
        for sg_d in /proc/[0-9]*; do
            sg_pid="${sg_d#/proc/}"
            sg_ist_dienst "$sg_pid" || continue
            [ "$(stat -c %u "$sg_d" 2>/dev/null)" = "$BOT_UID" ] || continue
            echo "$sg_pid"
        done
        if [ -f "$SPERRE" ]; then
            sg_p=$(head -c 12 "$SPERRE" 2>/dev/null | tr -dc '0-9')
            case "$sg_p" in
                ''|*[!0-9]*) ;;
                *) sg_ist_dienst "$sg_p" && echo "$sg_p" ;;
            esac
        fi
    } | sort -un
}

SG_ZIEL=$(sg_dienste)
if [ -n "$SG_ZIEL" ]; then
    SG_LISTE=$(printf '%s' "$SG_ZIEL" | tr '\n' ' ')
    # Vor JEDEM Signal ist geprueft: sg_dienste liefert nur argumentweise
    # bestaetigte Nummern, und vor dem harten Signal wird neu gesucht.
    kill $SG_ZIEL 2>/dev/null
    sg_i=0
    while [ $sg_i -lt 10 ]; do
        [ -n "$(sg_dienste)" ] || break
        sleep 1
        sg_i=$((sg_i + 1))
    done
    SG_REST=$(sg_dienste)
    if [ -n "$SG_REST" ]; then
        kill -9 $SG_REST 2>/dev/null
        sleep 1
    fi
    # "beendet" ist eine Zusicherung, kein Rueckgabewert: es wird nachgesehen
    # (Regeln/01, "Wirkung pruefen, nicht Rueckgabewert").
    SG_UEBRIG=$(sg_dienste)
    if [ -z "$SG_UEBRIG" ]; then
        echo "<OK> Alter Bot-Lauf beendet (PID $SG_LISTE)."
    else
        echo "<WARNING> Ein alter Bot-Lauf laeuft weiter (PID $(printf '%s' "$SG_UEBRIG" | tr '\n' ' '))."
    fi
else
    echo "<INFO> Es lief kein Bot dieses Plugins - nichts zu beenden."
fi

# Die Sperrdatei bleibt eine Quelle, aber sie ist keine Erlaubnis: gehoert
# die Nummer darin einem fremden Prozess, wird das gesagt und nichts getan.
if [ -f "$SPERRE" ]; then
    SG_SPID=$(head -c 12 "$SPERRE" 2>/dev/null | tr -dc '0-9')
    if [ -n "$SG_SPID" ] && kill -0 "$SG_SPID" 2>/dev/null && ! sg_ist_dienst "$SG_SPID"; then
        echo "<INFO> PID $SG_SPID aus der Sperrdatei gehoert nicht zum Bot - sie wird nicht angefasst."
    fi
fi

# ---- Bestand zurueckspielen (I3) ----
#
# Nur bei einer Aktualisierung (Marke liegt, Entscheidung 1) und erst JETZT:
# der alte Bot ist beendet, der neue laeuft noch nicht. Was der alte Bot in
# der Luecke schon neu geschrieben hat, wird hinten angehaengt, nicht
# ueberschrieben. Bei einer Neuinstallation hat preinstall.sh einen
# liegengebliebenen Bestand nach .alt gelegt.
case "$ARGV3" in ''|*/*|*..*) BESTAND="" ;; esac
if [ -n "$BESTAND" ] && [ -f "$MARKE" ] && [ -d "$BESTAND" ]; then
    if SG_N=$(/usr/bin/php -r '
        $b = $argv[1]; $d = $argv[2]; $n = 0; $fehl = array();
        $lies = function ($f) {
            $x = is_file($f) ? json_decode((string) @file_get_contents($f), true) : null;
            return is_array($x) ? $x : null;
        };
        foreach (array("ereignisse.json" => 300, "ausgang.json" => 200, "letzter.json" => 0, "ansage_flanke.json" => 0) as $f => $max) {
            $alt = $lies("$b/$f");
            if ($alt === null) { continue; }
            $neu = $lies("$d/$f");
            if ($max) {
                // Doppelt ist dieselbe Kennung oder derselbe Eintrag in einem zweiten Block gleicher Zeit.
                $x = array(); $gab = array(); $jetzt = array(); $ts = null;
                foreach (array_reverse(array_merge($alt, $neu === null ? array() : $neu)) as $e) {
                    $j = json_encode($e);
                    $id = isset($e["id"]);
                    $k = $id ? "id " . $e["id"] : $j;
                    $t = isset($e["ts"]) ? $e["ts"] : 0;
                    if ($t !== $ts) { $ts = $t; $jetzt = array(); }
                    $jetzt[$k] = isset($jetzt[$k]) ? $jetzt[$k] + 1 : 1;
                    if (isset($gab[$k]) && ($id || $jetzt[$k] <= $gab[$k])) { continue; }
                    $gab[$k] = $jetzt[$k];
                    $x[] = $j;
                }
                $js = "[" . implode(",", array_slice(array_reverse($x), -$max)) . "]";
            } else {
                if ($f === "letzter.json" && $neu !== null && (int) @$neu["ts"] >= (int) @$alt["ts"]) { $n++; continue; }
                $js = (string) @file_get_contents("$b/$f");
            }
            $t = "$d/$f." . getmypid() . ".tmp";
            $h = @fopen($t, "xb");
            if ($h === false) { $fehl[] = $f; continue; }
            @chmod($t, $f === "letzter.json" ? 0644 : 0600);
            $w = fwrite($h, $js);
            fclose($h);
            if ($w === strlen($js) && @rename($t, "$d/$f")) { $n++; } else { @unlink($t); $fehl[] = $f; }
        }
        echo $fehl ? implode(" ", $fehl) : $n;
        exit($fehl ? 1 : 0);
    ' "$BESTAND" "$ARGV5/data/plugins/$ARGV3" 2>/dev/null); then
        rm -rf "${BESTAND:?}"
        echo "<OK> Ereignisprotokoll und Warteschlange aus dem Update zurueckgespielt (${SG_N:-0} Dateien)."
    else
        echo "<WARNING> Nicht zurueckgespielt: ${SG_N:-Ereignisprotokoll und Warteschlange} - die Sicherung bleibt liegen: $BESTAND"
    fi
fi

# ---- Den Haus-Leser beenden (Vorschlag 3, seit 0.9.30) ----
#
# Er endet bei liegender Marke selbst (Blick in die Konfiguration je 60 s); ein
# Lauf aus der alten Fassung wird hier argumentweise gesucht und beendet: argv[0]
# ein php, argv[1] GENAU der eigene Pfad, kein argv[2] (wie sg_ist_dienst).
HAUS="$ARGV5/bin/plugins/$ARGV3/sg_haus.php"
# 0.9.44: ebenso den Meldungs-Leser (haus/meldung)
MELD="$ARGV5/bin/plugins/$ARGV3/sg_meldung.php"
SG_HN=0
for sg_d in /proc/[0-9]*; do
    mapfile -d '' -t sg_av 2>/dev/null < "$sg_d/cmdline" || continue
    if [ "${#sg_av[@]}" -eq 2 ] && { [ "${sg_av[1]}" = "$HAUS" ] || [ "${sg_av[1]}" = "$MELD" ]; } && [[ "${sg_av[0]}" =~ (^|/)php[0-9.]*$ ]]; then
        kill "${sg_d#/proc/}" 2>/dev/null && SG_HN=$((SG_HN + 1))
    fi
done
[ "$SG_HN" -gt 0 ] && echo "<OK> Haus- oder Meldungs-Leser der alten Fassung beendet ($SG_HN)."

# ---- endpunkt_ein fuer den Bestand (seit 0.9.30, E-E8, N8) ----
#
# Ab 0.9.30 ist der HTTP-Endpunkt fuer Loxone bei einer NEUinstallation aus (Werte
# ueber das MQTT-Gateway V2, Meldungen ueber die Befehlsbruecke - ohne Token). Eine
# bestehende Anlage behaelt ihn: bei einer Aktualisierung (Marke liegt) bekommen
# Konfiguration und Zweitschrift endpunkt_ein=1, wenn sie eingerichtet sind und den
# Schluessel nicht tragen. Die Linie hat kein postupgrade.sh; scheitert es hier,
# traegt die Lese-Regel in sg_config() (Datei mit Schluesseln, ohne endpunkt_ein ->
# 1). Nebendatei mit umask 077, cmp-Gegenprobe, mv -f; die Rechte setzt der Block
# am Ende (0600). Ausgegeben wird nur das Ergebnis, nie ein Wert.
if [ -f "$MARKE" ] && command -v php >/dev/null 2>&1; then
    for SG_EP in "$ARGV5/config/plugins/$ARGV3/signalbot.json" "$ARGV5/config/plugins/$ARGV3.backup.signalbot.json"; do
        [ -f "$SG_EP" ] || continue
        SG_ERG=$( (umask 077; /usr/bin/php -r '
            $f = $argv[1];
            $d = json_decode((string) @file_get_contents($f), true);
            if (!is_array($d) || array_key_exists("endpunkt_ein", $d)) { echo "nichts"; exit; }
            $andere = false;
            foreach (array_keys($d) as $k) { if ($k !== "aktionstoken" && !(is_string($k) && $k !== "" && $k[0] === "_")) { $andere = true; } }
            if (!$andere) { echo "nichts"; exit; }
            $d["endpunkt_ein"] = 1;
            $js = json_encode($d, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
            if ($js === false || @file_put_contents($f . ".neu", $js) !== strlen($js)) { @unlink($f . ".neu"); echo "fehler"; exit; }
            echo "neu";
        ' "$SG_EP" 2>/dev/null) )
        if [ "$SG_ERG" = "neu" ]; then
            if /usr/bin/php -r 'exit(json_decode((string) file_get_contents($argv[1]), true)["endpunkt_ein"] === 1 ? 0 : 1);' "$SG_EP.neu" 2>/dev/null \
               && mv -f "$SG_EP.neu" "$SG_EP"; then
                echo "<INFO> Konfiguration ergaenzt: endpunkt_ein=1 (bestehende Anlage - der HTTP-Endpunkt fuer Loxone bleibt erreichbar; abschalten im Reiter Einbindung) - $(basename "$SG_EP")."
            else
                rm -f "$SG_EP.neu"
                echo "<WARNING> endpunkt_ein liess sich in $(basename "$SG_EP") nicht ergaenzen - es gilt die Lese-Regel (Endpunkt bleibt an)."
            fi
        elif [ "$SG_ERG" != "nichts" ]; then
            echo "<WARNING> endpunkt_ein liess sich in $(basename "$SG_EP") nicht ergaenzen - es gilt die Lese-Regel (Endpunkt bleibt an)."
        fi
    done
fi

# ---- Den Dienst EINMAL von Hand aufrufen ----
#
# Hausregel seit dem 16.08.2026: jeden Cron-Dienst nach der Installation
# einmal von Hand starten und den Rueckgabewert ansehen. Der Cron schreibt
# sonst nach /dev/null, und ein Dienst, der bei jedem Lauf sofort abbricht,
# faellt jahrelang niemandem auf. Der Trockenlauf schaltet nichts: die
# Rufnummer steht auf keiner Weissliste, und 'test' laeuft ohnehin trocken.
# Er schreibt auch nichts ins Ereignisprotokoll (I3; bis 0.9.25 stand nach
# jeder Installation ein erfundenes "abgewiesen" darin).
if [ -f "$BOT" ]; then
    if AUSGABE=$(/usr/bin/php "$BOT" test "+490000000000" "hilfe" 2>&1); then
        echo "<OK> Der Hintergrunddienst laesst sich starten und findet seine Bibliothek."
    else
        echo "<FAIL> Der Hintergrunddienst bricht beim Start ab:"
        echo "$AUSGABE" | head -5 | sed 's/^/<FAIL>   /'
    fi
    # und jetzt wirklich starten, damit nicht bis zum naechsten Minutenwechsel
    # gewartet wird
    /usr/bin/php "$BOT" >/dev/null 2>&1 &
    echo "<OK> Bot gestartet. Der Cron weckt ihn kuenftig, falls er faellt."
else
    echo "<FAIL> $BOT fehlt - der Bot kann nicht starten."
fi

# Die Konfiguration traegt Token, PIN-Hash und Weissliste: 0600 auch dann,
# wenn sie erst der Probelauf oder der Start eben angelegt oder geheilt hat
# (I2; bis 0.9.25 stand das chmod nur oben, vor beiden - gemessen 644).
[ -f "$ARGV5/config/plugins/$ARGV3/signalbot.json" ] && chmod 0600 "$ARGV5/config/plugins/$ARGV3/signalbot.json"
[ -f "$ARGV5/config/plugins/$ARGV3.backup.signalbot.json" ] && chmod 0600 "$ARGV5/config/plugins/$ARGV3.backup.signalbot.json"

# Nur bei einer Aktualisierung: die Zweitschrift gehoert jetzt zu dieser Installation. sg_config_heilen() misst das am
# Zeitstempel; ohne ihn gaelte sie bis zum naechsten Speichern als Rest einer frueheren.
if [ -f "$MARKE" ] && cmp -s "$ARGV5/config/plugins/$ARGV3/signalbot.json" "$ARGV5/config/plugins/$ARGV3.backup.signalbot.json"; then
    touch -c "$ARGV5/config/plugins/$ARGV3.backup.signalbot.json"
fi

# ---- Befehlsbruecke (seit 0.9.30, Entwurf 3.3) ----
#
# Startet nur, wenn "Befehle ueber MQTT annehmen" und MQTT an sind - ab Werk aus, bei
# einer Neuinstallation also nie. Bei einer Aktualisierung liegt die Marke noch, und
# befehlsbruecke.sh startet nicht; der Waechter im Minutentakt holt den Start binnen
# 60 s nach dem Ende der Installation nach.
BBSH="$ARGV5/bin/plugins/$ARGV3/befehlsbruecke.sh"
if [ -f "$BBSH" ]; then
    BB_AUS=$(timeout 40 bash "$BBSH" start 2>&1 | head -n 1)
    case "$BB_AUS" in
        *gestartet*|*laeuft*) echo "<OK> Befehlsbruecke: $BB_AUS" ;;
        "Haken aus - kein Start.") echo "<INFO> Befehlsbruecke: aus (Reiter MQTT, Haken 'Befehle ueber MQTT annehmen')." ;;
        *) echo "<INFO> Befehlsbruecke: $BB_AUS - der Minutentakt startet sie nach, sobald der Haken an ist." ;;
    esac
fi

# Schlusstext (I6): nach einer Aktualisierung keine Schritte der
# Erstinstallation; der Satz "Die Oberflaeche legt beim ersten Aufruf ein
# Zugriffstoken an" stimmte nie - das Token legt schon der Probelauf an.
if [ -f "$MARKE" ]; then
    echo "<OK> Aktualisierung abgeschlossen - es ist nichts weiter zu tun."
else
    echo "<OK> Fertig. Naechster Schritt: im Plugin den Reiter Einstellungen oeffnen, das Signal-Konto verknuepfen und die erlaubten Absender eintragen."
fi
# [upgrade_daten] Das Update ist so weit gekommen: den Stand fuer den Abbruchfall abraeumen.
[ -f "$(dirname "$0")/upgrade_daten.sh" ] && . "$(dirname "$0")/upgrade_daten.sh" && upgrade_daten_fertig "$3" "$5"

exit 0
