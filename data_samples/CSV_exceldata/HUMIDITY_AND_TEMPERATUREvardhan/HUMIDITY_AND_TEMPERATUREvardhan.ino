

#include "DHT.h"

#define DHTPIN2 2     // Digital pin connected to the DHT sensor
#define DHTPIN3 3

#define DHTTYPE DHT11   // DHT 11

// sensr pin 2
DHT dht2(DHTPIN2, DHTTYPE);

// sensr pin 3
DHT dht3(DHTPIN3, DHTTYPE);

void setup() {
  Serial.begin(9600);
  Serial.println(F("DHTxx test!"));

  dht2.begin();
  dht3.begin();
}

void loop() {
 delay(1000);
int t = millis();
Serial.print(" Time ");
Serial.print(t/1000);

 
 float h2 = dht2.readHumidity();
   float t2 = dht2.readTemperature();
float f2 = dht2.readTemperature(true);
  if (isnan(h2) || isnan(t2) || isnan(f2)) {
    Serial.println(F("Failed to read from DHT sensor!"));
    return;
  }
  
  float hif2 = dht2.computeHeatIndex(f2, h2);
  // Compute heat index in Celsius (isFahreheit = false)
  float hic2 = dht2.computeHeatIndex(t2, h2, false);
Serial.print("  sensor1 ");
  Serial.print(F("Humidity: "));
  Serial.print(h2);
  Serial.print(F("%  Temperature: "));
  Serial.print(t2);
  Serial.print(F("°C "));
 // Serial.print(f2);
  //Serial.print(F("°F  Heat index: "));
  //Serial.print(hic2);
  //Serial.print(F("°C "));
 // Serial.print(hif2);
 // Serial.print(F("°F"));
Serial.print(" sensor2 ");
 float h3 = dht3.readHumidity();
   float t3 = dht3.readTemperature();
float f3 = dht3.readTemperature(true);
  if (isnan(h3) || isnan(t3) || isnan(f3)) {
    Serial.println(F("Failed to read from DHT sensor!"));
    return;
  }
  float hif3 = dht3.computeHeatIndex(f3, h3);
  // Compute heat index in Celsius (isFahreheit = false)
  float hic3 = dht3.computeHeatIndex(t3, h3, false);

  Serial.print(F("Humidity: "));
  Serial.print(h3);
  Serial.print(F("%  Temperature: "));
  Serial.print(t3);
  Serial.print(F("°C "));
  //Serial.print(f3);
 // Serial.print(F("°F  Heat index: "));
 // Serial.print(hic3);
 // Serial.print(F("°C "));
 // Serial.print(hif3);
  Serial.println(" ");
}
