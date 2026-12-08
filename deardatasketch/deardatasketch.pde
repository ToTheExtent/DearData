String[] data;
ArrayList<SightingDay> sightingsList = new ArrayList<SightingDay>(); // stores the sightingday object for each recorded day
SightingDay hoveredDay = null; // tracks which day's circle is currently under the mouse
float hoveredX = 0;
float hoveredY = 0;

void setup() {
  size(700, 960);
  data = loadStrings("mydata.txt");

  for (int i = 1; i < data.length; i++) {
    String[] pieces = split(data[i], ",");
    if (pieces.length > 10) {
      String dateStr = pieces[0]; // date of the sighting record (e.g. 2026-10-12)
      String day = pieces[1];
      float total = float(pieces[2]); // convert String token to float using Processing's float()
      float sTiny = float(pieces[3]); // Scale_Tiny count
      float sMed = float(pieces[4]); // Scale_Medium count
      float sLarge = float(pieces[5]); // Scale_Large count
      float dClose = float(pieces[6]); // Dist_Close count
      float dMod = float(pieces[7]); // Dist_Moderate count
      float dFar = float(pieces[8]); // Dist_Far count
      float stat = float(pieces[9]);
      float mov = float(pieces[10]);

      sightingsList.add(new SightingDay(dateStr, day, total, sTiny, sMed, sLarge, dClose, dMod, dFar, stat, mov)); // create new SightingDay object to add to the list
    }
  }

  float avgSightings = calculateAverageTotal(sightingsList);
  println("Average Total Red Sightings: " + avgSightings); //not sure if this is redundant. might delete it later
}

void draw() {
  background(240);
  hoveredDay = null; // reset hovered day every frame before checking mouse position

  fill(50);
  textSize(16);
  textAlign(LEFT, TOP);
  text("Total Sightings Visualization", 30, 20);

  // first 7 data rows (more will be added)
  int numDaysPerWeek = 7;
  int totalWeeks = int(ceil(sightingsList.size() / float(numDaysPerWeek))); // Calculate how many rows (weeks) are needed based on total loaded days
  float spacing = width / float(numDaysPerWeek + 1);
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
        s.display(posX, currentY); // draws the visual currently visible

        // Check if mouse is hovering over this day's main visual area
        if (dist(mouseX, mouseY, posX, currentY) <= s.getHoverRadius()) {
          hoveredDay = s;
          hoveredX = posX;
          hoveredY = currentY;
        }
      }
    }
  }

  // draw hover info card and symbol legend when hovering over a day
  if (hoveredDay != null) {
    drawHoverDetails(hoveredDay, hoveredX, hoveredY);
  }
}

// Class holding data
class SightingDay {
  String dateStr;
  String dayName;
  float sightings;
  float scaleTiny;
  float scaleMedium;
  float scaleLarge;
  float distClose;
  float distModerate;
  float distFar;
  float stationary;
  float moving;

  SightingDay(String dateStr, String dayName, float sightings, float scaleTiny, float scaleMedium, float scaleLarge,
    float distClose, float distModerate, float distFar, float stationary, float moving) { // constructor
    this.dateStr = dateStr;
    this.dayName = dayName;
    this.sightings = sightings;
    this.scaleTiny = scaleTiny;
    this.scaleMedium = scaleMedium;
    this.scaleLarge = scaleLarge;
    this.distClose = distClose;
    this.distModerate = distModerate;
    this.distFar = distFar;
    this.stationary = stationary;
    this.moving = moving;
  }

  float getHoverRadius() {
    float largeDiam = map(scaleLarge, 8, 22, 54, 88); // outer radius based on largest ring size
    return max(largeDiam / 2.0, 24);
  }

  void display(float posX, float posY) { // draws the visual currently visible
    float tinyDiam = map(scaleTiny, 10, 30, 18, 40); // small-sized see-through red circle for Scale_Tiny
    float medDiam = map(scaleMedium, 18, 45, 36, 64); // medium-sized thin-outline circle for Scale_Medium
    float largeDiam = map(scaleLarge, 8, 22, 54, 88); // large-sized thick-outline circle for Scale_Large

    // draw Large scale: only a thick outline, see-through
    noFill();
    stroke(175, 45, 45, 190);
    strokeWeight(4);
    ellipse(posX, posY, largeDiam, largeDiam);

    // draw Medium scale: only a thin outline, see-through
    noFill();
    stroke(200, 55, 55, 190);
    strokeWeight(1.5);
    ellipse(posX, posY, medDiam, medDiam);

    // draw Tiny scale: same translucent circle style used for total sightings, small-sized
    fill(220, 60, 60, 180);
    stroke(150, 30, 30);
    strokeWeight(2);
    ellipse(posX, posY, tinyDiam, tinyDiam);

    // draw blue triangle in the middle (slightly above center so total sightings and squares have room)
    fill(60, 120, 240);
    noStroke();
    float triSize = 7;
    float triY = posY - 12;
    if (moving >= stationary) {
      triangle(posX, triY - triSize, posX - triSize, triY + triSize, posX + triSize, triY + triSize);
    } else {
      triangle(posX, triY + triSize, posX - triSize, triY - triSize, posX + triSize, triY - triSize);
    }

    // total sightings number in the middle
    textAlign(CENTER, CENTER);
    fill(255);
    textSize(11);
    text(int(sightings), posX, posY);

    // distance squares in order (Close = green, Moderate = dark green, Far = turquoise) below total sightings
    float closeSize = map(distClose, 14, 42, 4, 10);
    float modSize = map(distModerate, 14, 35, 4, 10);
    float farSize = map(distFar, 8, 20, 4, 10);
    float sqY = posY + 12; // below the total sightings number
    float gap = 3;
    float totalSqWidth = closeSize + modSize + farSize + (gap * 2);
    float startSqX = posX - (totalSqWidth / 2.0);

    rectMode(CORNER);
    noStroke();

    // close -> green
    fill(60, 185, 80, 225);
    rect(startSqX, sqY - (closeSize / 2.0), closeSize, closeSize);

    // meedium (Moderate) -> dark green
    fill(20, 105, 45, 225);
    rect(startSqX + closeSize + gap, sqY - (modSize / 2.0), modSize, modSize);

    // far -> turquoise
    fill(40, 205, 200, 225);
    rect(startSqX + closeSize + gap + modSize + gap, sqY - (farSize / 2.0), farSize, farSize);

    // Day label below the bottom edge of the largest circle
    textAlign(CENTER, CENTER);
    fill(30);
    textSize(11);
    text(dayName, posX, posY + (largeDiam / 2.0) + 12);
  }
}

// draws the hovered date's full data breakdown and a key legend for all symbols
void drawHoverDetails(SightingDay s, float anchorX, float anchorY) {
  float boxW = 285;
  float boxH = 265;

  // position tooltip to the right or left of the hovered item so it stays inside the canvas
  float boxX = anchorX + 35;
  if (boxX + boxW > width - 10) {
    boxX = anchorX - boxW - 35;
  }
  float boxY = constrain(anchorY - (boxH / 2.0), 15, height - boxH - 15);

  // Card background and border
  fill(255, 250);
  stroke(90);
  strokeWeight(1.5);
  rectMode(CORNER);
  rect(boxX, boxY, boxW, boxH, 8);

  // Date & day header
  fill(25);
  textAlign(LEFT, TOP);
  textSize(13);
  text(s.dateStr + " (" + s.dayName + ")", boxX + 12, boxY + 10);

  // All data values for this specific date
  textSize(11);
  fill(50);
  text("Total Sightings: " + int(s.sightings), boxX + 12, boxY + 30);
  text("Scale - Tiny: " + int(s.scaleTiny) + " | Med: " + int(s.scaleMedium) + " | Large: " + int(s.scaleLarge), boxX + 12, boxY + 46);
  text("Dist - Close: " + int(s.distClose) + " | Med: " + int(s.distModerate) + " | Far: " + int(s.distFar), boxX + 12, boxY + 62);
  text("State - Stationary: " + int(s.stationary) + " | Moving: " + int(s.moving), boxX + 12, boxY + 78);

  // Divider line before key legend
  stroke(200);
  strokeWeight(1);
  line(boxX + 12, boxY + 98, boxX + boxW - 12, boxY + 98);

  // Symbol key legend
  fill(25);
  textSize(12);
  text("Symbol Key Legend:", boxX + 12, boxY + 105);

  textSize(10.5);
  fill(60);
  float ly = boxY + 126;

  // Tiny circle legend
  fill(220, 60, 60, 180);
  stroke(150, 30, 30);
  strokeWeight(1.5);
  ellipse(boxX + 20, ly, 12, 12);
  fill(50);
  text("Small red circle: Tiny scale", boxX + 34, ly - 5);

  // Medium outline legend
  ly += 18;
  noFill();
  stroke(200, 55, 55);
  strokeWeight(1.5);
  ellipse(boxX + 20, ly, 14, 14);
  fill(50);
  text("Thin outline: Medium scale", boxX + 34, ly - 5);

  // Large outline legend
  ly += 18;
  noFill();
  stroke(175, 45, 45);
  strokeWeight(3.5);
  ellipse(boxX + 20, ly, 16, 16);
  fill(50);
  text("Thick outline: Large scale", boxX + 34, ly - 5);

  // Triangle legend
  ly += 18;
  fill(60, 120, 240);
  noStroke();
  triangle(boxX + 20, ly - 5, boxX + 15, ly + 4, boxX + 25, ly + 4);
  fill(50);
  text("Blue triangle: Up = Moving >= Stationary", boxX + 34, ly - 5);

  // Distance squares legend (in order: Close, Moderate, Far)
  ly += 20;
  noStroke();
  fill(60, 185, 80);
  rect(boxX + 14, ly - 4, 8, 8);
  fill(20, 105, 45);
  rect(boxX + 24, ly - 4, 8, 8);
  fill(40, 205, 200);
  rect(boxX + 34, ly - 4, 8, 8);
  fill(50);
  text("Squares: Close (green), Med (dark green), Far (turquoise)", boxX + 46, ly - 5);
}

// method using the SightingDay objects
float calculateAverageTotal(ArrayList<SightingDay> list) {
  float sum = 0;
  for (SightingDay s : list) {
    sum += s.sightings;
  }
  return list.size() > 0 ? sum / list.size() : 0;
}
