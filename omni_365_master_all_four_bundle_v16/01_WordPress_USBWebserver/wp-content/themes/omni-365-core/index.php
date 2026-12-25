<?php
declare(strict_types=1);

require_once __DIR__ . '/functions.php';
$conv = omni_niv_roll_convergence(4);
$t365 = omni_theme_365_spec();
$t173 = omni_theme_173_spec();
$t117 = omni_theme_117_spec();
$c365_28 = omni_close_28((int)$t365['value']);
$c173_28 = omni_close_28((int)$t173['value']);
$c117_28 = omni_close_28((int)$t117['value']);
$c77_28  = omni_close_28((int)$conv['tail_81_minus_4']);
$fulcrumRows = omni_111sq_fulcrum_mapping();
$manifest = omni_load_manifest();

$tokenRaw = isset($_GET['token']) ? (string)$_GET['token'] : '{Yes}';
if ($tokenRaw === '') {
    $tokenRaw = '{Yes}';
}
$decodedFull = omni_decode_token($tokenRaw);
$hasBraces = (strlen($tokenRaw) >= 2 && $tokenRaw[0] === '{' && $tokenRaw[strlen($tokenRaw) - 1] === '}');
$decodedInner = $hasBraces ? omni_decode_token(substr($tokenRaw, 1, -1)) : null;

$mediaBaseCandidates = [
    [__DIR__ . '/../../uploads/omni-media', '/wp-content/uploads/omni-media'],
    [__DIR__ . '/media', './media'],
    [__DIR__ . '/../../../media', '/media'],
];
$mediaImages = [];
$mediaModels = [];
$mediaAudio  = [];
foreach ($mediaBaseCandidates as [$fsBase, $urlBase]) {
    if (is_dir($fsBase . '/images') || is_dir($fsBase . '/3d_models') || is_dir($fsBase . '/audio')) {
        if (is_dir($fsBase . '/images')) {
            $imgs = glob($fsBase . '/images/*.png') ?: [];
            sort($imgs);
            foreach ($imgs as $p) {
                $b = basename($p);
                $mediaImages[] = ['name' => $b, 'url' => $urlBase . '/images/' . rawurlencode($b)];
            }
        }
        if (is_dir($fsBase . '/3d_models')) {
            $mods = glob($fsBase . '/3d_models/*.{html,csv}', GLOB_BRACE) ?: [];
            sort($mods);
            foreach ($mods as $p) {
                $b = basename($p);
                $mediaModels[] = ['name' => $b, 'url' => $urlBase . '/3d_models/' . rawurlencode($b)];
            }
        }
        if (is_dir($fsBase . '/audio')) {
            $auds = glob($fsBase . '/audio/*.{mp3,wav}', GLOB_BRACE) ?: [];
            sort($auds);
            foreach ($auds as $p) {
                $b = basename($p);
                $mediaAudio[] = ['name' => $b, 'url' => $urlBase . '/audio/' . rawurlencode($b)];
            }
        }
        break;
    }
}

require __DIR__ . '/header.php';
?>
<div class="omni-header">
  <h1>Omni 365 Core &amp; 736 &rarr; 732 (+4 NIV Roll) Concordance</h1>
  <p>Active Theme / Variant: <strong><?php echo htmlspecialchars(omni_active_variant(), ENT_QUOTES, 'UTF-8'); ?></strong> | Fulcrum: <strong>111&sup2; = 12,321</strong> | Sources: <?php echo (int)$manifest['counts']['sources']; ?> | Artifacts: <?php echo (int)$manifest['counts']['artifacts']; ?> | Total: <?php echo (int)$manifest['counts']['total']; ?></p>
</div>

<div class="omni-decoder-box">
  <h2>Live 18-Bit &amp; 28-Bit Token Decoder (<code>?token=...</code>)</h2>
  <form method="get" action="" class="omni-decoder-form">
    <input type="text" name="token" value="<?php echo htmlspecialchars($tokenRaw, ENT_QUOTES, 'UTF-8'); ?>" placeholder="Enter any {...} or plain token (e.g. {Yes})" />
    <button type="submit">Decode Token</button>
    <a class="omni-preset" href="?token=%7BYes%7D">{Yes}</a>
    <a class="omni-preset" href="?token=%7B365%2C%20173%2C%20117%2C%2081%7D">{365, 173, 117, 81}</a>
    <a class="omni-preset" href="?token=AIV150IVVI">AIV150IVVI</a>
  </form>

  <div class="omni-grid">
    <div class="omni-card">
      <h3>Full Token (<code>len=<?php echo $decodedFull['len']; ?></code>)</h3>
      <p>ASCII Sum (v): <strong><?php echo $decodedFull['ascii_sum']; ?></strong> | 366-Slot: <strong><?php echo $decodedFull['slot_366']; ?></strong></p>
      <p>18b: <code><?php echo $decodedFull['closure_18']['hex']; ?></code> (<code><?php echo str_pad(decbin($decodedFull['closure_18']['v']), 18, '0', STR_PAD_LEFT); ?></code>) | -v18: <code><?php echo $decodedFull['closure_18']['twos_hex']; ?></code></p>
      <p>28b: <code><?php echo $decodedFull['closure_28']['hex']; ?></code> | -v28: <code><?php echo $decodedFull['closure_28']['twos_hex']; ?></code></p>
      <p>3D Lift (5.145&deg;): <code>(<?php echo $decodedFull['lift_3d'][0]; ?>, 0.0, <?php echo $decodedFull['lift_3d'][2]; ?>)</code></p>
      <span class="omni-badge">&Delta;18=<?php echo $decodedFull['closure_18']['delta']; ?> | &Delta;28=<?php echo $decodedFull['closure_28']['delta']; ?> | <?php echo $decodedFull['closure_18']['safe_14_3'] ? '14.3b SAFE' : '24.3b SAFE'; ?></span>
    </div>
    <?php if ($decodedInner !== null): ?>
    <div class="omni-card">
      <h3>Inner String (<code>len=<?php echo $decodedInner['len']; ?></code>)</h3>
      <p>ASCII Sum (v): <strong><?php echo $decodedInner['ascii_sum']; ?></strong> | 366-Slot: <strong><?php echo $decodedInner['slot_366']; ?></strong></p>
      <p>18b: <code><?php echo $decodedInner['closure_18']['hex']; ?></code> (<code><?php echo str_pad(decbin($decodedInner['closure_18']['v']), 18, '0', STR_PAD_LEFT); ?></code>) | -v18: <code><?php echo $decodedInner['closure_18']['twos_hex']; ?></code></p>
      <p>28b: <code><?php echo $decodedInner['closure_28']['hex']; ?></code> | -v28: <code><?php echo $decodedInner['closure_28']['twos_hex']; ?></code></p>
      <p>3D Lift (5.145&deg;): <code>(<?php echo $decodedInner['lift_3d'][0]; ?>, 0.0, <?php echo $decodedInner['lift_3d'][2]; ?>)</code></p>
      <span class="omni-badge">&Delta;18=<?php echo $decodedInner['closure_18']['delta']; ?> | &Delta;28=<?php echo $decodedInner['closure_28']['delta']; ?> | <?php echo $decodedInner['closure_18']['safe_14_3'] ? '14.3b SAFE' : '24.3b SAFE'; ?></span>
    </div>
    <?php endif; ?>
  </div>
</div>

<div class="omni-grid">
  <div class="omni-card">
    <h3>Theme 1: 365 Macro Core</h3>
    <p>Value: <strong><?php echo $t365['value']; ?></strong> (18b: <?php echo $t365['closure_18']['hex']; ?> | 28b: <?php echo $c365_28['hex']; ?>)</p>
    <p>366-Slot: <strong><?php echo omni_slot_366((int)$t365['value']); ?></strong></p>
    <span class="omni-badge">Closure &Delta; = <?php echo $t365['closure_18']['delta']; ?></span>
  </div>
  <div class="omni-card">
    <h3>Theme 2: 173 Whole Variant</h3>
    <p>Value: <strong><?php echo $t173['value']; ?></strong> (18b: <?php echo $t173['closure_18']['hex']; ?> | 28b: <?php echo $c173_28['hex']; ?>)</p>
    <p>366-Slot: <strong><?php echo omni_slot_366((int)$t173['value']); ?></strong></p>
    <span class="omni-badge">Closure &Delta; = <?php echo $t173['closure_18']['delta']; ?></span>
  </div>
  <div class="omni-card">
    <h3>Theme 3: 117 Canonical Spine</h3>
    <p>Value: <strong><?php echo $t117['value']; ?></strong> (18b: <?php echo $t117['closure_18']['hex']; ?> | 28b: <?php echo $c117_28['hex']; ?>)</p>
    <p>366-Slot: <strong><?php echo omni_slot_366((int)$t117['value']); ?></strong></p>
    <span class="omni-badge">Closure &Delta; = <?php echo $t117['closure_18']['delta']; ?></span>
  </div>
  <div class="omni-card">
    <h3>81 &plusmn; 4 (77 / 81 / 85 &rarr; 732 + 4 = 736)</h3>
    <p>Rolled: <strong><?php echo $conv['rolled_inward_total']; ?></strong> + <strong><?php echo $conv['roll_pages']; ?></strong> front = <strong><?php echo $conv['front_roll_total']; ?></strong> (28b: <?php echo $c77_28['hex']; ?>)</p>
    <p>366-Slot (77): <strong><?php echo omni_slot_366((int)$conv['tail_81_minus_4']); ?></strong></p>
    <span class="omni-badge"><?php echo $conv['converged'] ? 'NIV CONVERGED (&Delta;=0)' : 'CHECK'; ?></span>
  </div>
</div>

<h2>111&sup2; (12,321) Inverted Fulcrum &amp; Stock Theme Mapping</h2>
<table class="omni-table">
  <thead>
    <tr>
      <th>Tier / Roll</th>
      <th>Value (v)</th>
      <th>Stock WP Theme</th>
      <th>Omni Theme</th>
      <th>v / 111&sup2;</th>
      <th>111&sup2; / v (Inv)</th>
      <th>RIGHT_IS_LEFT (&minus;)</th>
      <th>18b Hex (&Delta;)</th>
    </tr>
  </thead>
  <tbody>
    <?php foreach ($fulcrumRows as $fr): ?>
    <tr>
      <td><strong><?php echo htmlspecialchars($fr['tier'], ENT_QUOTES, 'UTF-8'); ?></strong></td>
      <td><?php echo (int)$fr['val']; ?></td>
      <td><code><?php echo htmlspecialchars($fr['stock_theme'], ENT_QUOTES, 'UTF-8'); ?></code></td>
      <td><code><?php echo htmlspecialchars($fr['omni_theme'], ENT_QUOTES, 'UTF-8'); ?></code></td>
      <td><?php echo number_format($fr['ratio_v_to_111sq'], 6); ?></td>
      <td><?php echo number_format($fr['inv_ratio_111sq_to_v'], 6); ?></td>
      <td><?php echo number_format($fr['inv_right_is_left'], 6); ?></td>
      <td><code><?php echo $fr['closure_18']['hex']; ?></code> (&Delta;=<?php echo $fr['closure_18']['delta']; ?>)</td>
    </tr>
    <?php endforeach; ?>
  </tbody>
</table>

<h2>Master Inventory (<?php echo count($manifest['items']); ?> Items Mapped &mdash; 18-Bit, 28-Bit &amp; 366-Slot Verified)</h2>
<table class="omni-table">
  <thead>
    <tr>
      <th>#</th>
      <th>Class</th>
      <th>Title</th>
      <th>Type</th>
      <th>Tier</th>
      <th>ASCII (v)</th>
      <th>18-Bit Hex</th>
      <th>28-Bit Hex</th>
      <th>366-Slot</th>
      <th>Closure (&Delta;18 / &Delta;28)</th>
      <th>24.3-Bit Buffer</th>
    </tr>
  </thead>
  <tbody>
    <?php foreach ($manifest['items'] as $row):
      $v = (int)$row['ascii_sum'];
      $c18 = omni_close_18($v);
      $c28 = omni_close_28($v);
      $slot = omni_slot_366($v);
    ?>
    <tr>
      <td><?php echo (int)$row['id']; ?></td>
      <td><?php echo htmlspecialchars((string)$row['class'], ENT_QUOTES, 'UTF-8'); ?></td>
      <td><?php echo htmlspecialchars((string)$row['title'], ENT_QUOTES, 'UTF-8'); ?></td>
      <td><?php echo htmlspecialchars((string)$row['type'], ENT_QUOTES, 'UTF-8'); ?></td>
      <td><strong><?php echo htmlspecialchars((string)$row['tier'], ENT_QUOTES, 'UTF-8'); ?></strong></td>
      <td><?php echo $v; ?></td>
      <td><code><?php echo $c18['hex']; ?></code></td>
      <td><code><?php echo $c28['hex']; ?></code></td>
      <td><?php echo $slot; ?></td>
      <td><?php echo $c18['delta']; ?> / <?php echo $c28['delta']; ?></td>
      <td><?php echo $c28['safe_24_3'] ? 'SAFE (&le;24.3b)' : 'WRAPS'; ?></td>
    </tr>
    <?php endforeach; ?>
  </tbody>
</table>

<h2>Bundled Media: Images (<?php echo count($mediaImages); ?>), 3D Models &amp; CSVs (<?php echo count($mediaModels); ?>), Audio (<?php echo count($mediaAudio); ?>)</h2>
<div class="omni-grid" id="omni_media_gallery">
  <div class="omni-card">
    <h3>Corrected 3D Models &amp; CSV Ledgers (<?php echo count($mediaModels); ?>)</h3>
    <ul>
      <?php foreach ($mediaModels as $m): ?>
      <li><a href="<?php echo htmlspecialchars($m['url'], ENT_QUOTES, 'UTF-8'); ?>" target="_blank"><?php echo htmlspecialchars($m['name'], ENT_QUOTES, 'UTF-8'); ?></a></li>
      <?php endforeach; ?>
    </ul>
  </div>
  <div class="omni-card">
    <h3>Verified PNG Figures (<?php echo count($mediaImages); ?>)</h3>
    <ul>
      <?php foreach ($mediaImages as $img): ?>
      <li><a href="<?php echo htmlspecialchars($img['url'], ENT_QUOTES, 'UTF-8'); ?>" target="_blank"><?php echo htmlspecialchars($img['name'], ENT_QUOTES, 'UTF-8'); ?></a></li>
      <?php endforeach; ?>
    </ul>
  </div>
  <div class="omni-card">
    <h3>Audio Tracks (<?php echo count($mediaAudio); ?>)</h3>
    <ul>
      <?php foreach ($mediaAudio as $aud): ?>
      <li>
        <div><a href="<?php echo htmlspecialchars($aud['url'], ENT_QUOTES, 'UTF-8'); ?>" target="_blank"><?php echo htmlspecialchars($aud['name'], ENT_QUOTES, 'UTF-8'); ?></a></div>
        <audio controls preload="none" style="width:100%; margin:4px 0;"><source src="<?php echo htmlspecialchars($aud['url'], ENT_QUOTES, 'UTF-8'); ?>"></audio>
      </li>
      <?php endforeach; ?>
    </ul>
  </div>
</div>

<?php require __DIR__ . '/footer.php'; ?>
