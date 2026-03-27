Joueur joueur;
Environment env;
Terrain terrain;
Track track;

boolean forward, backward, left, right; // Movement direction variables
boolean isNight; // mode nuit

static final int FRAME_RATE = 240;

void setup() {
    fullScreen(P3D);
    frameRate(FRAME_RATE);

    // ArrayList<PVector> pts = buildCircularTrack(500, 30);
    ArrayList<PVector> pts = build3DTrack();
    env = new Environment();
    // Create terrain first so track can follow it
    terrain = new Terrain(10000, 10000, 50, 0.08, 150);
    
    // Create track with terrain reference
    track = new Track(pts, 200, terrain);
    joueur = new Joueur(track);
    //env = new Environment();
}

void draw() {
    background(255);
    
    // on dessine l'environnement
    env.draw(joueur.getCam());
    // Joueur et caméra
    joueur.draw();
    //env.drawMiniMap();

    track.draw();
    terrain.draw();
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
