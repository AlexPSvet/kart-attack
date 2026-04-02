class Menu {
    private final PVector camPos;
    private final PVector focusPos;

    private PShape mapShape;
    private PShape carShape;
    private PShape menuContainer;
    private PShape button2D;
    private PShape button3D;

    public Menu(PVector camPos, PVector focusPos) {
        this.camPos = camPos;
        this.focusPos = focusPos;
        carShape = loadShape("ressources/car/car.obj");
        carShape.scale(25);
        mapShape = loadShape("ressources/map/gasstation.obj");
        mapShape.scale(15);
        setupMenu();
    }

    private void setupMenu() {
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

    public void draw() {
        drawMap();
        drawMainMenu();
        drawCar();
    }

    private void drawMap() {
        pushMatrix();
        translate(focusPos.x - 150, focusPos.y + 80, focusPos.z - 250);
        rotateZ(PI);
        shape(mapShape);
        popMatrix();
    }

    private void drawMainMenu() {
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
        rect(0, 0, 600, 400, 10); // boîte derrière le menu

        // Dessiner les boutons
        if (isMouseOverButton(button2D)) {
            button2D.setFill(color(229, 82, 18));
            if (mousePressed) {
                showMenu = false; // Lancer le jeu en 2D
            }
        } else {
            button2D.setFill(color(179, 62, 11));
        }
        if (isMouseOverButton(button3D)) {
            button3D.setFill(color(232, 145, 58));
            if (mousePressed) {
                showMenu = false; // Lancer le jeu en 3D
            }
        } else {
            button3D.setFill(color(194, 115, 37));
        }

        shape(menuContainer);

        // Texte du titre
        textAlign(CENTER, CENTER);
        textSize(64);
        fill(255);
        text("KART ATTACK", 0, -120);

        // Texte des boutons
        textSize(24);
        fill(255);
        text("Jouer en 2D", 0, -10);
        text("Jouer en 3D", 0, 80);

        popMatrix();
        hint(ENABLE_DEPTH_TEST);
    }

    private void drawCar() {
        pushMatrix();
        translate(focusPos.x + 25, focusPos.y + 80, focusPos.z - 100);
        rotateZ(PI);
        rotateY(frameCount * 0.01f);
        shape(carShape);
        popMatrix();
    }

    public void handleMouseClick() {
        if (isMouseOverButton(button2D)) {
            gameMode = GameMode.MODE_2D;
            startGame();
        } else if (isMouseOverButton(button3D)) {
            gameMode = GameMode.MODE_3D;
            startGame();
        }
    }

    private boolean isMouseOverButton(PShape button) {
        float x = mouseX - width/2;
        float y = mouseY - height/2;
        return (x > button.getVertex(0).x && x < button.getVertex(1).x &&
                y > button.getVertex(0).y && y < button.getVertex(2).y);
    }

    public void startGame() {
        // On ré-initialise le terrain avec le bon mode
        initGameObjects();
        showMenu = false;
        // Initialisation du countdown
        isCountingDown = true;
        raceStartTime = millis();
    }
}