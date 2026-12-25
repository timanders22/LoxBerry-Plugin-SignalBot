<?php
/** Schaubild der Linie: was gezeigt und bedient wird. Zeichnen, Pruefen und Senden macht schaubild.php. Rufnummern und Nachrichtentexte kommen nie hinein. */
if (!function_exists('sg_config')) { require_once __DIR__ . '/sg_lib.php'; }
if (PHP_SAPI !== 'cli' && realpath((string) $_SERVER['SCRIPT_FILENAME']) === realpath(__FILE__)) { http_response_code(403); exit; }

if (!function_exists('sg_schaubild')) {

/** Das eingerichtete Befehlswort am Anfang eines Ereignisses; '' = keines mehr eingerichtet. */
function sg_schaubild_wort(array $cfg, $detail)
{
    $s = explode(' -> ', (string) $detail)[0];
    $wort = '';
    foreach ($cfg['befehle'] as $b) {
        $w = (string) $b['wort'];
        if ($w !== '' && ($s === $w || strpos($s, $w . ' ') === 0) && strlen($w) > strlen($wort)) { $wort = $w; }
    }
    return $wort;
}

/** Ergebnis eines Befehls: Ereigniswort => array(Farbe der Zeitleiste, Lage der Karte, Text). */
function sg_schaubild_ergebnisse()
{
    return array('bestaetigt' => array('gut', 'an', sg_t('BILD.E_BESTAETIGT')), 'uebergeben' => array('gut', 'an', sg_t('BILD.E_UEBERGEBEN')),
        'unbestaetigt' => array('warn', 'warn', sg_t('BILD.E_UNBESTAETIGT')), 'fehlgeschlagen' => array('schlecht', 'fehler', sg_t('BILD.E_FEHL')));
}

function sg_schaubild_abweisung(array $cfg, $detail)
{
    $d = array('Bremse' => 'BILD.A_BREMSE', 'nicht auf der Weissliste' => 'BILD.A_FREMD', 'Gast abgelaufen' => 'BILD.A_GAST');
    if (isset($d[$detail])) { return sg_t($d[$detail]); }
    $w = sg_schaubild_wort($cfg, $detail);
    return $w !== '' ? sprintf(sg_t('BILD.A_WORT'), $w) : '';
}

function sg_schaubild_wann($ts) { return $ts >= strtotime('today') ? sprintf(sg_t('BILD.UM'), date('H:i', $ts)) : date('d.m. H:i', $ts); }

function sg_schaubild()
{
    $cfg = sg_config();
    $w = sg_status_werte($cfg, false);
    $jetzt = time();
    $von = $jetzt - 86400;
    $heute = strtotime('today');
    $ergebnis = sg_schaubild_ergebnisse();
    $chat = array();
    $ab = array();
    $meldung = array();
    $sperre = array();
    $zu = null;
    $zuletzt = array();
    $zahl = array('befehl' => 0, 'ab' => 0, 'pin' => 0);
    foreach (sg_ereignisse() as $x) {
        if (!is_array($x) || !isset($x['ts'], $x['was'])) { continue; }
        $ts = (int) $x['ts'];
        $was = (string) $x['was'];
        $detail = isset($x['detail']) ? (string) $x['detail'] : '';
        if ($was === 'gesperrt') { $zu = $zu === null ? $ts : $zu; continue; }
        if ($was === 'entsperrt') {
            if ($zu !== null && $ts > $von) { $sperre[] = array('von' => $zu, 'bis' => $ts, 'art' => 'grau'); }
            $zu = null;
            continue;
        }
        if (isset($ergebnis[$was])) {
            $wort = sg_schaubild_wort($cfg, $detail);
            if ($wort !== '') { $zuletzt[$wort] = array($ts, $ergebnis[$was]); }
            if ($ts >= $heute) { $zahl['befehl']++; }
            if ($ts > $von) { $chat[] = array('von' => $ts, 'bis' => $ts, 'art' => $ergebnis[$was][0], 'text' => ($wort !== '' ? $wort : sg_t('BILD.FRUEHER')) . ' – ' . $ergebnis[$was][2]); }
        } elseif ($was === 'abgewiesen' || $was === 'PIN falsch') {
            $pin = $was === 'PIN falsch';
            if ($ts >= $heute) { $zahl[$pin ? 'pin' : 'ab']++; }
            if ($ts > $von) { $ab[] = array('von' => $ts, 'bis' => $ts, 'art' => $pin ? 'schlecht' : 'ernst', 'text' => $pin ? sg_t('BILD.PIN') : sg_schaubild_abweisung($cfg, $detail)); }
        } elseif ($ts > $von && in_array($was, array('Meldung', 'quittiert', 'unquittiert'), true)) {
            $meldung[] = array('von' => $ts, 'bis' => $ts, 'art' => $was === 'unquittiert' ? 'warn' : 0, 'text' => sg_t($was === 'Meldung' ? 'BILD.M_PLUGIN' : ($was === 'quittiert' ? 'BILD.M_QUITTIERT' : 'BILD.M_OFFEN')));
        }
    }
    $gesperrt = !empty($cfg['gesperrt']);
    if ($gesperrt && $zu !== null) { $sperre[] = array('von' => $zu, 'bis' => $jetzt, 'art' => 'grau'); }

    $strom = $w['alter'] >= 0 && $w['alter'] <= SG_HERZ_GRENZE;
    $regler = array(
        array('id' => 'sperren', 'befehl' => 'sperren', 'name' => sg_t('EINST.K_SPERREN'), 'http' => sg_endpunkt_ein($cfg) ? sg_endpunkt('sperren') : ''),
        array('id' => 'entsperren', 'befehl' => 'entsperren', 'name' => sg_t('EINST.K_ENTSPERREN'), 'frage' => sg_t('BILD.F_ENTSPERREN'), 'http' => sg_endpunkt_ein($cfg) ? sg_endpunkt('entsperren') : ''),
    );
    $schlange = sg_warteschlange();
    $karten = array(
        array('name' => sg_t('BILD.K_BOT'), 'lage' => !$w['bot'] ? 'fehler' : ($gesperrt || !$strom ? 'warn' : 'an'), 'text' => sg_t(!$w['bot'] ? 'BILD.STEHT' : (!$strom ? 'BILD.KEIN_STROM' : ($gesperrt ? 'BILD.GESPERRT' : 'BILD.BEREIT'))),
            'werte' => array(array(sg_t('BILD.LEBENSZEICHEN'), $w['alter'] < 0 ? '–' : sg_schaubild_wann($jetzt - $w['alter'])), array(sg_t('BILD.ANNAHME'), sg_t($gesperrt ? 'ALLG.GESPERRT' : 'ALLG.FREI'))),
            'regler' => array('sperren', 'entsperren')),
        array('name' => sg_t('BILD.K_HEUTE'), 'lage' => $zahl['pin'] + $zahl['ab'] > 0 ? 'warn' : ($zahl['befehl'] > 0 ? 'an' : 'aus'), 'text' => empty($cfg['audit']) ? sg_t('BILD.OHNE_PROTOKOLL') : '',
            'werte' => array(array(sg_t('BILD.BEFEHLE'), $zahl['befehl']), array(sg_t('BILD.ABGEWIESEN'), $zahl['ab']), array(sg_t('BILD.PIN'), $zahl['pin']))),
        array('name' => sg_t('BILD.K_MELDUNGEN'), 'lage' => $w['offen'] > 0 ? 'warn' : ($schlange ? 'an' : 'aus'),
            'werte' => array(array(sg_t('BILD.WARTEND'), count($schlange)), array(sg_t('BILD.OFFEN'), $w['offen']), array(sg_t('BILD.NACHTRUHE'), sg_nachtruhe($cfg) ? sprintf(sg_t('BILD.BIS'), $cfg['nacht_bis']) : ($cfg['nacht_von'] !== '' ? sprintf(sg_t('BILD.AB'), $cfg['nacht_von']) : sg_t('BILD.KEINE'))))),
    );

    $befehle = array();
    foreach ($cfg['befehle'] as $i => $b) {
        if (empty($b['aktiv']) || $b['wort'] === '') { continue; }
        $z = isset($zuletzt[$b['wort']]) ? $zuletzt[$b['wort']] : null;
        $stufe = sg_t(array('sofort' => 'BILD.S_SOFORT', 'rueckfrage' => 'BILD.S_FRAGE', 'pin' => 'BILD.S_PIN')[$b['stufe']]);
        $werte = array(array(sg_t('BILD.THEMA'), $b['thema'] === '' ? '–' : sg_mqtt_thema_voll($cfg, $b['thema'])),
            array(sg_t('BILD.WERT'), $b['wert_art'] === 'zahl' ? sprintf(sg_t('BILD.VON_BIS'), (int) $b['min'], (int) $b['max']) : $b['wert']));
        if ($b['zweit'] !== '') { $werte[] = array(sg_t('BILD.ZWEIT'), sg_t('BILD.JA')); }
        if ($b['absender'] !== '') { $werte[] = array(sg_t('BILD.ABSENDER'), sg_t('BILD.EINZELNE')); }
        $werte[] = array(sg_t('BILD.ZULETZT'), $z === null ? '–' : sg_schaubild_wann($z[0]) . ', ' . $z[1][2]);
        $befehle[] = array($z === null ? 0 : $z[0], -$i, array('name' => $b['wort'], 'lage' => $z === null ? 'aus' : $z[1][1], 'text' => $stufe, 'werte' => $werte));
    }
    rsort($befehle);
    $befehle = array_map(function ($x) { return $x[2]; }, array_slice($befehle, 0, 12));

    $spuren = array(array('name' => sg_t('BILD.SP_CHAT'), 'strecken' => $chat), array('name' => sg_t('BILD.ABGEWIESEN'), 'strecken' => $ab));
    if ($meldung) { $spuren[] = array('name' => sg_t('BILD.K_MELDUNGEN'), 'strecken' => $meldung); }
    if ($sperre) { $spuren[] = array('name' => sg_t('BILD.SP_GESPERRT'), 'strecken' => $sperre); }
    return array('stand' => $w['alter'] < 0 ? null : $jetzt - $w['alter'], 'alt_ab' => SG_HERZ_GRENZE, 'hinweis' => sg_upgrade_marke() ? sg_t('BILD.G_AKTUALISIERUNG') : '', 'regler' => $regler, 'teile' => array(
        array('art' => 'karten', 'id' => 'bot', 'titel' => sg_t('BILD.T_BOT'), 'karten' => $karten),
        array('art' => 'zeitleiste', 'id' => 'tag', 'titel' => sg_t('BILD.T_TAG'), 'text' => sg_t('BILD.X_TAG'), 'von' => $von, 'bis' => $jetzt, 'spuren' => empty($cfg['audit']) && !$chat && !$ab ? array() : $spuren, 'leer' => sg_t('BILD.OHNE_PROTOKOLL'),
            'legende' => array('gut' => sg_t('BILD.L_GUT'), 'warn' => sg_t('BILD.L_WARN'), 'schlecht' => sg_t('BILD.L_FEHL'), 'ernst' => sg_t('BILD.ABGEWIESEN'))),
        array('art' => 'karten', 'id' => 'befehle', 'titel' => sg_t('BILD.T_BEFEHLE'), 'text' => sg_t('BILD.X_BEFEHLE'), 'karten' => $befehle, 'leer' => sg_t('BILD.LEER_BEFEHLE'))));
}

function sg_schaubild_sperre($befehl)
{
    if (sg_upgrade_marke()) { return sg_t('BILD.G_AKTUALISIERUNG'); }
    $zu = !empty(sg_config()['gesperrt']);
    if ($befehl === 'sperren' && $zu) { return sg_t('BILD.G_SCHON_ZU'); }
    return $befehl === 'entsperren' && !$zu ? sg_t('BILD.G_SCHON_FREI') : '';
}

function sg_schaubild_linie()
{
    static $L = null;
    if ($L !== null) { return $L; }
    $L = array(
        't' => 'sg_t',
        'titel' => 'SignalBot',
        'bild' => 'sg_schaubild',
        'cfg' => 'sg_config',
        'speichern' => function ($block) {
            list($ok, ) = sg_config_aendern(function ($c) use ($block) { $c['schaubild'] = $block; return $c; });
            return $ok ? true : sg_t('BILD.G_SPEICHERN');
        },
        'befehle' => function () {
            $z = require (basename(dirname(__DIR__)) === 'plugins' ? dirname(__DIR__, 4) . '/bin/plugins/' . basename(__DIR__) : dirname(__DIR__, 2) . '/bin') . '/befehle_zuordnung.php';
            foreach (array('sperren', 'entsperren') as $k) {
                $z['befehle'][$k]['tun'] = function () use ($k) {
                    list($ok, ) = sg_befehl_bruecke(sg_befehl_ausfuehren($k, array(), 'web'));
                    return array($ok, $ok ? '' : sg_t('BILD.G_SPEICHERN'));
                };
            }
            return $z;
        },
        'sperre' => 'sg_schaubild_sperre',
    );
    return $L;
}

}
return sg_schaubild_linie();
