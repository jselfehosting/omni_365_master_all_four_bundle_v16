<?php
declare(strict_types=1);

/**
 * Core Theme 3 of 3: 117 Canonical Spine (Gen 50 + Exod 40 + Lev 27 = 117)
 */
function omni_theme_117_spec(): array
{
    $torah_spine = 50 + 40 + 27; // 117
    return [
        'key' => '117',
        'name' => '117 Canonical Spine (Torah Pivot)',
        'value' => $torah_spine,
        'books_canon' => 66,
        'psalm_finale' => 150,
        'closure_18' => omni_close_18($torah_spine),
    ];
}
