// one object = one observation
// each observation taken from phoneUsage.csv

class AppUsage {
  String app, date, durationText;
  float minutes;
  int category, notifications, pickups;
  float x, y;                    // position on the spiral
  float dotSize, ringSize, ringThickness;
  color col;

  AppUsage(String date_, String app_, String durText_, float mins_, int cat_,
    int notif_, int pick_, int index, int total) {
    date = date_;
    app = app_;
    durationText = durText_;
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

  // is the mouse inside this item's ring?
  boolean isOver() {
    return dist(mouseX, mouseY, x, y) < ringSize / 2;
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

  // white outline to show which item the mouse is on
  void displayHighlight() {
    noFill();
    stroke(255);
    strokeWeight(2);
    ellipse(x, y, ringSize + 10, ringSize + 10);
  }
}
