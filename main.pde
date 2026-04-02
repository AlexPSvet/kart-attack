Joueur joueur;
Joueur bot;
Environment env;
Terrain terrain;
Track track;
Menu menu;
MiniMap miniMap;
ArrayList<PVector> pts;

boolean forward, backward, left, right, shift; // Movement direction variables
boolean isNight; // mode nuit
boolean fog;

int cameraMode = 0;
/** cameraMode :
        0 : libre 3e personne
        1 : capot 1er personne
        2 : fixe 3e personne
*/

boolean showMenu = true; // Affiche le menu au lancement

static final int FRAME_RATE = 240;

void setup() {
    // size(1200, 800,P3D);
    fullScreen(P3D);
    frameRate(FRAME_RATE);

    // pts = buildCircularTrack(500, 30);
    pts = build1stTrack();
    // Create terrain first so track can follow it
    env = new Environment();
    terrain = new Terrain(20000, 20000, 50, 0.015, 350);
    miniMap = new MiniMap(terrain, 200, 10);
    
    // Create track with terrain reference
    track = new Track(pts, 250, terrain);
    joueur = new Joueur(track, false);
    bot = new Joueur(track, true);

    menu = new Menu(new PVector(100, 0, 100), new PVector(0, 0, 0));
}

void draw() {
    background(255);

    if (showMenu) {
        menu.draw();
        return;
    }

    // on dessine l'environnement
    env.draw(joueur.getCam());
    // Joueur et caméra
    joueur.draw();
    bot.draw();

    // route et terrain
    track.draw();
    terrain.draw();

    // mini-map
    hint(DISABLE_DEPTH_TEST); // désactive le depth test
    pushMatrix();
    camera();
    miniMap.setPlayer(joueur.car.getPosition(), joueur.car.rotation.y, 0);
    miniMap.setPlayer(bot.car.getPosition(), bot.car.rotation.y, 1);
    miniMap.draw(track.getTrackPoints(), track.getTrackWidth());
    popMatrix();
    hint(ENABLE_DEPTH_TEST);
}

void mouseWheel(MouseEvent event) {
    float e = event.getCount();
    joueur.zoom(e);
}

void mousePressed() {
    if (showMenu) {
        menu.handleMouseClick();
    }
}

void keyPressed() {
    if (key == 'w' || key == 'z') forward = true; // avancer
    if (key == 's') backward = true; // reculer
    if (key == 'a' || key == 'q') left = true; // tourner gauche
    if (key == 'd') right = true; // tourner droite
    if (key == 'm') shift = true;
    if (key == 'n') isNight = !isNight;
    if (key == 'b') fog = !fog;
    if (key == 'c') {
        cameraMode = (cameraMode + 1) % 3;
    }
}

void keyReleased() {
    if (key == 'w' || key == 'z') forward = false;
    if (key == 's') backward = false;
    if (key == 'a' || key == 'q') left = false;
    if (key == 'd') right = false;
    if (key == 'm') shift = false;
}