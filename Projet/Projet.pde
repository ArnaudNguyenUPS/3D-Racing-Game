//Les variables
ArrayList<PVector> pointsBezier = new ArrayList<PVector>();
ArrayList<PVector> pointsRoute = new ArrayList<PVector>();

PVector voitureJoueur = new PVector(8, -0.45, 0);
PVector voitureEnemy1 = new PVector(8, -0.15, 0);
PVector voitureEnemy2 = new PVector(8, 0.15, 0);
PVector voitureEnemy3 = new PVector(8, 0.45, 0);

float vitesseJoueur = 0.00;

float vitesseEnemy1 = 0.32;
float vitesseEnemy2 = 0.34;
float vitesseEnemy3 = 0.36;

float acceleration = 0.0022;
float frein = 0.0040;
float frottement = 0.0010;
float vitesseLaterale = 0.018;

boolean toucheHaut, toucheBas, toucheGauche, toucheDroite;

float demiLargeurRoute = 85;
float largeurBordure = 10;
float yRoute = 180;
float ySol = 900;

int nbPointsParBezier = 200;

int modeCamera = 0;

PGraphics vueCiel;
int vueCielW = 260;
int vueCielH = 180;

float boutonW = 190;
float boutonH = 34;
float boutonX;
float boutonY;
float boutonNuitW = 190;
float boutonNuitH = 34;
float boutonNuitX;
float boutonNuitY;

PImage imageCube;
PImage texHaut, texGauche, texFace, texDroite, texFond, texBas;

PShape modeleVoiture;
boolean voitureChargee = false;

PImage textureRoute;
PShader shaderBrouillard;

boolean modeNuit = false;
boolean modeBrouillard = true;

PImage texFaceNuit, texFondNuit, texGaucheNuit, texDroiteNuit, texHautNuit, texBasNuit;
PImage textureRouteNuit;

float distanceBrouillard = 9000;

int tempsDebutCompte;
int tempsDebutCourse;
boolean courseCommencee = false;
boolean courseFinie = false;
float tempsFinal = 0;
int toursFaits = 0;
float anciennePositionParam = 0;
int positionJoueur = 1;
String messageFinCourse = "";


void setup() {
  fullScreen(P3D);
  smooth(8);
  noStroke();
  textureMode(NORMAL);

  vueCiel = createGraphics(vueCielW, vueCielH, P3D);

  boutonX = width - boutonW - 20;
  boutonY = height - boutonH - 110;
  boutonNuitX = width - boutonNuitW - 20;
  boutonNuitY = boutonY - 46;

  imageCube = loadImage("cube.jpeg");
  if (imageCube == null) {
    println("impossible de charger cube.jpeg");
    exit();
  }

  int faceW = imageCube.width / 4;
  int faceH = imageCube.height / 3;

  texHaut = imageCube.get(faceW, 0, faceW, faceH);
  texGauche = imageCube.get(0, faceH, faceW, faceH);
  texFace = imageCube.get(faceW, faceH, faceW, faceH);
  texDroite = imageCube.get(faceW * 2, faceH, faceW, faceH);
  texFond = imageCube.get(faceW * 3, faceH, faceW, faceH);
  texBas = imageCube.get(faceW, faceH * 2, faceW, faceH);

  modeleVoiture = loadShape("Car.obj");
  if (modeleVoiture != null) {
    voitureChargee = true;
    modeleVoiture.disableStyle();
  } else {
    println("impossible de charger Car.obj");
  }

  textureRoute = creerTextureRoute(256, 256);
  textureRouteNuit = assombrirImage(textureRoute, 0.55);
  texFaceNuit = assombrirImage(texFace, 0.45);
  texFondNuit = assombrirImage(texFond, 0.45);
  texGaucheNuit = assombrirImage(texGauche, 0.45);
  texDroiteNuit = assombrirImage(texDroite, 0.45);
  texHautNuit = assombrirImage(texHaut, 0.35);
  texBasNuit = assombrirImage(texBas, 0.30);

  creerPointsBezier();
  construireRouteBezier();

  tempsDebutCompte = millis();
  anciennePositionParam = voitureJoueur.x;

  shaderBrouillard = loadShader("monFragmentShader.glsl");
}

void draw() {
  boutonX = width - boutonW - 20;
  boutonY = height - boutonH - 110;
  boutonNuitX = width - boutonNuitW - 20;
  boutonNuitY = boutonY - 46;

  mettreAJourCourse();
  calculerClassement();

  if (courseCommencee && !courseFinie) {
    gererControles();
    voitureJoueur.x += vitesseJoueur;
    voitureEnemy1.x += vitesseEnemy1;
    voitureEnemy2.x += vitesseEnemy2;
    voitureEnemy3.x += vitesseEnemy3;

    remettreDansBoucle(voitureJoueur);
    remettreDansBoucle(voitureEnemy1);
    remettreDansBoucle(voitureEnemy2);
    remettreDansBoucle(voitureEnemy3);

    gererCollisions();
    verifierPassageLigne();
  }

  PVector posJoueur = getPositionRoute(voitureJoueur.x, voitureJoueur.y);
  PVector devantJoueur = getPositionRoute(voitureJoueur.x + 14.0, voitureJoueur.y);
  PVector directionJoueur = PVector.sub(devantJoueur, posJoueur);
  directionJoueur.normalize();

  if (modeNuit) background(18, 22, 35);
  else background(135, 170, 220);

  perspective(PI / 3.0, float(width) / float(height), 1, 120000);

  placerCameraPrincipale(posJoueur, directionJoueur);
  dessinerSkybox(g, posJoueur, 30000);

  if (modeBrouillard || modeNuit) {
    shaderBrouillard.set("modeNuit", modeNuit ? 1.0 : 0.0);

  if (modeNuit) {
    shaderBrouillard.set("fogNear", 250.0);
    shaderBrouillard.set("fogFar", 1400.0);
    shaderBrouillard.set("fogAmount", 1.0);
  } else {
    shaderBrouillard.set("fogNear", 500.0);
    shaderBrouillard.set("fogFar", 2200.0);
    shaderBrouillard.set("fogAmount", 0.65);
  }

    shader(shaderBrouillard);
  } else {
    resetShader();
  }

  dessinerScene(g, posJoueur, devantJoueur, true);

  resetShader();

  dessinerVueDuCiel();
  dessinerHUD2D();
}

//COURSE
void mettreAJourCourse() {
  if (!courseCommencee) {
    float t = (millis() - tempsDebutCompte) / 1000.0;
    if (t >= 3.0) {
      courseCommencee = true;
      tempsDebutCourse = millis();
      vitesseJoueur = 0.10;
    }
  }

  if (courseFinie) vitesseJoueur = 0;
}

void verifierPassageLigne() {
  int n = pointsRoute.size();

  if (anciennePositionParam > n - 25 && voitureJoueur.x < 25) {
    toursFaits++;

    if (toursFaits >= 2) {
      courseFinie = true;
      tempsFinal = (millis() - tempsDebutCourse) / 1000.0;
      vitesseJoueur = 0;

      calculerClassement();

      if (positionJoueur == 1) messageFinCourse = "Vous avez fini premier !";
      else if (positionJoueur == 2) messageFinCourse = "Vous avez fini deuxieme !";
      else if (positionJoueur == 3) messageFinCourse = "Vous avez fini troisieme !";
      else messageFinCourse = "Vous avez fini quatrieme !";
    }
  }

  anciennePositionParam = voitureJoueur.x;
}

//COLLISIONS
void gererCollisions() {
  collisionAvecVoiture(voitureEnemy1);
  collisionAvecVoiture(voitureEnemy2);
  collisionAvecVoiture(voitureEnemy3);
}

void collisionAvecVoiture(PVector voitureEnemy) {
  PVector posJoueurMonde = getPositionRoute(voitureJoueur.x, voitureJoueur.y);
  PVector posEnemyMonde = getPositionRoute(voitureEnemy.x, voitureEnemy.y);
  float distanceMonde = PVector.dist(posJoueurMonde, posEnemyMonde);

  if (distanceMonde < 45) {
    vitesseJoueur *= 0.96;
    if (vitesseJoueur < 0.03) vitesseJoueur = 0.03;

    if (voitureJoueur.y < voitureEnemy.y) voitureJoueur.y -= 0.012;
    else voitureJoueur.y += 0.012;

    voitureJoueur.y = constrain(voitureJoueur.y, -1, 1); // permet que la voiture ne sorte pas de la route
  }
}

//CAMERA
void placerCameraPrincipale(PVector pos, PVector dir) {
  PVector haut = new PVector(0, 1, 0);

  if (modeCamera == 0) {
    PVector cam = PVector.add(pos, PVector.mult(dir, -2));
    cam.y += yRoute - 10;

    PVector cible = PVector.add(pos, PVector.mult(dir, 170));
    cible.y += yRoute - 2;

    camera(cam.x, cam.y, cam.z, cible.x, cible.y, cible.z, haut.x, haut.y, haut.z);
  } else {
    PVector cam = PVector.add(pos, PVector.mult(dir, 10));
    cam.y += yRoute - 10;

    PVector cible = PVector.add(pos, PVector.mult(dir, 180));
    cible.y += yRoute - 2;

    camera(cam.x, cam.y, cam.z, cible.x, cible.y, cible.z, haut.x, haut.y, haut.z);
  }
}

//CONTROLES
void gererControles() {
  if (toucheHaut) vitesseJoueur += acceleration;
  if (toucheBas) vitesseJoueur -= frein;

  if (!toucheHaut && !toucheBas) {
    if (vitesseJoueur > 0) vitesseJoueur -= frottement;
    if (vitesseJoueur < 0) vitesseJoueur = 0;
  }

  if (toucheGauche) voitureJoueur.y -= vitesseLaterale;
  if (toucheDroite) voitureJoueur.y += vitesseLaterale;

  vitesseJoueur = constrain(vitesseJoueur, 0.0, 0.42);
  voitureJoueur.y = constrain(voitureJoueur.y, -1, 1);
}

void keyPressed() {
  if (keyCode == UP || key == 'w' || key == 'W') toucheHaut = true;
  if (keyCode == DOWN || key == 's' || key == 'S') toucheBas = true;
  if (keyCode == LEFT) toucheGauche = true;
  if (keyCode == RIGHT) toucheDroite = true;

  if (key == 'c' || key == 'C') modeCamera = (modeCamera + 1) % 2;
  if (key == 'n' || key == 'N') modeNuit = !modeNuit;
  if (key == 'b' || key == 'B') modeBrouillard = !modeBrouillard;
}

void keyReleased() {
  if (keyCode == UP || key == 'w' || key == 'W') toucheHaut = false;
  if (keyCode == DOWN || key == 's' || key == 'S') toucheBas = false;
  if (keyCode == LEFT) toucheGauche = false;
  if (keyCode == RIGHT) toucheDroite = false;
}

void mousePressed() {
  if (mouseX >= boutonX && mouseX <= boutonX + boutonW && mouseY >= boutonY && mouseY <= boutonY + boutonH) {
    modeCamera = (modeCamera + 1) % 2;
  }
  if (mouseX >= boutonNuitX && mouseX <= boutonNuitX + boutonNuitW && mouseY >= boutonNuitY && mouseY <= boutonNuitY + boutonNuitH) {
    modeNuit = !modeNuit;
  }
}

//CIRCUIT
void creerPointsBezier() {
  pointsBezier.clear(); // pour éviter tout pbs

  pointsBezier.add(new PVector(-6500, 500, 0));
  pointsBezier.add(new PVector(-6500, 620, -3200));
  pointsBezier.add(new PVector(-3200, 740, -6500));
  pointsBezier.add(new PVector(0, 820, -6500));

  pointsBezier.add(new PVector(3200, 900, -6500));
  pointsBezier.add(new PVector(6500, 980, -3200));
  pointsBezier.add(new PVector(6500, 920, -200));

  pointsBezier.add(new PVector(6500, 860, 1200));
  pointsBezier.add(new PVector(5600, 760, 2200));
  pointsBezier.add(new PVector(4300, 720, 2500));

  pointsBezier.add(new PVector(3200, 720, 2700));
  pointsBezier.add(new PVector(2500, 660, 2300));
  pointsBezier.add(new PVector(1800, 1400, 1600));

  pointsBezier.add(new PVector(900, 1300, 900));
  pointsBezier.add(new PVector(200, 1150, 200));
  pointsBezier.add(new PVector(-400, 1020, -700));

  pointsBezier.add(new PVector(-900, 930, -1500));
  pointsBezier.add(new PVector(-300, 800, -2500));
  pointsBezier.add(new PVector(900, 680, -2400));

  pointsBezier.add(new PVector(2200, 620, -2200));
  pointsBezier.add(new PVector(3600, 620, -1200));
  pointsBezier.add(new PVector(4300, 580, 200));

  pointsBezier.add(new PVector(4700, 540, 1600));
  pointsBezier.add(new PVector(4200, 460, 3200));
  pointsBezier.add(new PVector(2200, 380, 4700));

  pointsBezier.add(new PVector(0, 280, 6200));
  pointsBezier.add(new PVector(-3200, 240, 6500));
  pointsBezier.add(new PVector(-5200, 320, 5200));

  pointsBezier.add(new PVector(-6500, 420, 3200));
  pointsBezier.add(new PVector(-7000, 480, 1200));
  pointsBezier.add(new PVector(-6500, 500, 0));
}

void construireRouteBezier() {
  pointsRoute.clear(); // pour éviter tout pbs

  for (int i = 0; i <= pointsBezier.size() - 4; i += 3) {
    PVector p0 = pointsBezier.get(i);
    PVector p1 = pointsBezier.get(i + 1);
    PVector p2 = pointsBezier.get(i + 2);
    PVector p3 = pointsBezier.get(i + 3);

    for (int j = 0; j < nbPointsParBezier; j++) {
      float t = j / float(nbPointsParBezier);
      float x = bezierPoint(p0.x, p1.x, p2.x, p3.x, t);
      float y = bezierPoint(p0.y, p1.y, p2.y, p3.y, t)*0.5;
      float z = bezierPoint(p0.z, p1.z, p2.z, p3.z, t);
      pointsRoute.add(new PVector(x, y, z));
    }
  }
}

void dessinerLigneDepart(PGraphics pg) {
  int n = pointsRoute.size();
  if (n < 2) return; // test

  int idx = 8;
  int next = (idx + 1) % n;
  int prev = (idx - 1 + n) % n;
  PVector p = pointsRoute.get(idx);
  PVector tangente = PVector.sub(pointsRoute.get(next), pointsRoute.get(prev));
  tangente.normalize();

  PVector normale = new PVector(-tangente.z, 0, tangente.x);
  normale.normalize();

  float demiLargeur = demiLargeurRoute - 6;
  float largeurBande = 10;
  int nbBandes = 10;

  for (int i = 0; i < nbBandes; i++) {
    float a = map(i, 0, nbBandes, -demiLargeur, demiLargeur);
    float b = map(i + 1, 0, nbBandes, -demiLargeur, demiLargeur);

    PVector p1 = PVector.add(p, PVector.mult(normale, a));
    PVector p2 = PVector.add(p, PVector.mult(normale, b));
    PVector av = PVector.mult(tangente, largeurBande * 0.5);

    PVector A = PVector.sub(p1, av);
    PVector B = PVector.sub(p2, av);
    PVector C = PVector.add(p2, av);
    PVector D = PVector.add(p1, av);

    if (i % 2 == 0) pg.fill(255);
    else pg.fill(30);

    pg.beginShape(QUADS);
    pg.vertex(A.x, yRoute + p.y + 1.2, A.z);
    pg.vertex(B.x, yRoute + p.y + 1.2, B.z);
    pg.vertex(C.x, yRoute + p.y + 1.2, C.z);
    pg.vertex(D.x, yRoute + p.y + 1.2, D.z);
    pg.endShape();
  }
}

//POSITION SUR LA ROUTE
void remettreDansBoucle(PVector p) {
  int n = pointsRoute.size();
  while (p.x < 0) p.x += n;
  while (p.x >= n) p.x -= n;
}

PVector getPositionRoute(float t, float file) {
  int n = pointsRoute.size();

  while (t < 0) t += n;
  while (t >= n) t -= n;

  int i = floor(t);
  float localT = t - i;

  PVector p1 = pointsRoute.get(i);
  PVector p2 = pointsRoute.get((i + 1) % n);

  PVector centre = PVector.lerp(p1, p2, localT);

  PVector dir = PVector.sub(p2, p1);
  dir.normalize();

  PVector normale = new PVector(-dir.z, 0, dir.x);
  normale.normalize();

  float decalageMax = demiLargeurRoute - 16;
  PVector decalage = PVector.mult(normale, file * decalageMax);

  return PVector.add(centre, decalage);
}

//MINI MAP
void dessinerVueDuCiel() {
  vueCiel.beginDraw();
  vueCiel.background(170, 195, 120);

  float minX = 999999;
  float maxX = -999999;
  float minZ = 999999;
  float maxZ = -999999;

  for (PVector p : pointsRoute) {
    minX = min(minX, p.x);
    maxX = max(maxX, p.x);
    minZ = min(minZ, p.z);
    maxZ = max(maxZ, p.z);
  }

  float marge = 16;
  float echelleX = (vueCiel.width - 2 * marge) / (maxX - minX);
  float echelleZ = (vueCiel.height - 2 * marge) / (maxZ - minZ);
  float echelle = min(echelleX, echelleZ);

  float largeurUtilisee = (maxX - minX) * echelle;
  float hauteurUtilisee = (maxZ - minZ) * echelle;

  float decalX = (vueCiel.width - largeurUtilisee) * 0.5;
  float decalY = (vueCiel.height - hauteurUtilisee) * 0.5;

  vueCiel.noFill();
  vueCiel.stroke(40);
  vueCiel.strokeWeight(13);
  vueCiel.beginShape();
  for (PVector p : pointsRoute) {
    float x = vueCiel.width - (decalX + (p.x - minX) * echelle);
    float y = vueCiel.height - (decalY + (p.z - minZ) * echelle);
    vueCiel.vertex(x, y);
  }
  vueCiel.endShape(CLOSE);

  vueCiel.noFill();
  vueCiel.stroke(245);
  vueCiel.strokeWeight(2);
  vueCiel.beginShape();
  for (PVector p : pointsRoute) {
    float x = vueCiel.width - (decalX + (p.x - minX) * echelle);
    float y = vueCiel.height - (decalY + (p.z - minZ) * echelle);
    vueCiel.vertex(x, y);
  }
  vueCiel.endShape(CLOSE);

  dessinerPointMiniMap(vueCiel, voitureJoueur, minX, minZ, echelle, decalX, decalY, color(255, 80, 80));
  dessinerPointMiniMap(vueCiel, voitureEnemy1, minX, minZ, echelle, decalX, decalY, color(60, 140, 255));
  dessinerPointMiniMap(vueCiel, voitureEnemy2, minX, minZ, echelle, decalX, decalY, color(255, 220, 50));
  dessinerPointMiniMap(vueCiel, voitureEnemy3, minX, minZ, echelle, decalX, decalY, color(80, 255, 120));

  vueCiel.endDraw();
}

void dessinerPointMiniMap(PGraphics pg, PVector voiture, float minX, float minZ, float echelle, float decalX, float decalY, int c) {
  PVector p = getPositionRoute(voiture.x, voiture.y);
  float x = pg.width - (decalX + (p.x - minX) * echelle);
  float y = pg.height - (decalY + (p.z - minZ) * echelle);

  pg.noStroke();
  pg.fill(c);
  pg.ellipse(x, y, 12, 12);

  pg.noFill();
  pg.stroke(255);
  pg.strokeWeight(2);
  pg.ellipse(x, y, 18, 18);
}

//SCENE 3D
void dessinerScene(PGraphics pg, PVector posVoitureJoueur, PVector devantVoitureJoueur, boolean afficherJoueur) {
  if (modeNuit) {
    pg.ambientLight(55, 55, 70);
    ajouterPhares(pg, posVoitureJoueur, devantVoitureJoueur, 255, 245, 210);
    ajouterPharesDepuisVoiture(pg, voitureEnemy1, color(170, 190, 255));
    ajouterPharesDepuisVoiture(pg, voitureEnemy2, color(255, 230, 170));
    ajouterPharesDepuisVoiture(pg, voitureEnemy3, color(170, 255, 170));
  } else {
    pg.ambientLight(110, 110, 110);
    pg.directionalLight(255, 255, 255, -0.3, 0.8, -0.4);
  }

  dessinerSol(pg);
  dessinerRoute(pg);
  dessinerLigneDepart(pg);

  if (voitureChargee) { // pour éviter bugs
    if (afficherJoueur && posVoitureJoueur != null && devantVoitureJoueur != null) {
      dessinerVoitureOBJ(pg, posVoitureJoueur, devantVoitureJoueur, color(220, 40, 40));
    }

    dessinerEnemy(pg, voitureEnemy1, color(40, 120, 255));
    dessinerEnemy(pg, voitureEnemy2, color(255, 210, 40));
    dessinerEnemy(pg, voitureEnemy3, color(40, 220, 90));
  }
}

void dessinerEnemy(PGraphics pg, PVector voiture, int c) {
  PVector pos = getPositionRoute(voiture.x, voiture.y);
  PVector devant = getPositionRoute(voiture.x + 8.0, voiture.y);
  dessinerVoitureOBJ(pg, pos, devant, c);
}

void dessinerSol(PGraphics pg) {
  PVector centre = getPositionRoute(voitureJoueur.x, voitureJoueur.y);

  pg.pushMatrix();
  pg.translate(centre.x, ySol, centre.z);

  if (modeNuit) pg.fill(55, 70, 55);
  else pg.fill(120, 150, 85);

  pg.beginShape(QUADS);
  pg.vertex(-40000, 0, -40000);
  pg.vertex(40000, 0, -40000);
  pg.vertex(40000, 0, 40000);
  pg.vertex(-40000, 0, 40000);
  pg.endShape();

  pg.popMatrix();
}

void dessinerRoute(PGraphics pg) {
  int n = pointsRoute.size();
  if (n < 2) return; // test

  pg.beginShape(QUAD_STRIP);
  pg.texture(modeNuit ? textureRouteNuit : textureRoute);

  float longueur = 0;

  for (int i = 0; i <= n; i++) {
    int idx = i % n;
    int next = (idx + 1) % n;
    int prev = (idx - 1 + n) % n;

    PVector p = pointsRoute.get(idx);
    PVector tangente = PVector.sub(pointsRoute.get(next), pointsRoute.get(prev));
    tangente.normalize();

    PVector normale = new PVector(-tangente.z, 0, tangente.x);
    normale.normalize();

    PVector gauche = PVector.add(p, PVector.mult(normale, demiLargeurRoute));
    PVector droite = PVector.sub(p, PVector.mult(normale, demiLargeurRoute));

    if (i > 0) {
      int ancien = (idx - 1 + n) % n;
      longueur += PVector.dist(pointsRoute.get(ancien), p);
    }

    float v = longueur / 130.0;
    pg.vertex(gauche.x, yRoute + gauche.y, gauche.z, 0, v);
    pg.vertex(droite.x, yRoute + droite.y, droite.z, 1, v);
  }
  pg.endShape();

  pg.fill(245);
  pg.beginShape(QUAD_STRIP);
  for (int i = 0; i <= n; i++) {
    int idx = i % n;
    int next = (idx + 1) % n;
    int prev = (idx - 1 + n) % n;

    PVector p = pointsRoute.get(idx);
    PVector tangente = PVector.sub(pointsRoute.get(next), pointsRoute.get(prev));
    tangente.normalize();

    PVector normale = new PVector(-tangente.z, 0, tangente.x);
    normale.normalize();

    PVector a = PVector.add(p, PVector.mult(normale, demiLargeurRoute - 2));
    PVector b = PVector.add(p, PVector.mult(normale, demiLargeurRoute + 2));

    pg.vertex(a.x, yRoute + a.y + 0.5, a.z);
    pg.vertex(b.x, yRoute + b.y + 0.5, b.z);
  }
  pg.endShape();

  pg.fill(245);
  pg.beginShape(QUAD_STRIP);
  for (int i = 0; i <= n; i++) {
    int idx = i % n;
    int next = (idx + 1) % n;
    int prev = (idx - 1 + n) % n;

    PVector p = pointsRoute.get(idx);
    PVector tangente = PVector.sub(pointsRoute.get(next), pointsRoute.get(prev));
    tangente.normalize();

    PVector normale = new PVector(-tangente.z, 0, tangente.x);
    normale.normalize();

    PVector a = PVector.sub(p, PVector.mult(normale, demiLargeurRoute + 2));
    PVector b = PVector.sub(p, PVector.mult(normale, demiLargeurRoute - 2));

    pg.vertex(a.x, yRoute + a.y + 0.5, a.z);
    pg.vertex(b.x, yRoute + b.y + 0.5, b.z);
  }
  pg.endShape();

  for (int i = 0; i < n; i++) {
    int next = (i + 1) % n;

    PVector p1 = pointsRoute.get(i);
    PVector p2 = pointsRoute.get(next);

    PVector t1 = PVector.sub(pointsRoute.get((i + 1) % n), pointsRoute.get((i - 1 + n) % n));
    t1.normalize();
    PVector n1 = new PVector(-t1.z, 0, t1.x);
    n1.normalize();

    PVector t2 = PVector.sub(pointsRoute.get((next + 1) % n), pointsRoute.get((next - 1 + n) % n));
    t2.normalize();
    PVector n2 = new PVector(-t2.z, 0, t2.x);
    n2.normalize();

    if (i % 2 == 0) pg.fill(220, 40, 40);
    else pg.fill(255);

    PVector a = PVector.add(p1, PVector.mult(n1, demiLargeurRoute + 2));
    PVector b = PVector.add(p1, PVector.mult(n1, demiLargeurRoute + largeurBordure));
    PVector c = PVector.add(p2, PVector.mult(n2, demiLargeurRoute + largeurBordure));
    PVector d = PVector.add(p2, PVector.mult(n2, demiLargeurRoute + 2));

    pg.beginShape(QUADS);
    pg.vertex(a.x, yRoute + a.y + 0.8, a.z);
    pg.vertex(b.x, yRoute + b.y + 0.8, b.z);
    pg.vertex(c.x, yRoute + c.y + 0.8, c.z);
    pg.vertex(d.x, yRoute + d.y + 0.8, d.z);
    pg.endShape();

    a = PVector.sub(p1, PVector.mult(n1, demiLargeurRoute + largeurBordure));
    b = PVector.sub(p1, PVector.mult(n1, demiLargeurRoute + 2));
    c = PVector.sub(p2, PVector.mult(n2, demiLargeurRoute + 2));
    d = PVector.sub(p2, PVector.mult(n2, demiLargeurRoute + largeurBordure));

    pg.beginShape(QUADS);
    pg.vertex(a.x, yRoute + a.y + 0.8, a.z);
    pg.vertex(b.x, yRoute + b.y + 0.8, b.z);
    pg.vertex(c.x, yRoute + c.y + 0.8, c.z);
    pg.vertex(d.x, yRoute + d.y + 0.8, d.z);
    pg.endShape();
  }

  PVector posJoueurMonde = getPositionRoute(voitureJoueur.x, voitureJoueur.y);

  pg.noStroke();
  pg.fill(245);

  for (int i = 0; i < n; i += 18) {
    int idx1 = i % n;
    int idx2 = (i + 8) % n;
    int prev1 = (idx1 - 1 + n) % n;
    int next1 = (idx1 + 1) % n;
    int prev2 = (idx2 - 1 + n) % n;
    int next2 = (idx2 + 1) % n;

    PVector p1 = pointsRoute.get(idx1);
    PVector p2 = pointsRoute.get(idx2);

    float yMoy = (p1.y + p2.y) * 0.5;
    if (abs(yMoy - posJoueurMonde.y) > 120) continue;

    PVector t1 = PVector.sub(pointsRoute.get(next1), pointsRoute.get(prev1));
    t1.normalize();
    PVector n1 = new PVector(-t1.z, 0, t1.x);
    n1.normalize();

    PVector t2 = PVector.sub(pointsRoute.get(next2), pointsRoute.get(prev2));
    t2.normalize();
    PVector n2 = new PVector(-t2.z, 0, t2.x);
    n2.normalize();

    float demiLargeurTrait = 4.0;

    PVector a = PVector.add(p1, PVector.mult(n1, demiLargeurTrait));
    PVector b = PVector.sub(p1, PVector.mult(n1, demiLargeurTrait));
    PVector c = PVector.add(p2, PVector.mult(n2, demiLargeurTrait));
    PVector d = PVector.sub(p2, PVector.mult(n2, demiLargeurTrait));

    pg.beginShape(QUADS);
    pg.vertex(a.x, yRoute + a.y + 0.6, a.z);
    pg.vertex(b.x, yRoute + b.y + 0.6, b.z);
    pg.vertex(d.x, yRoute + d.y + 0.6, d.z);
    pg.vertex(c.x, yRoute + c.y + 0.6, c.z);
    pg.endShape();
  }
}

//VOITURES OBJ
void dessinerVoitureOBJ(PGraphics pg, PVector pos, PVector devant, int couleurVoiture) {
  if (!voitureChargee) return;

  PVector dir = PVector.sub(devant, pos);
  dir.normalize();

  float angle = atan2(dir.x, dir.z) + HALF_PI;

  pg.pushMatrix();
  pg.translate(pos.x, yRoute + pos.y, pos.z);
  pg.rotateY(angle + PI);
  pg.rotateZ(HALF_PI);
  pg.rotateX(HALF_PI);
  pg.rotateZ(HALF_PI);
  pg.fill(couleurVoiture);
  pg.noStroke();
  pg.scale(6.0);
  pg.shape(modeleVoiture);
  pg.popMatrix();
}

void ajouterPharesDepuisVoiture(PGraphics pg, PVector voiture, int c) {
  PVector pos = getPositionRoute(voiture.x, voiture.y);
  PVector devant = getPositionRoute(voiture.x + 10.0, voiture.y);
  ajouterPhares(pg, pos, devant, int(red(c)), int(green(c)), int(blue(c)));
}

void ajouterPhares(PGraphics pg, PVector pos, PVector devant, int r, int g, int b) {
  if (pos == null || devant == null) return;

  PVector dir = PVector.sub(devant, pos);
  dir.normalize();

  PVector source = pos.copy();
  source.add(PVector.mult(dir, 30));
  source.y += yRoute + 14;

  PVector directionSpot = new PVector(dir.x, -0.16, dir.z);
  directionSpot.normalize();

  pg.spotLight(r, g, b, source.x, source.y, source.z, directionSpot.x, directionSpot.y, directionSpot.z, PI / 5.0, 8);
}

//HUD
void dessinerHUD2D() {
  hint(DISABLE_DEPTH_TEST);
  hint(DISABLE_DEPTH_MASK);

  camera();
  ortho();
  noLights();

  image(vueCiel, 20, 20);

  noFill();
  stroke(255);
  strokeWeight(2);
  rect(20, 20, vueCielW, vueCielH);

  noStroke();
  fill(0, 140);
  rect(20, 20, vueCielW, 24);

  fill(255);
  textSize(14);
  text("Vue du ciel", 30, 37);

  float panneauW = 520;
  float panneauH = 78;
  float panneauX = width - panneauW - 20;
  float panneauY = height - panneauH - 20;

  noStroke();
  fill(0, 120);
  rect(panneauX, panneauY, panneauW, panneauH);

  fill(255);
  textSize(14);
  text("Vitesse : " + nf(vitesseJoueur, 1, 2), panneauX + 12, panneauY + 26);
  text("File : " + nf(voitureJoueur.y, 1, 2), panneauX + 140, panneauY + 26);
  text("Camera : " + (modeCamera == 0 ? "cockpit" : "capot"), panneauX + 260, panneauY + 26);
  text("Position : " + positionJoueur + " / 4", panneauX + 12, panneauY + 70);
  text("Mode : " + (modeNuit ? "nuit" : "jour"), panneauX + 160, panneauY + 70);

  if (!courseCommencee) {
    float t = 3.0 - (millis() - tempsDebutCompte) / 1000.0;
    String msg = "";
    if (t > 2.0) msg = "Top depart dans : 3";
    else if (t > 1.0) msg = "Top depart dans : 2";
    else if (t > 0.0) msg = "Top depart dans : 1";
    else msg = "TOP !";
    text(msg, panneauX + 12, panneauY + 52);
  } else if (!courseFinie) {
    float tempsCourse = (millis() - tempsDebutCourse) / 1000.0;
    text("Tour : " + (toursFaits + 1) + " / 2", panneauX + 12, panneauY + 52);
    text("Chrono : " + nf(tempsCourse, 1, 2) + " s", panneauX + 140, panneauY + 52);
  } else {
    text(messageFinCourse, panneauX + 12, panneauY + 52);
    text("Temps final : " + nf(tempsFinal, 1, 2) + " s", panneauX + 230, panneauY + 52);
  }

  fill(30, 30, 30, 190);
  noStroke();
  rect(boutonNuitX, boutonNuitY, boutonNuitW, boutonNuitH, 8);

  fill(255);
  textSize(14);
  text(modeNuit ? "Passer en jour [N]" : "Passer en nuit [N]", boutonNuitX + 12, boutonNuitY + 22);
  text("Changer camera [C]", boutonX + 12, boutonY + 22);

  hint(ENABLE_DEPTH_MASK);
  hint(ENABLE_DEPTH_TEST);
}

void dessinerBrouillard2D() {
}

void calculerClassement() {
  float progressionJoueur = toursFaits * pointsRoute.size() + voitureJoueur.x;

  int toursEnemy1 = toursFaits;
  int toursEnemy2 = toursFaits;
  int toursEnemy3 = toursFaits;

  float progressionEnemy1 = toursEnemy1 * pointsRoute.size() + voitureEnemy1.x;
  float progressionEnemy2 = toursEnemy2 * pointsRoute.size() + voitureEnemy2.x;
  float progressionEnemy3 = toursEnemy3 * pointsRoute.size() + voitureEnemy3.x;

  positionJoueur = 1;
  if (progressionEnemy1 > progressionJoueur) positionJoueur++;
  if (progressionEnemy2 > progressionJoueur) positionJoueur++;
  if (progressionEnemy3 > progressionJoueur) positionJoueur++;
}

//SKYBOX
void dessinerSkybox(PGraphics pg, PVector centre, float s) {
  pg.hint(DISABLE_DEPTH_TEST);

  PImage fFace = modeNuit ? texFaceNuit : texFace;
  PImage fFond = modeNuit ? texFondNuit : texFond;
  PImage fGauche = modeNuit ? texGaucheNuit : texGauche;
  PImage fDroite = modeNuit ? texDroiteNuit : texDroite;
  PImage fHaut = modeNuit ? texHautNuit : texHaut;
  PImage fBas = modeNuit ? texBasNuit : texBas;

  pg.pushMatrix();
  pg.translate(centre.x, yRoute + centre.y, centre.z);
  pg.noLights();

  dessinerQuadTex(pg, fFace, -s, -s, s, s, -s, s, s, s, s, -s, s, s);
  dessinerQuadTex(pg, fFond, s, -s, -s, -s, -s, -s, -s, s, -s, s, s, -s);
  dessinerQuadTex(pg, fGauche, -s, -s, -s, -s, -s, s, -s, s, s, -s, s, -s);
  dessinerQuadTex(pg, fDroite, s, -s, s, s, -s, -s, s, s, -s, s, s, s);
  dessinerQuadTex(pg, fHaut, -s, -s, -s, s, -s, -s, s, -s, s, -s, -s, s);
  dessinerQuadTex(pg, fBas, -s, s, s, s, s, s, s, s, -s, -s, s, -s);

  pg.popMatrix();
  pg.hint(ENABLE_DEPTH_TEST);
}

void dessinerQuadTex(PGraphics pg, PImage tex, float x1, float y1, float z1, float x2, float y2, float z2, float x3, float y3, float z3, float x4, float y4, float z4) {
  pg.beginShape(QUADS);
  pg.texture(tex);
  pg.vertex(x1, y1, z1, 0, 0);
  pg.vertex(x2, y2, z2, 1, 0);
  pg.vertex(x3, y3, z3, 1, 1);
  pg.vertex(x4, y4, z4, 0, 1);
  pg.endShape();
}

//TEXTURE ROUTE
PImage creerTextureRoute(int w, int h) {
  PImage img = createImage(w, h, RGB);
  img.loadPixels();

  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      float nx = x / float(w);
      float ny = y / float(h);

      float n1 = noise(nx * 8.0, ny * 22.0);
      float n2 = noise(nx * 24.0 + 100.0, ny * 35.0 + 50.0);

      int gris = int(82 + n1 * 18 + n2 * 10);
      gris = constrain(gris, 70, 115);

      float distCentre = abs(nx - 0.5);
      if (distCentre < 0.18) gris += int(map(distCentre, 0, 0.18, -14, 0));

      gris = constrain(gris, 0, 255);
      img.pixels[x + y * w] = color(gris, gris, gris);
    }
  }

  img.updatePixels();
  return img;
}

PImage assombrirImage(PImage img, float facteur) {
  PImage copie = createImage(img.width, img.height, RGB);
  img.loadPixels();
  copie.loadPixels();

  for (int i = 0; i < img.pixels.length; i++) {
    int c = img.pixels[i];
    float r = red(c) * facteur;
    float g = green(c) * facteur;
    float b = blue(c) * facteur;
    copie.pixels[i] = color(r, g, b);
  }

  copie.updatePixels();
  return copie;
}
