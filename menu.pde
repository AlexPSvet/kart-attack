class Menu {
    private final PVector camPos;
    private final PVector focusPos;

    private PShape menuContainer;
    private PShape title;
    private PShape button2D;
    private PShape button3D;

    public Menu(PVector camPos, PVector focusPos) {
        this.camPos = camPos;
        this.focusPos = focusPos;
        setupMenu();
    }

    public void setupMenu() {
        menuContainer = createShape(GROUP);

        title = createShape();
        title.beginShape();
        title.fill(255, 100, 100); // rouge
        title.textAlign(CENTER);
        title.textSize(64);
        title.endShape();

        button2D = createShape(RECT, width/2 - 150, height/2 - 40, 300, 60);
        button2D.setFill(color(50, 150, 255));
        button2D.setStroke(false);

        button3D = createShape(RECT, width/2 - 150, height/2 + 50, 300, 60);
        button3D.setFill(color(50, 255, 150));
        button3D.setStroke(false);

        // Ajouter les éléments au conteneur
        menuContainer.addChild(title);
        menuContainer.addChild(button2D);
        menuContainer.addChild(button3D);
    }

    public void drawMainMenu() {
        camera(
            camPos.x, camPos.y, camPos.z,
            focusPos.x, focusPos.y, focusPos.z,
            0, 1, 0
        );

        hint(DISABLE_DEPTH_TEST);
        pushMatrix();

        // resetMatrix();
        background(20, 20, 30);

        // Bouton 2D
        if (mouseX > width/2 - 150 && mouseX < width/2 + 150 &&
            mouseY > height/2 - 40 && mouseY < height/2 + 20) {
            button2D.setFill(color(80, 180, 255));
        } else {
            button2D.setFill(color(50, 150, 255));
        }

        // Bouton 3D
        if (mouseX > width/2 - 150 && mouseX < width/2 + 150 &&
            mouseY > height/2 + 50 && mouseY < height/2 + 110) {
            button3D.setFill(color(80, 255, 180));
        } else {
            button3D.setFill(color(50, 255, 150));
        }

        shape(menuContainer);

        // Titre du jeu
        textAlign(CENTER, CENTER);
        textSize(64);

        fill(0);
        text("KART ATTACK", width/2 + 4, height/4 + 4); // ombre
        fill(255, 100, 100);
        text("KART ATTACK", width/2, height/4);

        // Texte buttons
        textSize(24);
        fill(255);

        text("Jouer en 2D", width/2, height/2 - 10);
        text("Jouer en 3D", width/2, height/2 + 80);

        popMatrix();
        hint(ENABLE_DEPTH_TEST);
    }
}