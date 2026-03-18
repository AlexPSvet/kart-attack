Joueur joueur;
PShape env;
PImage envTexture;

boolean forward, backward, left, right; // Movement direction variables

void setup() {
    size(500, 500, P3D);
    joueur = new Joueur();
    envTexture = loadImage("ressources/desert.png");
    drawEnv();
}

void draw() {
    background(255);

    // Joueur et caméra
    joueur.draw();

    // Dessiner l'environnement
    pushMatrix();
    translate(0, -env.getHeight() / 2, 0);
    shape(env);
    popMatrix();
}

void mouseWheel(MouseEvent event) {
    float e = event.getCount();
    joueur.zoom(e);
}

void keyPressed() {
    if (key == 'w') forward = true; // avancer
    if (key == 's') backward = true; // reculer
    if (key == 'a') left = true; // tourner gauche
    if (key == 'd') right = true; // tourner droite
}

void keyReleased() {
    if (key == 'w') forward = false;
    if (key == 's') backward = false;
    if (key == 'a') left = false;
    if (key == 'd') right = false;
}

void drawEnv() {
  float length = 2000;
  env = createShape(GROUP);

  textureMode(NORMAL); // obligatoire pour utiliser u,v de 0 à 1

  int faceWidth  = envTexture.width / 4;
  int faceHeight = envTexture.height / 3;

  // Extraire chaque face
  PImage topImg = envTexture.get(faceWidth, 0, faceWidth, faceHeight);
  PImage bottomImg = envTexture.get(faceWidth, 2*faceHeight, faceWidth, faceHeight);
  PImage leftImg = envTexture.get(0, faceHeight, faceWidth, faceHeight);
  PImage frontImg = envTexture.get(faceWidth, faceHeight, faceWidth, faceHeight);
  PImage rightImg = envTexture.get(2*faceWidth, faceHeight, faceWidth, faceHeight);
  PImage backImg = envTexture.get(3*faceWidth, faceHeight, faceWidth, faceHeight);

  // FACE AVANT
  PShape front = createShape();
  front.setStroke(false);
  front.beginShape(QUADS);
  front.texture(frontImg);
  front.vertex(-length, -length,  length, 0, 0);
  front.vertex( length, -length,  length, 1, 0);
  front.vertex( length,  length,  length, 1, 1);
  front.vertex(-length,  length,  length, 0, 1);
  front.endShape();
  env.addChild(front);

  // FACE ARRIERE
  PShape back = createShape();
  back.setStroke(false);
  back.beginShape(QUADS);
  back.texture(backImg);
  back.vertex( length, -length, -length, 0, 0);
  back.vertex(-length, -length, -length, 1, 0);
  back.vertex(-length,  length, -length, 1, 1);
  back.vertex( length,  length, -length, 0, 1);
  back.endShape();
  env.addChild(back);

  // FACE GAUCHE
  PShape left = createShape();
  left.setStroke(false);
  left.beginShape(QUADS);
  left.texture(leftImg);
  left.vertex(-length, -length, -length, 0, 0);
  left.vertex(-length, -length,  length, 1, 0);
  left.vertex(-length,  length,  length, 1, 1);
  left.vertex(-length,  length, -length, 0, 1);
  left.endShape();
  env.addChild(left);

  // FACE DROITE
  PShape right = createShape();
  right.setStroke(false);
  right.beginShape(QUADS);
  right.texture(rightImg);
  right.vertex(length, -length,  length, 0, 0);
  right.vertex(length, -length, -length, 1, 0);
  right.vertex(length,  length, -length, 1, 1);
  right.vertex(length,  length,  length, 0, 1);
  right.endShape();
  env.addChild(right);

  // FACE HAUT
  PShape top = createShape();
  top.setStroke(false);
  top.beginShape(QUADS);
  top.texture(topImg);
  top.vertex(-length, -length, -length, 0, 0);
  top.vertex( length, -length, -length, 1, 0);
  top.vertex( length, -length,  length, 1, 1);
  top.vertex(-length, -length,  length, 0, 1);
  top.endShape();
  env.addChild(top);

  // FACE BAS
  PShape bottom = createShape();
  bottom.setStroke(false);
  bottom.beginShape(QUADS);
  bottom.texture(bottomImg);
  bottom.vertex(-length, length,  length, 0, 0);
  bottom.vertex( length, length,  length, 1, 0);
  bottom.vertex( length, length, -length, 1, 1);
  bottom.vertex(-length, length, -length, 0, 1);
  bottom.endShape();
  env.addChild(bottom);
}