Joueur joueur;
Joueur bot;
Environment env;
Terrain terrain;
Arche startArche;
Track track;
Menu menu;
MiniMap miniMap;
ArrayList<PVector> pts;

boolean forward, backward, left, right, drift; // Movement direction variables
boolean isNight; // mode nuit
boolean fog;

// Logique du Countdown
int countdownTimer = 0; // en millisecondes
boolean isCountingDown = false;
long raceStartTime = 0;

int cameraMode = 0;
/** cameraMode :
        0 : libre 3e personne
        1 : capot 1er personne
        2 : fixe 3e personne
*/
enum GameMode {
  MODE_2D,
  MODE_3D
}

GameMode gameMode = GameMode.MODE_3D; // par défaut on lance en 3D

boolean showMenu = true; // Affiche le menu au lancement

static final int FRAME_RATE = 120;

void initGameObjects() {
    terrain = new Terrain(20000, 20000, 50, 0.015, 350, gameMode);
    miniMap = new MiniMap(terrain, 200, 10);
    track = new Track(pts, 250, terrain);
    PVector startPos = track.getTrackPoints().get(0).copy();
    PVector nextPos = track.getTrackPoints().get(1);
    
    // Calcul de la direction de la piste (Vecteur avant)
    PVector direction = PVector.sub(nextPos, startPos);
    direction.normalize();
    
    // On recule l'arche
    float offsetArriere = -250; 
    startPos.sub(PVector.mult(direction, offsetArriere));
    
    float angle = atan2(nextPos.x - startPos.x, nextPos.z - startPos.z);
    
    // Création de l'arche à la nouvelle position reculée
    startArche = new Arche(startPos, angle, track.getTrackWidth());
    joueur = new Joueur(track, false);
    bot = new Joueur(track, true);
}

void setup() {
    // size(1200, 800, P3D);
    fullScreen(P3D);
    frameRate(FRAME_RATE);

    // pts = buildCircularTrack(500, 30);
    pts = build1stTrack();
    // Create terrain first so track can follow it
    env = new Environment();
    initGameObjects();

    menu = new Menu(new PVector(100, 0, 100), new PVector(0, 0, 0));
}

void draw() {
    background(255);

    if (showMenu) {
        menu.draw();
        return;
    } 

    // on dessine l'environnement
    env.draw(joueur.getDisplayPos());
    // Joueur et caméra
    joueur.draw();
    bot.draw();

    // route et terrain
    track.draw();
    terrain.draw();

    // arche et ligne de départ
    startArche.draw();
    startArche.drawStartLine();
    if (isCountingDown) {
        pushMatrix();
        // Position sous la traverse de l'arche
        translate(startArche.pos.x, startArche.pos.y - (startArche.ArcheHeight - 15), startArche.pos.z); 
        
        // Rotation pour être face à la piste
        rotateY(startArche.rotation);
        startArche.drawCountdown();
        popMatrix();
    }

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
    if (key == 'm') drift = true;
    if (key == 'n') isNight = !isNight;
    if (key == 'b') fog = !fog;
    if (key == 'c') {
        cameraMode = (cameraMode + 1) % 3;
    }
    if (key == BACKSPACE) {
        isNight = false;
        showMenu = true;
    }
}

void keyReleased() {
    if (key == 'w' || key == 'z') forward = false;
    if (key == 's') backward = false;
    if (key == 'a' || key == 'q') left = false;
    if (key == 'd') right = false;
    if (key == 'm') drift = false;
}