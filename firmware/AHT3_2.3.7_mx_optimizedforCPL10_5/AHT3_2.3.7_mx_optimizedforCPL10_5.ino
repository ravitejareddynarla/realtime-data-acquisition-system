#include <Wire.h>
#include <Adafruit_AHTX0.h>

Adafruit_AHTX0 aht1, aht2;
#define TCAADDR 0x70

bool sensor1On = true;
bool sensor2On = true;

void tcaselect(uint8_t i) {
  if (i > 7) return;
  Wire.beginTransmission(TCAADDR);
  Wire.write(1 << i);
  Wire.endTransmission();
}

void setup() {
  Serial.begin(9600);
  Wire.begin();

  // Initialize the first sensor on channel 1
  tcaselect(1);
  if (!aht1.begin()) {
    Serial.println("Could not find AHT25 sensor 1 on channel 1!");
    while (1) delay(10);
  } else {
    Serial.println("AHT25 sensor 1 initialized on channel 1.");
  }

  // Initialize the second sensor on channel 2
  tcaselect(2);
  if (!aht2.begin()) {
    Serial.println("Could not find AHT25 sensor 2 on channel 2!");
    while (1) delay(10);
  } else {
    Serial.println("AHT25 sensor 2 initialized on channel 2.");
  }

  Serial.println("RESET");
}

void loop() {
  if (Serial.available() > 0) {
    String command = Serial.readStringUntil('\n');
    command.trim();
    if (command == "sensor1 on") {
      sensor1On = true;
    } else if (command == "sensor1 off") {
      sensor1On = false;
    } else if (command == "sensor2 on") {
      sensor2On = true;
    } else if (command == "sensor2 off") {
      sensor2On = false;
    }
  }

  unsigned long time = millis() / 1000;
  sensors_event_t humidity1, temp1;
  sensors_event_t humidity2, temp2;

  // Read from first sensor on channel 1
  if (sensor1On) {
    tcaselect(1);
    aht1.getEvent(&humidity1, &temp1);
  } else {
    temp1.temperature = 0;
    humidity1.relative_humidity = 0;
  }

  // Read from second sensor on channel 2
  if (sensor2On) {
    tcaselect(2);
    aht2.getEvent(&humidity2, &temp2);
  } else {
    temp2.temperature = 0;
    humidity2.relative_humidity = 0;
  }


  // Send data to serial
  Serial.print(time);
  Serial.print(",");
  Serial.print(temp1.temperature);
  Serial.print(",");
  Serial.print(humidity1.relative_humidity);
  Serial.print(",");
  Serial.print(temp2.temperature);
  Serial.print(",");
  Serial.println(humidity2.relative_humidity);

  delay(1000); // Delay between readings
}
