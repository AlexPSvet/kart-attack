PShape car;
PShape env;
PImage envTexture;

void setup() {
    size(800, 800, P3D);
    car = loadShape("ressources/Car.obj");
    envTexture = loadImage("ressources/desert.png");
    drawEnv();
    car.scale(60);
}

void draw() {
    background(255);
    translate(width / 2, height / 2, 200);
    rotateX(frameCount * 0.01);
    rotateY(frameCount * 0.01);
    shape(env);
    shape(car);
}

void drawEnv() {
  float length = 500;
  env = createShape(GROUP);

  // FACE AVANT
  PShape front = createShape();
  front.beginShape(QUADS);
  front.texture(envTexture);
  front.vertex(-length, -length,  length, 0, 0);
  front.vertex( length, -length,  length, envTexture.width, 0);
  front.vertex( length,  length,  length, envTexture.width, envTexture.height);
  front.vertex(-length,  length,  length, 0, envTexture.height);
  front.endShape();
  env.addChild(front);

  // FACE ARRIERE
  PShape back = createShape();
  back.beginShape(QUADS);
  back.texture(envTexture);
  back.vertex( length, -length, -length, 0, 0);
  back.vertex(-length, -length, -length, envTexture.width, 0);
  back.vertex(-length,  length, -length, envTexture.width, envTexture.height);
  back.vertex( length,  length, -length, 0, envTexture.height);
  back.endShape();
  env.addChild(back);

  // FACE GAUCHE
  PShape left = createShape();
  left.beginShape(QUADS);
  left.texture(envTexture);
  left.vertex(-length, -length, -length, 0, 0);
  left.vertex(-length, -length,  length, envTexture.width, 0);
  left.vertex(-length,  length,  length, envTexture.width, envTexture.height);
  left.vertex(-length,  length, -length, 0, envTexture.height);
  left.endShape();
  env.addChild(left);

  // FACE DROITE
  PShape right = createShape();
  right.beginShape(QUADS);
  right.texture(envTexture);
  right.vertex(length, -length,  length, 0, 0);
  right.vertex(length, -length, -length, envTexture.width, 0);
  right.vertex(length,  length, -length, envTexture.width, envTexture.height);
  right.vertex(length,  length,  length, 0, envTexture.height);
  right.endShape();
  env.addChild(right);

  // FACE HAUT
  PShape top = createShape();
  top.beginShape(QUADS);
  top.texture(envTexture);
  top.vertex(-length, -length, -length, 0, 0);
  top.vertex( length, -length, -length, envTexture.width, 0);
  top.vertex( length, -length,  length, envTexture.width, envTexture.height);
  top.vertex(-length, -length,  length, 0, envTexture.height);
  top.endShape();
  env.addChild(top);

  // FACE BAS
  PShape bottom = createShape();
  bottom.beginShape(QUADS);
  bottom.texture(envTexture);
  bottom.vertex(-length, length,  length, 0, 0);
  bottom.vertex( length, length,  length, envTexture.width, 0);
  bottom.vertex( length, length, -length, envTexture.width, envTexture.height);
  bottom.vertex(-length, length, -length, 0, envTexture.height);
  bottom.endShape();
  env.addChild(bottom);
}