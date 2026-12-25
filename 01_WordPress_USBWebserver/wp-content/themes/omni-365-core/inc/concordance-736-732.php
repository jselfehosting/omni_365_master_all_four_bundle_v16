<?php
declare(strict_types=1);

const OMNI_MOD_18 = 262144;
const OMNI_MASK_18 = 0x3FFFF;
const OMNI_MOD_28 = 268435456;
const OMNI_MASK_28 = 0x0FFFFFFF;
const OMNI_SLOTS_366 = 366;
const OMNI_PHI_DEG = 5.145;
const OMNI_FULCRUM_111SQ = 12321; // 111^2

function omni_close_18(int $v): array
{
    $m = $v & OMNI_MASK_18;
    $twos = (OMNI_MOD_18 - $m) & OMNI_MASK_18;
    $delta = ($m + $twos) & OMNI_MASK_18;
    return [
        'v' => $m,
        'hex' => sprintf('0x%05X', $m),
        'twos' => $twos,
        'twos_hex' => sprintf('0x%05X', $twos),
        'delta' => $delta,
        'safe_14_3' => ($m * 13) < OMNI_MOD_18,
    ];
}

function omni_close_28(int $v): array
{
    $m = $v & OMNI_MASK_28;
    $twos = (OMNI_MOD_28 - $m) & OMNI_MASK_28;
    $delta = ($m + $twos) & OMNI_MASK_28;
    return [
        'v' => $m,
        'hex' => sprintf('0x%07X', $m),
        'twos' => $twos,
        'twos_hex' => sprintf('0x%07X', $twos),
        'delta' => $delta,
        'safe_24_3' => ($m * 13) < OMNI_MOD_28,
    ];
}

function omni_slot_366(int $v): int
{
    return (($v % OMNI_SLOTS_366) + OMNI_SLOTS_366) % OMNI_SLOTS_366;
}

function omni_decode_token(string $token): array
{
    $len = strlen($token);
    $sum = 0;
    for ($i = 0; $i < $len; $i++) {
        $sum += ord($token[$i]);
    }
    $phi = deg2rad(OMNI_PHI_DEG);
    return [
        'token' => $token,
        'len' => $len,
        'ascii_sum' => $sum,
        'slot_366' => omni_slot_366($sum),
        'closure_18' => omni_close_18($sum),
        'closure_28' => omni_close_28($sum),
        'lift_3d' => [
            round(-$sum * cos($phi), 4),
            0.0,
            round($sum * sin($phi), 4),
        ],
    ];
}

/**
 * NIV-Style Numerical Chapter Convergence (81 +/- 4):
 * 365 + 173 + 117 + 81 = 736.
 * Inward roll (-4): 81 - 4 = 77 -> 732 (+4 front-roll = 736).
 * Outward roll (+4): 81 + 4 = 85 -> 740 (-4 return = 736).
 */
function omni_niv_roll_convergence(int $rollPages = 4): array
{
    $base = [365, 173, 117, 81];
    $fullTotal = array_sum($base); // 736
    $rolledTail = 81 - $rollPages; // 77
    $outTail = 81 + $rollPages; // 85
    $rolledTotal = 365 + 173 + 117 + $rolledTail; // 732
    $outTotal = 365 + 173 + 117 + $outTail; // 740
    $frontRestored = $rolledTotal + $rollPages; // 736

    return [
        'base_365_173_117_81' => $base,
        'full_total' => $fullTotal,
        'roll_pages' => $rollPages,
        'tail_81_minus_4' => $rolledTail,
        'tail_81_plus_4' => $outTail,
        'rolled_inward_total' => $rolledTotal,
        'rolled_outward_total' => $outTotal,
        'front_roll_total' => $frontRestored,
        'converged' => ($frontRestored === $fullTotal),
        'closure_736' => omni_close_18($fullTotal),
        'closure_732' => omni_close_18($rolledTotal),
        'closure_4'   => omni_close_18($rollPages),
        'closure_736_28' => omni_close_28($fullTotal),
        'closure_732_28' => omni_close_28($rolledTotal),
    ];
}

/**
 * Inverted 111^2 (12,321) Fulcrum Ratios & Stock Theme Mapping:
 * Maps each stock WordPress theme + Omni theme to 173, 117, 81+/-4, and 365.
 */
function omni_111sq_fulcrum_mapping(): array
{
    $f = OMNI_FULCRUM_111SQ; // 12,321
    $rows = [
        ['tier' => '365 (Inverted 111^2 Fulcrum)', 'val' => 365, 'stock_theme' => 'omni-365-core (Parent)', 'omni_theme' => 'omni-365-core', 'role' => 'Macro 365 cycle unifying 81, 117, 173 across 111^2 = 12,321'],
        ['tier' => '173 (Whole Variant)',          'val' => 173, 'stock_theme' => 'twentytwentyfive',       'omni_theme' => 'omni-173-variant', 'role' => 'Coupled Bridge & 4-endpoint localhost/127.0.0.1 isolation'],
        ['tier' => '117 (Canonical Spine)',        'val' => 117, 'stock_theme' => 'twentytwentyfour',       'omni_theme' => 'omni-117-variant', 'role' => 'Torah Pivot (Gen 50 + Exod 40 + Lev 27 = 117)'],
        ['tier' => '81 - 4 = 77 (Inward Roll)',    'val' => 77,  'stock_theme' => 'twentytwentythree',      'omni_theme' => 'omni-81-variant',  'role' => 'Last 4 pages roll inward (736 -> 732) & roll to front (+4)'],
        ['tier' => '81 (Center Return)',           'val' => 81,  'stock_theme' => 'twentytwentythree',      'omni_theme' => 'omni-81-variant',  'role' => 'Midpoint of 81 +/- 4 (77 <-> 81 <-> 85)'],
        ['tier' => '81 + 4 = 85 (Outward Roll)',   'val' => 85,  'stock_theme' => 'twentytwentythree',      'omni_theme' => 'omni-81-variant',  'role' => 'Symmetric +4 outward wing (740 - 4 = 736)'],
    ];
    foreach ($rows as &$r) {
        $v = (int)$r['val'];
        $r['ratio_v_to_111sq'] = round($v / $f, 8);
        $r['inv_ratio_111sq_to_v'] = round($f / $v, 6);
        $r['inv_right_is_left'] = round(-($f / $v), 6);
        $r['closure_18'] = omni_close_18($v);
    }
    return $rows;
}

function omni_load_manifest(): array
{
    $path = __DIR__ . '/../data/omni-concordance-manifest.json';
    if (!file_exists($path)) {
        return ['items' => [], 'counts' => ['sources' => 0, 'artifacts' => 0, 'total' => 0]];
    }
    $decoded = json_decode((string)file_get_contents($path), true);
    return is_array($decoded) ? $decoded : ['items' => [], 'counts' => ['sources' => 0, 'artifacts' => 0, 'total' => 0]];
}
