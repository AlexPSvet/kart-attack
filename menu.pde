class Menu {
    private final PVector camPos;
    private final PVector focusPos;

    private PShape menuContainer;
    private PShape button2D;
    private PShape button3D;

    public Menu(PVector camPos, PVector focusPos) {
        this.camPos = camPos;
        this.focusPos = focusPos;
        setupMenu();
    }

    public void setupMenu() {
        menuContainer = createShape(GROUP);

        // Bouton 2D
        button2D = createShape(RECT, -150, -40, 300, 60);
        button2D.setFill(color(50, 150, 255));
        button2D.setStroke(false);

        // Bouton 3D
        button3D = createShape(RECT, -150, 50, 300, 60);
        button3D.setFill(color(50, 255, 150));
        button3D.setStroke(false);

        // Ajouter les boutons au conteneur
        menuContainer.addChild(button2D);
        menuContainer.addChild(button3D);
    }

    public void drawMainMenu() {
        camera(
            camPos.x, camPos.y, camPos.z,
            focusPos.x, focusPos.y, focusPos.z,
            0, 1, 0
        );

        // Dessin du menu en 2D sur l'écran
        hint(DISABLE_DEPTH_TEST);
        pushMatrix();
        camera();

        // Passer en coordonnées écran
        translate(width/2, height/2); // centre de l’écran

        // Fond semi-transparent
        fill(20, 20, 30, 200);
        noStroke();
        rectMode(CENTER);
        rect(0, 0, 400, 300, 10); // boîte derrière le menu

        // Dessiner les boutons
        shape(menuContainer);

        // Texte du titre
        textAlign(CENTER, CENTER);
        textSize(64);
        fill(255, 100, 100);
        text("KART ATTACK", 0, -120);

        // Texte des boutons
        textSize(24);
        fill(255);
        text("Jouer en 2D", 0, -10);
        text("Jouer en 3D", 0, 80);

        popMatrix();
        hint(ENABLE_DEPTH_TEST);
    }
}