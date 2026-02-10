import processing.serial.*;
import grafica.*;
import controlP5.*;
import java.util.ArrayList;

Serial myPort;
String inString;
String[] sensors;
int time;
float temp1, hum1, temp2, hum2, temp3, hum3;

boolean sensor1On = true;
boolean sensor2On = true;
boolean sensor3On = true;

// Data storage for plotting
ArrayList<Float> times = new ArrayList<Float>();
ArrayList<Float> temps1 = new ArrayList<Float>();
ArrayList<Float> hums1 = new ArrayList<Float>();
ArrayList<Float> temps2 = new ArrayList<Float>();
ArrayList<Float> hums2 = new ArrayList<Float>();
ArrayList<Float> temps3 = new ArrayList<Float>();
ArrayList<Float> hums3 = new ArrayList<Float>();

GPlot plotT, plotH;
PrintWriter output;

// Toggle button instances
ToggleButton btn1, btn2, btn3;

ControlP5 cp5;
Knob tempKnob, humKnob;

// Variables for zooming
float zoomFactor = 1.0; // Initial zoom factor
float zoomSpeed = 0.1;  // Speed of zooming

void setup() {
  size(1920, 1000);  // Increase window size to ensure plots fit well
  // List all the available serial ports
  println(join(Serial.list(), ", "));
  // Change the number in [] to the appropriate serial port number i.e., the index(from 0-n) of the port where Arduino is connected in the list of available serial ports.
  String portName = Serial.list()[9];
  myPort = new Serial(this, portName, 9600);

  // Initialize plots with better dimensions
  plotT = new GPlot(this);
  plotT.setPos(50, 25);  // Add padding from the top and left
  plotT.setDim(1100, 400);
  plotT.setTitleText("Temperature vs Time");
  plotT.getXAxis().setAxisLabelText("Time (s)");
  plotT.getXAxis().getAxisLabel().setFontSize(40);
  plotT.getYAxis().setAxisLabelText("Temperature (°C)");
  plotT.getMainLayer().setLineWidth(2);

  plotH = new GPlot(this);
  plotH.setPos(50, 450);  // Position it below the first plot with some padding
  plotH.setDim(1100, 400);
  plotH.setTitleText("Humidity vs Time");
  plotH.getXAxis().setAxisLabelText("Time (s)");
  plotH.getYAxis().setAxisLabelText("Humidity (%)");
  plotH.getMainLayer().setLineWidth(2);

  // Open a new file in the sketch folder
  output = createWriter("sensor_data.csv");
  output.println("Time,Temp1,Hum1,Temp2,Hum2,Temp3,Hum3");

  // Create toggle buttons
  createButtons();

  // Initialize ControlP5
  cp5 = new ControlP5(this);

  // Create temperature and humidity meters
  tempKnob = cp5.addKnob("Temp")
                .setRange(0, 80)  // Set the range of the knob (0 to 80)
                .setValue(0)
                .setPosition(1250, 80)
                .setRadius(180)
                .setColorForeground(color(#FF5F1F))
                .setColorBackground(color(#A9B5D9))
                .setNumberOfTickMarks(21)  // Divide the range into 21 spokes
                .setTickMarkLength(-60)
                .showTickMarks(true);
                


  // Set the value label font and size for the knob
  PFont pfont = createFont("Arial", 60, true); // Create a font with size 60
  ControlFont font = new ControlFont(pfont);
  tempKnob.getValueLabel().setFont(font);
  tempKnob.getValueLabel().setSize(40);
  tempKnob.getValueLabel().setColor(color(#FAF8F6));
  tempKnob.getValueLabel().toUpperCase(false); // Make sure it's not uppercase
  tempKnob.getValueLabel().setPadding(0, 0);
  tempKnob.getCaptionLabel()
          .setSize(20)  // Increase the text size
          .align(ControlP5.CENTER, ControlP5.BOTTOM)
          .setColor(color(0));
  tempKnob.lock();

  humKnob = cp5.addKnob("Hum")
                .setRange(0, 100)  // Set the range of the knob (0 to 100)
                .setValue(0)
                .setPosition(1250, 490)
                .setRadius(190)
                .setColorForeground(color(#33FFFB))
                .setColorBackground(color(#A9B5D9))
                .setNumberOfTickMarks(21)  // Divide the range into 2 spokes
                .setTickMarkLength(-60)
                .showTickMarks(true);
                
  

  // Set the value label font and size for the knob
  PFont qfont = createFont("Arial", 24, true); // Create a font with size 24
  ControlFont font1 = new ControlFont(qfont);
  humKnob.getValueLabel().setFont(font1);
  humKnob.getValueLabel().setSize(40);
  humKnob.getValueLabel().toUpperCase(false); // Make sure it's not uppercase
  humKnob.getValueLabel().setPadding(0, 0);
  humKnob.lock();
}


void draw() {
  background(255);

  if (myPort.available() > 0) {
    inString = myPort.readStringUntil('\n');
    println("Received: " + inString);  // Debugging line
    if (inString != null) {
      inString = trim(inString);
      sensors = split(inString, ',');
      println("Parsed sensors: " + join(sensors, ", "));

      if (sensors.length == 7) {
        time = int(sensors[0]);
        temp1 = parseFloat(sensors[1]);
        hum1 = parseFloat(sensors[2]);
        temp2 = parseFloat(sensors[3]);
        hum2 = parseFloat(sensors[4]);
        temp3 = parseFloat(sensors[5]);
        hum3 = parseFloat(sensors[6]);

        times.add(float(time));

        // Add data to arrays if the respective sensor is on
        if (sensor1On) {
          temps1.add(temp1);
          hums1.add(hum1);
        } else {
          temps1.add(float(0));  // Adding zero to maintain array length consistency
          hums1.add(float(0));
        }
        if (sensor2On) {
          temps2.add(temp2);
          hums2.add(hum2);
        } else {
          temps2.add(float(0));
          hums2.add(float(0));
        }
        if (sensor3On) {
          temps3.add(temp3);
          hums3.add(hum3);
        } else {
          temps3.add(float(0));
          hums3.add(float(0));
        }

        // Write data to file
        output.println(time + "," + (sensor1On ? temp1 : "NA") + "," + (sensor1On ? hum1 : "NA") + "," + (sensor2On ? temp2 : "NA") + "," + (sensor2On ? hum2 : "NA") + "," + (sensor3On ? temp3 : "NA") + "," + (sensor3On ? hum3 : "NA"));
        output.flush();

        // Calculate average values and update the meter values
        float avgTemp = (sensor1On ? average(temps1) : 0) + (sensor2On ? average(temps2) : 0) + (sensor3On ? average(temps3) : 0);
        float avgHum = (sensor1On ? average(hums1) : 0) + (sensor2On ? average(hums2) : 0) + (sensor3On ? average(hums3) : 0);
        int countOn = (sensor1On ? 1 : 0) + (sensor2On ? 1 : 0) + (sensor3On ? 1 : 0);
        avgTemp /= countOn;
        avgHum /= countOn;

        tempKnob.setValue(avgTemp);
        humKnob.setValue(avgHum);
        
      }
    }
  }
textSize(25);
text("Sensor 1: ", 1750, 35,50);
text("Sensor 2: ", 1750, 105,50);
text("Sensor 3: ", 1750, 175,50);

  // Draw the plots with updated data
  drawColoredPlot(plotT, times, temps1, temps2, temps3, sensor1On, sensor2On, sensor3On);
  drawColoredPlot(plotH, times, hums1, hums2, hums3, sensor1On, sensor2On, sensor3On);

  // Display toggle buttons
  drawButtons();

  // Update and display ControlP5 knobs
  cp5.update();
  cp5.draw();
}



// Function to draw temperature/humidity plots with different colored lines
void drawColoredPlot(GPlot plot, ArrayList<Float> times, ArrayList<Float> data1, ArrayList<Float> data2, ArrayList<Float> data3, boolean sensor1On, boolean sensor2On, boolean sensor3On) {
  if (data1.size() > 0 || data2.size() > 0 || data3.size() > 0) {
    plot.beginDraw();
    plot.drawBackground();
    plot.drawBox();
    plot.drawXAxis();
    plot.drawYAxis();
    plot.drawTitle();
    plot.drawGridLines(GPlot.BOTH);
    plot.setPointSize(5);
    plot.setPointColor(color(0, 0, 0));

    // Convert ArrayList<Float> to float arrays
    float[] timesArray = arrayListToFloatArray(times);
    float[] data1Array = arrayListToFloatArray(data1);
    float[] data2Array = arrayListToFloatArray(data2);
    float[] data3Array = arrayListToFloatArray(data3);

    // Calculate the minimum and maximum values for the Y-axis limits
    float minData = Float.MAX_VALUE;
    float maxData = Float.MIN_VALUE;

    if (sensor1On && !data1.isEmpty()) {
      float[] minMax1 = getMinMax(data1);
      minData = min(minData, minMax1[0]);
      maxData = max(maxData, minMax1[1]);
    }
    if (sensor2On && !data2.isEmpty()) {
      float[] minMax2 = getMinMax(data2);
      minData = min(minData, minMax2[0]);
      maxData = max(maxData, minMax2[1]);
    }
    if (sensor3On && !data3.isEmpty()) {
      float[] minMax3 = getMinMax(data3);
      minData = min(minData, minMax3[0]);
      maxData = max(maxData, minMax3[1]);
    }

    // Add margin to the min and max values
    minData -= 0.5;
    maxData += 0.5;

    // Set Y-axis limits
    plot.setYLim(minData, maxData);

    // Draw lines for sensor 1
    if (sensor1On && data1.size() > 0) {
      plot.setLineColor(color(255, 0, 0));  // Red color for sensor 1
      plot.setLineWidth(2);
      plot.setPoints(new GPointsArray(timesArray, data1Array));
      plot.drawLines();
      plot.drawPoints();
    }
    // Draw lines for sensor 2
    if (sensor2On && data2.size() > 0) {
      plot.setLineColor(color(0, 255, 0));  // Green color for sensor 2
      plot.setLineWidth(2);
      plot.setPoints(new GPointsArray(timesArray, data2Array));
      plot.drawLines();
      plot.drawPoints();
    }
    // Draw lines for sensor 3
    if (sensor3On && data3.size() > 0) {
      plot.setLineColor(color(0, 0, 255));  // Blue color for sensor 3
      plot.setLineWidth(2);
      plot.setPoints(new GPointsArray(timesArray, data3Array));
      plot.drawLines();
      plot.drawPoints();
    }

    plot.endDraw();
  }
}

// Function to convert ArrayList<Float> to float[]
float[] arrayListToFloatArray(ArrayList<Float> list) {
  float[] array = new float[list.size()];
  for (int i = 0; i < list.size(); i++) {
    array[i] = list.get(i);
  }
  return array;
}


// Function to convert ArrayList<Float> to ArrayList<GPoint>
ArrayList<GPoint> arrayListToGPoints(ArrayList<Float> xList, ArrayList<Float> yList) {
  ArrayList<GPoint> points = new ArrayList<GPoint>();
  for (int i = 0; i < xList.size(); i++) {
    points.add(new GPoint(xList.get(i), yList.get(i)));
  }
  return points;
}


// Function to calculate average of an ArrayList<Float>
float average(ArrayList<Float> data) {
  float sum = 0;
  for (Float value : data) {
    sum += value;
  }
  return data.size() > 0 ? sum / data.size() : 0;
}
// Function to get the minimum and maximum values from an ArrayList<Float>
float[] getMinMax(ArrayList<Float> list) {
  float minVal = Float.MAX_VALUE;
  float maxVal = Float.MIN_VALUE;
  for (float value : list) {
    if (value < minVal) {
      minVal = value;
    }
    if (value > maxVal) {
      maxVal = value;
    }
  }
  return new float[]{minVal, maxVal};
}
void createButtons() {
  // Initialize toggle buttons
  btn1 = new ToggleButton(1800, 10, 50, color( #4CAF50), color(255, 0, 0), "ON");
  btn2 = new ToggleButton(1800, 80, 50, color( #4CAF50), color(255, 0, 0), "ON");
  btn3 = new ToggleButton(1800, 150, 50, color( #4CAF50), color(255, 0, 0), "ON");
}

class ToggleButton {
  float x, y, size;
  color onColor, offColor, currentColor;
  String label;
  boolean state = true;

  ToggleButton(float x, float y, float size, color onColor, color offColor, String label) {
    this.x = x;
    this.y = y;
    this.size = size;
    this.onColor = onColor;
    this.offColor = offColor;
    this.currentColor = onColor;
    this.label = label;
  }
  

void display2(int x, int y, String textContent, color textColor, color backgroundColor) {
  fill(backgroundColor);  // Set the background color
  noStroke();  // No border for the rectangle
  rect(x - 10, y - 25, textWidth(textContent) + 20, 35);  // Draw background rectangle

  fill(textColor);  // Set the text color
  text(textContent, x, y);  // Draw the text
}


  void display() {
    // Draw button shape and label
    fill(state ? color(0, 255, 0) : color(255, 0, 0));  // Green for ON, Red for OFF
    noStroke();
    rect(x, y, size, size);
    fill(0);
    textAlign(CENTER, CENTER);
    textSize(18);
    text(label, x + size / 2, y + size / 2);

// Check if button is clicked
if (mousePressed && mouseX >= x && mouseX <= x + size && mouseY >= y && mouseY <= y + size) {
  state = !state;  // Toggle the state
  if (state) {
    currentColor = onColor;
    label = "ON";
  } else {
    currentColor = offColor;
    label = "OFF";
  }

  if (this == btn1) {
    sensor1On = state;  // Update sensor1On state
  } else if (this == btn2) {
    sensor2On = state;  // Update sensor2On state
  } else if (this == btn3) {
    sensor3On = state;  // Update sensor3On state
  }

  delay(200);  // Delay to prevent rapid toggling
}

  }
}
void drawButtons() {
  // Display toggle buttons
  btn1.display();
  btn2.display();
  btn3.display();
}
void keyPressed() {
  if (key == 's' || key == 'S') {
    // Save current plot as an image
    saveFrame("plot.png");
  }
}

void stop() {
  output.flush();  // Write remaining data to file
  output.close();  // Close the file
  super.stop();
}
