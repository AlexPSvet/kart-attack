Joueur joueur;
Environment env;
Track track;

boolean forward, backward, left, right; // Movement direction variables

void setup() {
    fullScreen(P3D);

    ArrayList<PVector> pts = buildCircularTrack(1000, 20);

    joueur = new Joueur();
    track = new Track(pts, 200);
    env = new Environment();
}

void draw() {
    background(255);

    // Dessiner l'environnement
    env.draw(joueur.getCam());

    // Joueur et caméra
    joueur.draw();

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
}

void keyReleased() {
    if (key == 'w' || key == 'z') forward = false;
    if (key == 's') backward = false;
    if (key == 'a' || key == 'q') left = false;
    if (key == 'd') right = false;
}