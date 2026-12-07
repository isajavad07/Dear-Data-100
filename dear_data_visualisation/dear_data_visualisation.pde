// PHONE HABITS - a Dear Data style sketch
// Each row of phoneUsage.csv becomes one AppUsage object.

Table table;
ArrayList<AppUsage> items = new ArrayList<AppUsage>();

String[] categories = {"Social media", "Messaging", "Gaming", "Entertainment",
                       "Music", "Education", "Productivity"};
color[] catColours;

void setup() {
  fullScreen();
  smooth(8);
  noLoop();

  catColours = new color[] {
    color(255, 46, 147),   // Social media - pink
    color(0, 229, 255),    // Messaging - cyan
    color(61, 255, 107),   // Gaming - green
    color(255, 138, 0),    // Entertainment - orange
    color(157, 77, 255),   // Music - purple
    color(230, 255, 0),    // Education - yellow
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
    String app = clean(row.getString(2));
    float mins = toMinutes(row.getString(3));
    int cat = categoryNumber(clean(row.getString(4)));
    int notif = int(clean(row.getString(5)));
    int pick = int(clean(row.getString(6)));

    items.add(new AppUsage(app, mins, cat, notif, pick, i, total));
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

  // 1. thin lines joining each day to the next
  for (int i = 0; i < items.size() - 1; i++) {
    items.get(i).connectTo(items.get(i + 1));
  }
  // 2. rings, 3. dots (drawn after so they sit on top)
  for (AppUsage a : items) a.displayRing();
  for (AppUsage a : items) a.displayDot();

  drawText();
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

void drawText() {
  fill(255);
  textAlign(CENTER);
  textSize(28);
  text(items.size() + " OBSERVATIONS OF MY PHONE USE", width / 2, 50);
  textSize(15);
  fill(200);
  text("one spiral, one record per mark, earliest at the centre", width / 2, 76);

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

// ============================================================
// THE CLASS: one object = one observation
// ============================================================
class AppUsage {
  String app;
  float minutes;
  int category, notifications, pickups;
  float x, y;                    // position on the spiral
  float dotSize, ringSize, ringThickness;
  color col;

  AppUsage(String app_, float mins_, int cat_, int notif_, int pick_, int index, int total) {
    app = app_;
    minutes = mins_;
    category = cat_;
    notifications = notif_;
    pickups = pick_;
    col = catColours[category];

    // spiral position: first record in the centre, last on the outside
    float t = sqrt(index / float(total - 1));
    float angle = t * TWO_PI * 5.5;
    float radius = lerp(70, 390, t);
    x = width / 2 + cos(angle) * radius;
    y = height / 2 + 30 + sin(angle) * radius;
  }

  // turn the raw data into sizes
  void setSizes(float maxMins, float maxNotif, float maxPick) {
    dotSize = map(sqrt(minutes), 0, sqrt(maxMins), 5, 22);
    ringSize = map(pickups, 0, maxPick, 25, 62);
    ringThickness = map(notifications, 0, maxNotif, 0.8, 7);
  }

  void connectTo(AppUsage other) {
    stroke(col, 90);
    strokeWeight(1);
    line(x, y, other.x, other.y);
  }

  void displayRing() {
    noFill();
    stroke(col, 200);
    strokeWeight(ringThickness);
    ellipse(x, y, ringSize, ringSize);
  }

  void displayDot() {
    noStroke();
    fill(col, 50);                          // soft glow
    ellipse(x, y, dotSize * 1.9, dotSize * 1.9);
    fill(col);
    ellipse(x, y, dotSize, dotSize);
  }
}
