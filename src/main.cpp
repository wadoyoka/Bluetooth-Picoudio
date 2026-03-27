/*
 * Pico 2W Bluetooth Audio Receiver (A2DP Sink)
 * PCM5102A DAC via I2S output
 *
 * PCM5102A接続:
 *   BCK  -> GP26
 *   LCK  -> GP27
 *   DIN  -> GP28
 *   SCK  -> GND (内部クロックモード)
 *   VCC  -> 3.3V
 *   GND  -> GND
 */

#include <BluetoothAudio.h>
#include <I2S.h>

#define I2S_BCK_PIN  26
#define I2S_LCK_PIN  27
#define I2S_DIN_PIN  28

I2S i2s(OUTPUT);
A2DPSink a2dp;

void volumeCB(void *param, int pct) {
    (void)param;
    Serial.printf("Volume: %d%%\n", pct);
}

void connectCB(void *param, bool connected) {
    (void)param;
    if (connected) {
        Serial.printf("Connected: %s\n", bd_addr_to_str(a2dp.getSourceAddress()));
    } else {
        Serial.printf("Disconnected\n");
    }
}

void setup() {
    Serial.begin(115200);

    i2s.setBCLK(I2S_BCK_PIN);
    i2s.setDATA(I2S_DIN_PIN);

    a2dp.setName("Picoudio_01");
    a2dp.setConsumer(new BluetoothAudioConsumerI2S(i2s));
    a2dp.onVolume(volumeCB);
    a2dp.onConnect(connectCB);
    a2dp.begin();

    Serial.println("BT_Audio: Waiting for connection...");
}

void loop() {
    if (BOOTSEL) {
        auto status = a2dp.trackTitle()[0] ? A2DPSink::PLAYING : A2DPSink::STOPPED;
        (void)status;
        while (BOOTSEL);
    }
}
