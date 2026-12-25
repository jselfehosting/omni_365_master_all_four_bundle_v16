<?php
declare(strict_types=1);

/**
 * Standalone PHP CLI Unit-Test Runner for Omni 365 Core & Variants
 * Usage: php wp-content/themes/omni-365-core/tests/run_omni_tests.php
 */

require_once __DIR__ . '/../inc/concordance-736-732.php';
require_once __DIR__ . '/../inc/theme-365-macro.php';
require_once __DIR__ . '/../inc/theme-173-bridge.php';
require_once __DIR__ . '/../inc/theme-117-spine.php';

$passed = 0;
$failed = 0;

function omni_assert(bool $cond, string $label): void
{
    global $passed, $failed;
    if ($cond) {
        $passed++;
    } else {
        $failed++;
        fwrite(STDERR, "[FAIL] {$label}\n");
    }
}

// 1. Core 3-Theme Specs & NIV 736 -> 732 (+4) Roll Convergence
$t365 = omni_theme_365_spec();
$t173 = omni_theme_173_spec();
$t117 = omni_theme_117_spec();
$conv = omni_niv_roll_convergence(4);

omni_assert($t365['value'] === 365 && $t365['closure_18']['delta'] === 0, 'Theme 365 closure == 0');
omni_assert($t173['value'] === 173 && $t173['closure_18']['delta'] === 0, 'Theme 173 closure == 0');
omni_assert($t117['value'] === 117 && $t117['closure_18']['delta'] === 0, 'Theme 117 closure == 0');
omni_assert($conv['full_total'] === 736, 'Base 365+173+117+81 == 736');
omni_assert($conv['tail_81_minus_4'] === 77, 'Tail 81 - 4 == 77');
omni_assert($conv['rolled_inward_total'] === 732, 'Rolled inward total == 732');
omni_assert($conv['front_roll_total'] === 736 && $conv['converged'] === true, 'Front roll 732 + 4 == 736');
omni_assert($conv['closure_736_28']['delta'] === 0 && $conv['closure_732_28']['delta'] === 0, '28-bit 736 & 732 closure == 0');

// 2. Token & 4-Endpoint Anchors (18-bit, 28-bit, 366-slot)
$yes = omni_decode_token('{Yes}');
omni_assert($yes['ascii_sum'] === 553, '{Yes} ASCII sum == 553');
omni_assert($yes['closure_18']['hex'] === '0x00229' && $yes['closure_18']['delta'] === 0, '{Yes} 18-bit hex 0x00229 & delta == 0');
omni_assert($yes['closure_28']['hex'] === '0x0000229' && $yes['closure_28']['delta'] === 0, '{Yes} 28-bit hex 0x0000229 & delta == 0');
omni_assert($yes['slot_366'] === 187, '{Yes} 366-slot == 187');

$anchors = [7333, 36666, 131130, 143000, 692, 8089, 34];
foreach ($anchors as $a) {
    $c18 = omni_close_18($a);
    $c28 = omni_close_28($a);
    $slot = omni_slot_366($a);
    omni_assert($c18['delta'] === 0, "Anchor {$a} 18-bit closure == 0");
    omni_assert($c28['delta'] === 0 && $c28['safe_24_3'] === true, "Anchor {$a} 28-bit closure == 0 & 24.3-bit SAFE");
    omni_assert($slot >= 0 && $slot < 366, "Anchor {$a} 366-slot in [0, 365]");
}

// 3. Full Manifest (142 Sources + 281 Artifacts = 423 Total)
$manifest = omni_load_manifest();
omni_assert((int)$manifest['counts']['sources'] === 142, 'Manifest sources == 142');
omni_assert((int)$manifest['counts']['artifacts'] === 281, 'Manifest artifacts == 281');
omni_assert((int)$manifest['counts']['total'] === 423, 'Manifest total == 423');
omni_assert(count($manifest['items']) === 423, 'Manifest item rows == 423');

$allConverged = true;
$allSafe28 = true;
foreach ($manifest['items'] as $row) {
    $v = (int)$row['ascii_sum'];
    $c18 = omni_close_18($v);
    $c28 = omni_close_28($v);
    $slot = omni_slot_366($v);
    if ($c18['delta'] !== 0 || $c28['delta'] !== 0 || $slot < 0 || $slot >= 366) {
        $allConverged = false;
    }
    if (!$c28['safe_24_3']) {
        $allSafe28 = false;
    }
}
omni_assert($allConverged, 'All 423 manifest items close to Delta=0 in 18-bit & 28-bit');
omni_assert($allSafe28, 'All 423 manifest items SAFE in 24.3-bit (28-bit Cycle-13)');

echo sprintf("OMNI_PHP_TESTS: passed=%d failed=%d\n", $passed, $failed);
exit($failed === 0 ? 0 : 1);
