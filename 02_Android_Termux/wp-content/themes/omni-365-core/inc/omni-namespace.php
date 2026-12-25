<?php
declare(strict_types=1);

/**
 * Unified Omni Namespace Registry (name = space = namespace, Delta = 0)
 * Maps com.genesisai (Java SelfNumber/BaseNode), 000..08_Diagrams, omni-365-core, and loopback scopes.
 */
function omni_namespace_registry(): array
{
    $entries = [
        ['layer' => 'Java Android Core',  'namespace' => 'com.genesisai',     'entry' => 'BaseNode<T> / SelfNumber<T>',       'v' => 1334,   'scope' => 'exported=false (SDK 34)'],
        ['layer' => 'Java JNI Native',    'namespace' => 'com.genesisai',     'entry' => 'NativeEngine.java (runRadialCycle)','v' => 692,    'scope' => 'localhost / local JNI'],
        ['layer' => 'Java Verifier CLI',  'namespace' => 'com.genesisai',     'entry' => 'OmniNamespaceVerifier.java',        'v' => 6217,   'scope' => 'Offline CLI (Delta=0)'],
        ['layer' => 'Fortran / Ring 00',  'namespace' => '000 / 00_e0_Origin','entry' => 'e0_origin.f90 / e0_state_t',        'v' => 0,      'scope' => 'Center Origin (0,0,0)'],
        ['layer' => 'Fortran / Ring 08',  'namespace' => '08_Diagrams',       'entry' => 'mod_diagrams.f90',                  'v' => 261452, 'scope' => 'Apex turnaround (-1)'],
        ['layer' => 'WordPress Parent',   'namespace' => 'omni-365-core',     'entry' => 'inc/omni-namespace.php',            'v' => 365,    'scope' => 'localhost:8080 (USBW)'],
        ['layer' => 'Termux Loopback',    'namespace' => 'omni_fold_fs.py',   'entry' => '127.0.0.1:8089',                    'v' => 8089,   'scope' => '127.0.0.1:8089 loopback'],
    ];
    foreach ($entries as &$e) {
        $e['closure_18'] = omni_close_18((int)$e['v']);
        $e['closure_28'] = omni_close_28((int)$e['v']);
        $e['slot_366']   = omni_slot_366((int)$e['v']);
    }
    return $entries;
}
