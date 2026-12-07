String[] data;
ArrayList<SightingDay> sightingsList = new ArrayList<SightingDay>(); // stores the sightingday object for each recorded day

void setup() {
  size(700, 960);
  data = loadStrings("mydata.txt");

  for (int i = 1; i < data.length; i++) {
    String[] pieces = split(data[i], ",");
    if (pieces.length > 10) {
      String day = pieces[1];
      float total = Float.parseFloat(pieces[2]);
      float stat = Float.parseFloat(pieces[9]);
      float mov = Float.parseFloat(pieces[10]);

      sightingsList.add(new SightingDay(day, total, stat, mov)); // create new SightingDay object to add to the list
    }
  }

  float avgSightings = calculateAverageTotal(sightingsList);
  println("Average Total Red Sightings: " + avgSightings); //not sure if this is redundant. might delete it later
}

void draw() {
  background(240);

  fill(50);
  textSize(16);
  textAlign(LEFT, TOP);
  text("Total Sightings Visualization", 30, 20);

  // first 7 data rows (more will be added)
  int numDaysPerWeek = 7;
  int totalWeeks = (int) Math.ceil(sightingsList.size() / (float) numDaysPerWeek); // Calculate how many rows (weeks) are needed based on total loaded days
  float spacing = width / (float)(numDaysPerWeek + 1);
  float startY = 120;
  float rowGap = 122; // Y positions for Weeks 1, 2, and 3

  // Draw up to as many weeks the data has
  for (int week = 0; week < totalWeeks; week++) {
    float currentY = startY + (week * rowGap);
    textSize(13);
    fill(80);
    textAlign(LEFT, CENTER);
    text("Week " + (week + 1) + ":", 15, currentY - 45);

    for (int dayInWeek = 0; dayInWeek < numDaysPerWeek; dayInWeek++) {
      int index = (week * numDaysPerWeek) + dayInWeek; // convert 2D (week, dayInWeek) position into a 1D index in sightingsList
      if (index < sightingsList.size()) {
        SightingDay s = sightingsList.get(index);
        float posX = (dayInWeek + 1) * spacing;
        s.display(posX, currentY);
      }
    }
  }
}

// Class holding data
class SightingDay {
  String dayName;
  float sightings;
  float stationary;
  float moving;

  SightingDay(String dayName, float sightings, float stationary, float moving) { // constructor
    this.dayName = dayName;
    this.sightings = sightings;
    this.stationary = stationary;
    this.moving = moving;
  }

  void display(float posX, float posY) { // draws the visual currently visible
    float circleDiameter = map(sightings, 30, 100, 25, 120);

    // Draw Circle
    fill(220, 60, 60, 180);
    stroke(150, 30, 30);
    strokeWeight(2);
    ellipse(posX, posY, circleDiameter, circleDiameter);

    // Draw blue triangle in the middle
    fill(60, 120, 240);
    noStroke();
    float triSize = 10;
    if (moving >= stationary) {
      triangle(posX, posY - triSize, posX - triSize, posY + triSize, posX + triSize, posY + triSize);
    } else {
      triangle(posX, posY + triSize, posX - triSize, posY - triSize, posX + triSize, posY - triSize);
    }

    // Labels
    textAlign(CENTER, CENTER);
    fill(30);
    textSize(11);
    text(dayName, posX, posY + (circleDiameter / 2) + 15);

    fill(255);
    textSize(12);
    text((int)sightings, posX, posY);
  }
}

// method using the SightingDay objects
float calculateAverageTotal(ArrayList<SightingDay> list) {
  float sum = 0;
  for (SightingDay s : list) {
    sum += s.sightings;
  }
  return list.size() > 0 ? sum / list.size() : 0;
}
