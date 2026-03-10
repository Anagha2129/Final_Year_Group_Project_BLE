# Final Year Group Project – BLE Audio Transfer Pipeline

## Project Overview

This project aims to develop a **wearable captioning system for deaf and hard-of-hearing users**. The system captures speech using a microphone on a Raspberry Pi, transmits the audio wirelessly to a smartphone, converts the speech into text, and displays captions on smart glasses.

The current repository contains the **Bluetooth Low Energy (BLE) communication and audio transfer pipeline** between the Raspberry Pi and a Flutter-based Android application.

---

# System Architecture

The full system architecture is designed as follows:

Microphone (Raspberry Pi)
↓
Audio captured on Raspberry Pi
↓
Audio transmitted using Bluetooth Low Energy (BLE)
↓
Flutter Android application receives audio packets
↓
Audio packets reconstructed into a WAV file
↓
Speech-to-Text processing on the phone (future step)
↓
Generated captions sent back to Raspberry Pi via BLE
↓
Captions displayed on OLED screen attached to glasses

---

# Hardware Components

The system uses the following hardware:

**Raspberry Pi Zero 2W**

* Handles microphone input
* Performs BLE transmission
* Interfaces with OLED display

**Google Voice HAT (I2S Microphone)**

* Captures speech input
* Connected to Raspberry Pi via I2S

**OLED Display**

* Displays generated captions to the user

**Android Smartphone (Samsung Galaxy A23 5G)**

* Runs the Flutter application
* Receives audio via BLE
* Will perform Speech-to-Text processing

---

# Software Stack

## Raspberry Pi

Operating System

* Raspberry Pi OS (Debian Bookworm)

Languages & Libraries

* Python 3
* Bluezero library for BLE peripheral functionality
* BlueZ Bluetooth stack

The Raspberry Pi acts as a **BLE peripheral device** and advertises itself as:

SmartGlass

It exposes a custom BLE service and characteristic used for audio transmission.

---

## Flutter Android Application

Framework

* Flutter

Packages Used

flutter_blue_plus
Used for scanning, connecting, and communicating with BLE devices.

path_provider
Used to store the reconstructed audio file on the phone.

audioplayers
Used to verify the received audio by playing it locally.

---

# BLE Configuration

The Raspberry Pi exposes a custom BLE service and characteristic:

Service UUID
12345678-1234-5678-1234-56789abcdef0

Characteristic UUID
12345678-1234-5678-1234-56789abcdef1

The characteristic sends **BLE notifications containing audio chunks**.

---

# Current Working Pipeline

The following functionality has been successfully implemented and tested.

### 1. Microphone Recording on Raspberry Pi

Audio is captured using the I2S microphone connected to the Raspberry Pi.

Example recording command used during testing:

arecord -D plughw:1 -c1 -r 48000 -f S32_LE mic_test.wav

This produces a WAV file containing recorded speech.

---

### 2. BLE Device Advertisement

The Raspberry Pi advertises itself as a BLE peripheral device:

SmartGlass

The Flutter application scans for nearby BLE devices and identifies this device.

---

### 3. BLE Connection from Flutter App

The Flutter application:

1. Scans for BLE devices
2. Detects the SmartGlass device
3. Connects to the Raspberry Pi
4. Discovers available services
5. Subscribes to the custom audio characteristic

---

### 4. Audio Transmission via BLE

The Raspberry Pi reads the recorded WAV file and sends it in **small chunks (~500 bytes)** using BLE notifications.

Example behaviour:

Audio file
↓
Split into chunks
↓
Chunks transmitted via BLE notifications

---

### 5. Audio Reception in Flutter

The Flutter application listens for incoming BLE notifications.

Each notification contains a small portion of the audio data.

Example debug output:

Received chunk: 500
Total received: 284000

Each chunk is appended to an in-memory buffer until the entire file is received.

---

### 6. Audio Reconstruction

Once enough bytes have been received, the Flutter application reconstructs the audio file.

The reconstructed file is saved as:

received_audio.wav

Location on Android device:

/data/user/0/com.example.ble_caption_app/app_flutter/received_audio.wav

---

### 7. Audio Playback Verification

To confirm successful transmission and reconstruction, the Flutter app includes a **playback feature**.

The stored WAV file can be played directly on the phone using the audioplayers package.

Working pipeline:

Raspberry Pi microphone
↓
record WAV file
↓
BLE transmission
↓
Flutter receives chunks
↓
Flutter reconstructs WAV file
↓
Flutter stores file
↓
Phone plays received audio

---

# Current Development Status

The BLE audio transfer pipeline is **fully operational**.

Working features:

* BLE device scanning
* BLE connection to Raspberry Pi
* Custom BLE service discovery
* Audio transmission via BLE notifications
* Audio chunk buffering
* WAV file reconstruction
* Audio playback verification

---

# Next Development Stage

The next step in the project is **Speech-to-Text (STT) processing**.

The STT module will:

1. Take the reconstructed audio file `received_audio.wav`
2. Run a speech recognition model on the phone
3. Generate caption text
4. Send captions back to the Raspberry Pi via BLE
5. Display captions on the OLED display

---

# Repository Structure

Current repository layout:

Final_Year_Group_Project_BLE

flutter_app/
lib/
main.dart

android/
ios/

pubspec.yaml

assets/
models/

---

# Contributors

Final Year Group Project Team

This repository currently contains the **BLE communication and audio pipeline implementation**.
Additional modules such as Speech-to-Text and caption rendering will be integrated in later stages.

---

# Future Improvements

Planned improvements include:

* Real-time streaming audio instead of file-based transfer
* On-device speech recognition
* Latency optimisation
* Error handling for BLE packet loss
* Caption streaming to the OLED display
