// PHONE HABITS - a Dear Data style sketch
// Each row of phoneUsage.csv becomes one AppUsage object.
// Hover over a mark to see its details.

Table table;
ArrayList<AppUsage> items = new ArrayList<AppUsage>();

AppUsage hovered = null;

String[] categories = {"Social media", "Messaging", "Gaming", "Entertainment",
  "Music", "Education", "Productivity"};
color[] catColours;

void setup() {
  fullScreen();
  smooth(8);

  catColours = new color[] {
    color(255, 46, 147), // Social media - pink
    color(0, 229, 255), // Messaging - cyan
    color(61, 255, 107), // Gaming - green
    color(255, 138, 0), // Entertainment - orange
    color(157, 77, 255), // Music - purple
    color(230, 255, 0), // Education - yellow
    color(47, 107, 255)    // Productivity - blue
  };

  loadData();
}

void loadData() {
  table = loadTable("phoneUsage.csv", "header,csv");
  if (table == null) {
    println("Could not find data/phoneUsage.csv");
    return;
  }

  int total = table.getRowCount();
  for (int i = 0; i < total; i++) {
    TableRow row = table.getRow(i);
    // columns by position: 0 Item, 1 Date, 2 Apps, 3 Duration, 4 Category, 5 Notifications, 6 Pick ups
    String date = clean(row.getString(1));
    String app = clean(row.getString(2));
    String durText = clean(row.getString(3));
    float mins = toMinutes(durText);
    int cat = categoryNumber(clean(row.getString(4)));
    int notif = int(clean(row.getString(5)));
    int pick = int(clean(row.getString(6)));

    items.add(new AppUsage(date, app, durText, mins, cat, notif, pick, i, total));
  }

  // find the biggest values so every item can be scaled
  float maxMins = 1, maxNotif = 1, maxPick = 1;
  for (AppUsage a : items) {
    maxMins = max(maxMins, a.minutes);
    maxNotif = max(maxNotif, a.notifications);
    maxPick = max(maxPick, a.pickups);
  }
  for (AppUsage a : items) a.setSizes(maxMins, maxNotif, maxPick);
}

void draw() {
  background(12, 12, 20);

  hovered = null;
  for (AppUsage a : items) {
    if (a.isOver()) {
      hovered = a;
      break;
    }
  }
  cursor(hovered != null ? HAND : ARROW);

  // 1. thin lines joining each day to the next
  for (int i = 0; i < items.size() - 1; i++) {
    items.get(i).connectTo(items.get(i + 1));
  }
  // 2. rings, 3. dots (drawn after so they sit on top)
  for (AppUsage a : items) a.displayRing();
  for (AppUsage a : items) a.displayDot();

  drawText();

  // the hover outline and information card go on top of everything
  if (hovered != null) {
    hovered.displayHighlight();
    drawCard(hovered, mouseX + 20, mouseY + 20);
  }
}

void keyPressed() {
  if (key == 's' || key == 'S') {
    save("phone-habits.png");
    println("Saved phone-habits.png");
  }
}

// ---------- helper functions ----------

// the CSV contains hidden non-breaking spaces, so swap them for normal ones
String clean(String s) {
  if (s == null) return "";
  return s.replace('\u00A0', ' ').trim();
}

// Convert from hour-minute format to minutes as numbers, "4h 35m" -> 275, "55m" -> 55, "4h" -> 240
float toMinutes(String text) {
  String s = clean(text);
  float total = 0;
  String[] h = match(s, "(\\d+)h");
  if (h != null) total += int(h[1]) * 60;
  String[] m = match(s, "(\\d+)m");
  if (m != null) total += int(m[1]);
  return total;
}

int categoryNumber(String name) {
  for (int i = 0; i < categories.length; i++) {
    if (categories[i].equalsIgnoreCase(name)) return i;
  }
  return 0;
}

// information card that follows the mouse
void drawCard(AppUsage a, float cx, float cy) {
  String[] lines = {
    a.app,
    categories[a.category],
    "Date: " + a.date,
    "Time on app: " + a.durationText,
    "Notifications: " + a.notifications,
    "Pick-ups: " + a.pickups
  };

  textSize(16);
  textAlign(LEFT);

  // card size from the longest line of text
  float boxW = 0;
  for (String l : lines) boxW = max(boxW, textWidth(l));
  boxW += 30;
  float lineH = 26;
  float boxH = lines.length * lineH + 20;

  // keep the card on the screen
  cx = constrain(cx, 10, width - boxW - 10);
  cy = constrain(cy, 10, height - boxH - 10);

  fill(20, 20, 32, 235);
  stroke(a.col);                               // border in the category colour
  strokeWeight(1.5);
  rect(cx, cy, boxW, boxH, 8);

  noStroke();
  for (int i = 0; i < lines.length; i++) {
    fill(i == 0 ? a.col : 255);                // app name in its category colour
    text(lines[i], cx + 15, cy + 12 + (i + 1) * lineH - 6);
  }
}

void drawText() {
  fill(255);
  textAlign(CENTER);
  textSize(28);
  text(items.size() + " OBSERVATIONS OF MY PHONE USE", width / 2, 50);
  textSize(15);
  fill(200);
  text("one spiral, one record per mark, earliest at the centre", width / 2, 76);
  text("hover over a mark to explore", width / 2, 98);

  // legend
  textAlign(LEFT);
  textSize(14);
  for (int i = 0; i < categories.length; i++) {
    fill(catColours[i]);
    noStroke();
    ellipse(40, 50 + i * 24, 12, 12);
    fill(255);
    text(categories[i], 58, 55 + i * 24);
  }

  // key
  textAlign(RIGHT);
  fill(255);
  text("Dot size = time on app", width - 30, 55);
  text("Ring size = phone pick-ups", width - 30, 79);
  text("Ring thickness = notifications", width - 30, 103);
  text("Colour = app category", width - 30, 127);
}
