# Bluetooth-Picoudio

Raspberry Pi Pico 2W を使用した Bluetooth オーディオレシーバー。A2DP Sink で受信した音声を I2S 経由で PCM5102A DAC に出力する。

## ビルド

```bash
pio run                 # ビルド
pio run -t upload       # Pico 2W へアップロード（BOOTSEL モード）
pio run -t clean        # クリーンビルド
pio device monitor      # シリアルモニタ (115200 baud)
```

- フレームワーク: Arduino-Pico (Earle Philhower core)
- ビルドツール: PlatformIO
- ビルドフラグ: `-DPIO_FRAMEWORK_ARDUINO_ENABLE_BLUETOOTH` (platformio.ini で設定済み)

## コーディング規約

- **言語**: コード（変数名・関数名）は英語、コメント・ドキュメントは日本語
- **構造**: Arduino 形式 (`setup()` / `loop()`)
- **ピン定義**: `#define` + `UPPER_SNAKE_CASE` (例: `I2S_BCK_PIN`)
- **コールバック**: `CB` サフィックス (例: `volumeCB`, `connectCB`)
- **未使用パラメータ**: `(void)param;` でキャスト
- **デバッグ出力**: `Serial.printf()`

## コミットメッセージ

フォーマット: `type: :shortcode: description`

```
feat: :sparkles: 新機能の説明
fix(scope): :bug: バグ修正の説明
docs: :books: ドキュメント更新の説明
```

- **Unicode 絵文字は禁止** — shortcode 形式のみ使用すること
- 有効な type: `feat`, `fix`, `refactor`, `style`, `test`, `remove`, `docs`, `seo`, `perf`, `format`, `package`, `revert`, `merge`, `wip`, `dev`, `release`, `chore`, `ci`
- Lefthook の commit-msg フックで自動チェックされる

## ハードウェア

| Pico 2W | PCM5102A | 機能 |
|---------|----------|------|
| GP26 | BCK | ビットクロック |
| GP27 | LCK | LR クロック (Word Select) |
| GP28 | DIN | データ |

**注意**: PCM5102A の SCK ピンは GND に接続すること（内部クロックモード）

## タスク完了時の確認

1. `pio run` でビルドが通ること
2. コミットメッセージが `type: :shortcode: description` フォーマットであること
