Joueur joueur;
Environment env;
Track track;

boolean forward, backward, left, right; // Movement direction variables
boolean isNight; // mode nuit

void setup() {
    fullScreen(P3D);

    // ArrayList<PVector> pts = buildCircularTrack(500, 30);
    ArrayList<PVector> pts = build3DTrack();
    joueur = new Joueur();
    track = new Track(pts, 200);
    env = new Environment();
}

void draw() {
    background(255);
    // on dessine l'environnement
    env.draw(joueur.getCam());
    // Joueur et caméra
    joueur.draw();
    //env.drawMiniMap();

    track.draw();
}

void mouseWheel(MouseEvent event) {
    float e = event.getCount();
    joueur.zoom(e);
}

void keyPressed() {
    if (key == 'w' || key == 'z') forward = true; // avancer
    if (key == 's') backward = true; // reculer
    if (key == 'a' || key == 'q') left = true; // tourner gauche
    if (key == 'd') right = true; // tourner droite
    if (key == 'n') isNight = !isNight;
}

void keyReleased() {
    if (key == 'w' || key == 'z') forward = false;
    if (key == 's') backward = false;
    if (key == 'a' || key == 'q') left = false;
    if (key == 'd') right = false;
}