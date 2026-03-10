# System Summary: Microphone Recording and BLE Audio Transfer

## Hardware Setup

The system uses the following hardware components:

* **Raspberry Pi Zero 2 W**
* **Google Voice HAT (I2S microphone)**
* **Android smartphone (Samsung Galaxy A23 5G)**
* **Bluetooth Low Energy (BLE)** communication between the Pi and the phone.

The Google Voice HAT provides a **digital I2S microphone interface**, which is ideal for speech capture and compatible with Raspberry Pi audio drivers.

The device appeared on the Pi as:

```
card 1: sndrpigooglevoi
device 0: Google voiceHAT SoundCard HiFi voicehat-hifi-0
```

---

# 1. Recording Audio from the Microphone

## Environment

The microphone recording was performed **directly on the Raspberry Pi via SSH** from a Mac terminal.

The SSH connection was established using:

```
ssh group5@group5.local
```

This allowed commands to be executed on the Pi remotely.

---

## Recording Command

Audio was recorded using the **ALSA command line tool `arecord`**.

The exact command used was:

```
arecord -D plughw:1 -c1 -r 48000 -f S32_LE -t wav mic_test.wav
```

### Explanation of Parameters

| Parameter      | Meaning                                                        |
| -------------- | -------------------------------------------------------------- |
| `-D plughw:1`  | Selects audio device **card 1**, which is the Google Voice HAT |
| `-c1`          | Record **mono audio** (single channel)                         |
| `-r 48000`     | Sampling rate **48 kHz**                                       |
| `-f S32_LE`    | **32-bit little-endian PCM format**                            |
| `-t wav`       | Save output as a **WAV file**                                  |
| `mic_test.wav` | Output filename                                                |

---

## Recording Duration

For testing purposes, recordings were made manually for approximately **10 seconds** of spoken audio.

The command runs until interrupted, so recording was stopped with:

```
CTRL + C
```

---

# 2. Storage of the Recorded Audio File

The recorded file was saved locally on the Raspberry Pi filesystem.

File location:

```
/home/group5/mic_test.wav
```

This WAV file contains the captured speech.

To verify that the file contained valid audio data, the file was transferred to the Mac and played back.

---

## Copying the File to the Laptop

The file was transferred using **SCP**:

```
scp group5@group5.local:/home/group5/mic_test.wav ~/Desktop/
```

This copied the file from the Raspberry Pi to the Mac Desktop for verification.

Listening to the file confirmed that:

* the **correct microphone** was used
* the recording contained **clear speech audio**

---

# 3. BLE Audio Transmission from Raspberry Pi

After confirming that the microphone recording worked, the next step was to transmit the audio file to the phone using **Bluetooth Low Energy**.

A **Python BLE server** was implemented on the Raspberry Pi using the **Bluezero library**.

The Pi acted as a **BLE peripheral**.

---

## BLE Configuration

The Pi advertised the device name:

```
SmartGlass
```

A custom GATT service was created.

### Service UUID

```
12345678-1234-5678-1234-56789abcdef0
```

### Characteristic UUID

```
12345678-1234-5678-1234-56789abcdef1
```

This characteristic supports:

```
read
notify
```

---

## Python BLE Server

The BLE server was run from the Raspberry Pi terminal using:

```
python3 ble_audio_server.py
```

The script performs the following tasks:

1. Opens the recorded WAV file:

```
mic_test.wav
```

2. Reads the file in **small chunks (~500 bytes)**

3. Sends each chunk as a **BLE notification packet**

4. Continues sending until the entire file is transmitted.

Example output from the Pi:

```
Starting BLE audio server...
Advertisement registered
Phone subscribed — sending audio
Opening mic_test.wav
Total chunks: 641
Audio transfer complete
```

---

# 4. Flutter Application (BLE Client)

The Android phone runs a **Flutter application**.

The app uses the **flutter_blue_plus** library to act as a **BLE central device**.

The phone performs the following steps:

1. Scan for BLE devices
2. Discover the device named **SmartGlass**
3. Connect to the device
4. Discover services and characteristics
5. Subscribe to BLE notifications

---

## Receiving Audio Data

The Flutter app listens to the BLE characteristic stream:

```
c.lastValueStream.listen(...)
```

Each notification contains a chunk of audio data.

Example logs from Flutter:

```
Received chunk: 500
Total received: 243000
Received chunk: 500
Total received: 243500
```

The app stores the data in an **audio buffer array**:

```
List<int> audioBuffer
```

---

# 5. Reconstructing the Audio File on the Phone

Once enough data has been received, the Flutter app reconstructs the WAV file.

The file is saved using the **path_provider** library.

Saved location:

```
/data/user/0/com.example.ble_caption_app/app_flutter/received_audio.wav
```

Example Flutter output:

```
Saved audio file to:
/data/user/0/com.example.ble_caption_app/app_flutter/received_audio.wav
```

---

# 6. Playback of the Received Audio

To verify successful reconstruction, the app used the **audioplayers** package.

A "Play Received Audio" button was added to the Flutter interface.

Pressing the button plays:

```
received_audio.wav
```

This confirmed that:

* BLE transmission was successful
* the audio data was reconstructed correctly
* the received audio matches the original microphone recording.

---

# Final Working Pipeline

The completed system at this stage functions as:

```
Google Voice HAT microphone
↓
Raspberry Pi recording (arecord)
↓
mic_test.wav stored on Pi
↓
BLE server reads WAV file
↓
audio sent in ~500 byte BLE packets
↓
Flutter app receives packets
↓
audio buffer reconstructed
↓
received_audio.wav saved on phone
↓
phone plays audio successfully
```

---

# Outcome of This Stage

This stage successfully demonstrates:

* **microphone acquisition on embedded hardware**
* **wireless BLE data transmission**
* **file reconstruction on a mobile device**
* **end-to-end audio verification**

This forms the **foundation of the AR caption glasses system**.

The next stage of development is to apply **speech-to-text processing to the received audio file** and display the resulting captions in the Flutter application.
