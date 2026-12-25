<?php
declare(strict_types=1);
?><!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Omni 365 Core &mdash; <?php echo htmlspecialchars(omni_active_variant(), ENT_QUOTES, 'UTF-8'); ?></title>
  <?php if (function_exists('wp_head')) { wp_head(); } ?>
  <link rel="stylesheet" href="<?php echo function_exists('get_template_directory_uri') ? htmlspecialchars(get_template_directory_uri(), ENT_QUOTES, 'UTF-8') : '.'; ?>/style.css">
</head>
<body>
<div class="omni-wrap">
