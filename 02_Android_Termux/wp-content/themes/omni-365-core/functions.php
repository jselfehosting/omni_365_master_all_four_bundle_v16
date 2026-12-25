<?php
declare(strict_types=1);

require_once __DIR__ . '/inc/concordance-736-732.php';
require_once __DIR__ . '/inc/omni-namespace.php';
require_once __DIR__ . '/inc/theme-365-macro.php';
require_once __DIR__ . '/inc/theme-173-bridge.php';
require_once __DIR__ . '/inc/theme-117-spine.php';

if (!function_exists('omni_active_variant')) {
    function omni_active_variant(): string
    {
        return defined('OMNI_ACTIVE_VARIANT') ? (string)OMNI_ACTIVE_VARIANT : '365-core';
    }
}

if (function_exists('add_action')) {
    add_action('wp_enqueue_scripts', function (): void {
        wp_enqueue_style('omni-365-core', get_template_directory_uri() . '/style.css', [], '4.0.0');
    });
}
