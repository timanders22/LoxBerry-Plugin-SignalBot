<?php
/* Angaben fuer den Healthcheck (bin/healthcheck, gesund.php). */
return array(
    'name' => 'Signal Bot - Befehle per Chat',
    'bibliothek' => 'htmlauth/sg_lib.php',
    'lage' => 'sg_gesund_lage',
    'takt' => array('cron.01min'),
    'konfig' => array('signalbot.json' => '.backup.signalbot.json'),
);
