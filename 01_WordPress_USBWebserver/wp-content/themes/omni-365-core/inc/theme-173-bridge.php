<?php
declare(strict_types=1);

/**
 * Core Theme 2 of 3: 173 Coupled Bridge & 4-Endpoint Isolation
 */
function omni_theme_173_spec(): array
{
    return [
        'key' => '173',
        'name' => '173 Coupled Bridge (Whole Variant)',
        'value' => 173,
        'ratio_365_173' => round(365 / 173, 6),
        'cycle_13' => 13,
        'endpoints' => [
            ['id' => '1A', 'host' => '0143SURFACEPRO', 'anchor' => 143000, 'lock' => 'localhost'],
            ['id' => '1B', 'host' => 'AIV150IVVI', 'anchor' => 692, 'lock' => 'http://localhost:8787'],
            ['id' => '2',  'host' => 'Android/Termux', 'anchor' => 8089, 'lock' => '127.0.0.1:8089'],
            ['id' => '3',  'host' => 'GenesisObservatory', 'anchor' => 34, 'lock' => 'android:exported="false"'],
        ],
        'closure_18' => omni_close_18(173),
    ];
}
