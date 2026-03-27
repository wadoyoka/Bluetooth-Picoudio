# Raspberry Pi Pico 2W Bluetooth Audio Receiver (A2DP Sink)

Pico 2W をBluetoothオーディオレシーバーとして使用し、スマートフォン等からの音声をI2S経由でPCM5102A DACに出力するサンプルプログラムです。

## 機能
- A2DP Sink（Bluetooth音声受信）
- SBCコーデック対応
- I2S経由でPCM5102A DACに出力
- AVRCP対応（再生/一時停止/スキップ等）
- 音量変更・接続状態のシリアル通知

## ハードウェア

### 必要なもの
- Raspberry Pi Pico 2W (RP2350)
- PCM5102A DACモジュール

### 配線

| PCM5102 | Pico 2W | 備考 |
|:--------|:--------|:-----|
| VCC | 3.3V | |
| GND | GND | |
| BCK | GP26 | Bit Clock |
| LCK | GP27 | LR Clock (Word Select) |
| DIN | GP28 | Data In |
| SCK | GND | 内部クロックモード |

**注意:** PCM5102AのSCKピンが浮いていると音が出ません。GNDに接続してください。

## 開発環境
- VSCode + PlatformIO
- Arduino-Pico (Earle Philhower コア)
- 外部ライブラリ不要（arduino-picoコア組み込みのBluetoothAudio/I2Sを使用）

## ビルドと書き込み

### PlatformIO CLI の場合
```bash
# ビルド
pio run

# 書き込み（USB接続時）
pio run -t upload

# シリアルモニタで動作確認
pio device monitor
```

### BOOTSELモードでの書き込み
Pico 2WがUSBデバイスとして認識されない場合:
1. Pico 2Wの **BOOTSEL** ボタンを押しながらUSBケーブルを接続
2. PCにUSBマスストレージとしてマウントされる
3. `.pio/build/pico2w/firmware.uf2` をドラッグ＆ドロップでコピー
4. 自動的に再起動して実行開始

## 使い方
1. 上記の配線でPCM5102AをPico 2Wに接続
2. `platformio.ini` の `upload_port` / `monitor_port` を自分の環境に合わせて修正
3. ビルド＆書き込み
4. スマートフォン等のBluetooth設定から **"Picoudio_01"** を探してペアリング
5. 音楽を再生するとPCM5102Aから音声が出力されます
