import processing.serial.*;
import grafica.*;
import controlP5.*;
import java.util.ArrayList;

Serial myPort;
String inString;
String[] sensors;
int time;
int numSensors = 3;  // You can adjust this to scale for more sensors

// Data storage for plotting
ArrayList<Float> times = new ArrayList<Float>();
ArrayList<ArrayList<Float>> temps = new ArrayList<ArrayList<Float>>();
ArrayList<ArrayList<Float>> hums = new ArrayList<ArrayList<Float>>();

boolean[] sensorOn = new boolean[numSensors];  // Array to store sensor states
GPlot[] plotT, plotH;  // Arrays of plots for Temperature and Humidity
ControlP5 cp5;
Knob[] tempKnobs, humKnobs;  // Arrays of knobs for Temperature and Humidity
ToggleButton[] buttons;  // Array for toggle buttons

PrintWriter output;

void setup() {
  size(1440, 900);  // Adjust canvas size for 1440x900

  // Initialize sensor state to true (all sensors on)
  for (int i = 0; i < numSensors; i++) {
    sensorOn[i] = true;
    temps.add(new ArrayList<Float>());
    hums.add(new ArrayList<Float>());
  }

  // List serial ports
  println(join(Serial.list(), ", "));
  String portName = Serial.list()[14];  // Select appropriate port
  myPort = new Serial(this, portName, 9600);

  // Initialize plots for temperature and humidity dynamically
  plotT = new GPlot[numSensors];
  plotH = new GPlot[numSensors];

  for (int i = 0; i < numSensors; i++) {
    plotT[i] = new GPlot(this);
    plotT[i].setPos(35, 20 + i * 160);  // Adjust plot positions proportionally
    plotT[i].setDim(670, 120);  // Adjust plot dimensions proportionally
    plotT[i].setTitleText("Sensor " + (i+1) + " Temperature vs Time");
    plotT[i].getXAxis().setAxisLabelText("Time (s)");
    plotT[i].getYAxis().setAxisLabelText("Temperature (°C)");

    plotH[i] = new GPlot(this);
    plotH[i].setPos(750, 20 + i * 160);  // Adjust positions for humidity plots
    plotH[i].setDim(670, 120);  // Adjust plot dimensions proportionally
    plotH[i].setTitleText("Sensor " + (i+1) + " Humidity vs Time");
    plotH[i].getXAxis().setAxisLabelText("Time (s)");
    plotH[i].getYAxis().setAxisLabelText("Humidity (%)");
  }

  // Initialize the control library and knobs for temp/humidity
  cp5 = new ControlP5(this);
  tempKnobs = new Knob[numSensors];
  humKnobs = new Knob[numSensors];

  for (int i = 0; i < numSensors; i++) {
    tempKnobs[i] = cp5.addKnob("Temp" + i)
                     .setRange(0, 80)
                     .setValue(0)
                     .setPosition(900, 60 + i * 160)  // Adjust knob positions proportionally
                     .setRadius(60)  // Scale down the radius for smaller display
                     .setColorForeground(color(#FF5F1F))
                     .setColorBackground(color(#A9B5D9));

    humKnobs[i] = cp5.addKnob("Hum" + i)
                    .setRange(0, 100)
                    .setValue(0)
                    .setPosition(1050, 60 + i * 160)  // Adjust knob positions proportionally
                    .setRadius(60)  // Scale down the radius
                    .setColorForeground(color(#33FFFB))
                    .setColorBackground(color(#A9B5D9));
  }

  // Create toggle buttons for sensors dynamically
  buttons = new ToggleButton[numSensors];
  for (int i = 0; i < numSensors; i++) {
    buttons[i] = new ToggleButton(1300, 60 + i * 160, 50, color(#4CAF50), color(255, 0, 0), "ON", i);
  }

  // Open file for saving sensor data
  output = createWriter("sensor_data.csv");
  output.println("Time," + generateHeader());
}

// Function to generate header based on the number of sensors
String generateHeader() {
  String header = "";
  for (int i = 1; i <= numSensors; i++) {
    header += "Temp" + i + ",Hum" + i + (i < numSensors ? "," : "");
  }
  return header;
}

void draw() {
  background(255);

  if (myPort.available() > 0) {
    inString = myPort.readStringUntil('\n');
    if (inString != null) {
      inString = trim(inString);
      sensors = split(inString, ',');
      
      if (sensors.length == numSensors * 2 + 1) {
        time = int(sensors[0]);
        times.add(float(time));
        
        // Process sensor data dynamically
        for (int i = 0; i < numSensors; i++) {
          float temp = parseFloat(sensors[1 + i * 2]);
          float hum = parseFloat(sensors[2 + i * 2]);
          
          if (sensorOn[i]) {
            temps.get(i).add(temp);
            hums.get(i).add(hum);
          } else {
            temps.get(i).add(0.0);
            hums.get(i).add(0.0);
          }
          
          tempKnobs[i].setValue(average(temps.get(i)));
          humKnobs[i].setValue(average(hums.get(i)));
        }

        // Write data to file
        output.println(time + "," + join(sensors, ","));
        output.flush();
      }
    }
  }

  // Draw plots and buttons for all sensors
  for (int i = 0; i < numSensors; i++) {
    drawPlot(plotT[i], times, temps.get(i), "Temperature", i);
    drawPlot(plotH[i], times, hums.get(i), "Humidity", i);
    buttons[i].display();
  }

  cp5.update();
  cp5.draw();
}

// Function to dynamically draw plots
void drawPlot(GPlot plot, ArrayList<Float> times, ArrayList<Float> data, String dataType, int sensorIndex) {
  if (data.size() > 0) {
    plot.beginDraw();
    plot.drawBackground();
    plot.drawBox();
    plot.drawXAxis();
    plot.drawYAxis();
    plot.drawTitle();
    plot.setPoints(new GPointsArray(arrayListToFloatArray(times), arrayListToFloatArray(data)));
    plot.drawLines();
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

// Function to calculate average
float average(ArrayList<Float> data) {
  float sum = 0;
  for (Float value : data) {
    sum += value;
  }
  return data.size() > 0 ? sum / data.size() : 0;
}

// Class for toggle buttons
// Implement your ToggleButton class here (as per your original code)
