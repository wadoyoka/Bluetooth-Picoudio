# Bluetooth Audio Receiver 設計方針

## 概要
本プロジェクトを A2DP Source（送信）から **A2DP Sink（受信）** に改変し、
スマートフォン等からのBluetooth音声をI2S経由で外付けDAC（PCM5102A）に出力する。

## ハードウェア構成

### マイコン
- Raspberry Pi Pico 2W (RP2350)

### DAC
- PCM5102A（I2S入力、内部クロックモード）

### 配線

| PCM5102 ピン | Pico 2W ピン | 備考 |
|:------------|:------------|:-----|
| VCC | 3.3V | |
| GND | GND | |
| BCK | GP26 | Bit Clock |
| LCK | GP27 | LR Clock (Word Select) |
| DIN | GP28 | Data In |
| SCK | GND | 内部クロック生成モード |

**注意:** PCM5102AのSCKピンが浮いていると音が出ない。MCLKを供給しない場合はGNDに接続すること。

## ソフトウェア構成

### フレームワーク
- PlatformIO + Arduino (Earle Philhower Arduino-Pico コア)
- `BluetoothAudio` ライブラリ（arduino-picoコア組み込み）
- `I2S` ライブラリ（arduino-picoコア組み込み）

### 使用ライブラリ
| ライブラリ | 用途 | 提供元 |
|:----------|:-----|:------|
| BluetoothAudio | A2DPSink, BluetoothAudioConsumerI2S | arduino-pico コア |
| I2S | I2S出力制御 | arduino-pico コア |
| arduino-audio-tools | オーディオユーティリティ（将来拡張用） | pschatzmann氏 |

### アーキテクチャ
```
スマートフォン
    │ Bluetooth A2DP (SBC codec)
    ▼
Pico 2W (CYW43 BT)
    │ A2DPSink → SBCデコード → PCMデータ
    │ BluetoothAudioConsumerI2S
    ▼
I2S (PIO) : BCK=GP26, LCK=GP27, DIN=GP28
    │
    ▼
PCM5102A DAC → アナログ音声出力
```

### 実装コード (src/main.cpp)
```cpp
#include <BluetoothAudio.h>
#include <I2S.h>

I2S i2s(OUTPUT);
A2DPSink a2dp;

void setup() {
    Serial.begin(115200);

    i2s.setBCLK(26);  // BCK
    i2s.setDATA(28);  // DIN

    a2dp.setName("Picoudio_01");
    a2dp.setConsumer(new BluetoothAudioConsumerI2S(i2s));
    a2dp.onVolume(volumeCB);
    a2dp.onConnect(connectCB);
    a2dp.begin();
}

void loop() {}
```

### platformio.ini
```ini
[env:pico2w]
platform = https://github.com/maxgerhardt/platform-raspberrypi.git
board = rpipico2w
framework = arduino
board_build.core = earlephilhower

lib_deps =
    https://github.com/pschatzmann/arduino-audio-tools.git

build_flags =
    -DPIO_FRAMEWORK_ARDUINO_ENABLE_BLUETOOTH
```

### 機能
- Bluetoothデバイス名: "Picoudio_01"
- SBCコーデック対応（A2DP標準）
- 音量変更通知（シリアル出力）
- 接続/切断通知（シリアル出力）
- AVRCP対応（play/pause/forward/backward等）
