<?php
/**
 * USBWebserver v8.6.5 Local WordPress Configuration Template
 * Rename to wp-config.php inside usbwebserver/root/ after creating the 'wordpress' DB in phpMyAdmin.
 */
define( 'DB_NAME', 'wordpress' );
define( 'DB_USER', 'root' );
define( 'DB_PASSWORD', 'usbw' );
define( 'DB_HOST', '127.0.0.1:3307' ); // USBWebserver v8.6.5 default MySQL port (change to 127.0.0.1:3306 if configured)
define( 'DB_CHARSET', 'utf8mb4' );
define( 'DB_COLLATE', '' );

// Local-only isolation (no external tunnel)
define( 'WP_DEFAULT_THEME', 'omni-365-core' );

$table_prefix = 'wp_';
define( 'WP_DEBUG', false );

if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}
require_once ABSPATH . 'wp-settings.php';
