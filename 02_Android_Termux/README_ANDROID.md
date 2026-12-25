# Omni 365 Core — Android / Termux Full-Media Deploy Kit (v2)

## Loopback Isolation (Consent-Locked)
- Bind local PHP/Python servers strictly to `127.0.0.1:8089` (no external broadcast).
- `GenesisObservatory` keeps `RelativeStreamReceiver` at `android:exported="false"`.

## Included Media (`media/`, 41 files)
- `media/images/` — 20 verified PNG figures
- `media/audio/` — 5 audio tracks (`1200 Hz`, `1400 Hz`, `1800 Hz`, `4420 Hz`, `cycle13_427.mp3`)
- `media/3d_models/` — 10 interactive 3D HTML viewers + 6 CSV coordinate ledgers

## Quick Termux Setup
```bash
mkdir -p ~/omni_termux && unzip -o omni_android_termux_deploy_kit_v2.zip -d ~/omni_termux
cd ~/omni_termux
php -S 127.0.0.1:8089 -t wp-content/themes/omni-365-core
```
To inject into a local `wordpress-7.2.zip` while keeping stock themes (`twentytwentythree`, `twentytwentyfour`, `twentytwentyfive`):
```bash
unzip -q wordpress-7.2.zip -d ~/wp_android
cp -r wp-content/themes/* ~/wp_android/wordpress/wp-content/themes/
mkdir -p ~/wp_android/wordpress/wp-content/uploads/omni-media ~/wp_android/wordpress/media
cp -r media/* ~/wp_android/wordpress/wp-content/uploads/omni-media/
cp -r media/* ~/wp_android/wordpress/media/
```
