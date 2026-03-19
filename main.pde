Joueur joueur;
Environment env;

boolean forward, backward, left, right; // Movement direction variables

void setup() {
    fullScreen(P3D);
    joueur = new Joueur();
    env = new Environment();
}

void draw() {
    background(255);

    // Dessiner l'environnement
    env.draw(joueur.getCam());

    // Joueur et caméra
    joueur.draw();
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