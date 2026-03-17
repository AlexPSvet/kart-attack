PShape car;
PShape env;
PImage tx;

void setup() {
    size(800, 800, P3D);
    car = loadShape("ressources/Car.obj");
    tx = loadImage("ressources/desert.png");
    drawEnv();
    car.scale(60);
}

void draw() {
    background(255);
    shape(env);
    translate(width / 2, height / 2, 200);
    rotateX(frameCount * 0.01);
    rotateY(frameCount * 0.01);
    shape(car);
}

void drawEnv() {
    float length = 300;
    env = createShape();
    env.beginShape(QUADS);
    env.texture(tx);
    env.vertex(-length, -length, length, 0, 0);
    env.vertex()
    env.endShape();
}