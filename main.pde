import processing.sound.*;

Joueur joueur;
Joueur bot;
Environment env;
Terrain terrain;
Arche startArche;
TribunesManager tribunes;
Track track;
Menu menu;
MiniMap miniMap;
ArrayList<PVector> pts;
Freddy freddy;
Shader shader;

boolean useBezier = false;
boolean forward, backward, left, right, drift; // Movement direction variables
boolean isNight; // mode nuit
boolean fog = false;
float fogNear = 200.0;
float fogFar = 1500.0;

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

static final int FRAME_RATE = 240;

void initGameObjects() {
    env = new Environment();
    terrain = new Terrain(25000, 25000, 50, 0.015, 350, gameMode);
    miniMap = new MiniMap(terrain, 200, 10);
    track = new Track(pts, 250, terrain, useBezier);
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
    startArche = new Arche(track, 50);
    joueur = new Joueur(track, false);
    bot = new Joueur(track, true);
    shader = new Shader();
    tribunes = new TribunesManager(track, terrain, 10, 350);
    freddy = new Freddy(this, track);
}

void setup() {
    // size(1280, 720, P3D);
    fullScreen(P3D);
    surface.setResizable(true);
    frameRate(FRAME_RATE);
    menu = new Menu(this, new PVector(100, 0, 100), new PVector(0, 0, 0));
}

void draw() {
    if (showMenu && menu.freddyEnabled) {
        background(15, 10, 15); // Dark background for freddy mode menu
    } else {
        background(0, 120, 255);
    }

    if (showMenu) {
        menu.draw();
        return;
    }

    boolean effectiveNight = isNight || menu.freddyEnabled;
    boolean effectiveFog = fog || menu.freddyEnabled;
    
    if (effectiveFog) {
        if (effectiveNight) {
            background(10, 10, 12); // Très sombre/presque noir
        } else {
            background(230, 178, 76); // Jaune/Orange désertique
        }
    } else {
        if (effectiveNight) background(0); // Nuit classique
        else background(255);       // Jour classique
    }

    // on dessine l'environnement
    env.draw(joueur.getPos());
   
    joueur.draw();
    if (!menu.freddyEnabled) bot.draw();
    
    // terrain
    terrain.draw();
    tribunes.draw();
    
    // route 
    track.draw();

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
    if (!menu.freddyEnabled) miniMap.setPlayer(bot.car.getPosition(), bot.car.rotation.y, 1);
    miniMap.draw(track.getTrackPoints(), track.getTrackWidth());
    popMatrix();
    hint(ENABLE_DEPTH_TEST);

    // ne feront quelque chose que si le mode freddy est activé
    freddy.update(joueur, effectiveNight, menu.freddyEnabled);
    freddy.draw(joueur);
    freddy.drawScreamer();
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
    // Can't toggle night mode when freddy mode is enabled
    if (key == 'n' && !menu.freddyEnabled) isNight = !isNight;
    if (key == 'b' && !menu.freddyEnabled) fog = !fog;
    if (key == 'c') {
        cameraMode = (cameraMode + 1) % 3;
    }
    if (key == BACKSPACE) {
        menu.resetGame();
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
