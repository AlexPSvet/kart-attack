class Freddy {
    private PShape model;
    private PImage screamerImg;

    private Track track;

    private boolean active = false;
    private boolean attacking = false;
    private boolean screamer = false;

    private boolean flash = menu.flash;

    private int spawnIndex;
    private PVector position;

    private float speed = 40;
    private float triggerDistance = 3000;
    private float killDistance = 80;

    private int cooldown = 0;
    private int cooldownMax = 2000; // frames

    private boolean screamerActive = false;
    private long screamerStartTime = 0;
    private int screamerDuration = 3000; // durée en millisecondes (3 secondes)

    public Freddy(Track track) {
        this.track = track;
        model = loadShape("ressources/freddy/freddy.obj");
        model.scale(10);
        screamerImg = loadImage("ressources/freddy/screamer.png");
    }

    public void update(int playerIndex, boolean isNight, boolean freddyEnabled) {

        if (!isNight || !freddyEnabled || isCountingDown) return;

        if (cooldown > 0) {
            cooldown--;
            return;
        }
        if (!active && random(1) < 0.002) {
            spawn(playerIndex);
        }

        if (!active) return;

        PVector playerPos = track.getTrackPoints().get(playerIndex);
        float dist = PVector.dist(position, playerPos);

        if (dist < triggerDistance) {
            attacking = true;
        }

        if (attacking) {
            // fonce vers le joueur
            PVector dir = PVector.sub(playerPos, position);
            dir.normalize();
            position.add(PVector.mult(dir, speed));
        }

        // active le screamer si assez proche
        if (dist < killDistance && !screamerActive) {
            screamer = true;
            triggerScreamer();
        }
    }

    private void spawn(int playerIndex) {
        int size = track.getTrackPoints().size();
        int offset = int(random(200, 400));

        spawnIndex = (playerIndex + offset) % size;
        position = track.getTrackPoints().get(spawnIndex).copy();

        active = true;
        attacking = false;
        screamer = false;
    }

    public void draw(PVector playerPos) {
        if (!active || screamerActive) return;

        // Calcul de la direction pour orienter freddy
        PVector dir = PVector.sub(playerPos, position);
        dir.y = 0;
        dir.normalize();
        float angleY = atan2(dir.x, dir.z);

        // affichage de freddy
        pushMatrix();
        float modelOffsetY = 200; // pour ajuster
        translate(position.x, -terrain.getHeightAt(position.x, position.z) - modelOffsetY, position.z);
        rotateZ(PI);
        rotateY(angleY);
        shape(model);
        popMatrix();
    }

    public void drawScreamer() {
        if (!screamerActive) return;

        hint(DISABLE_DEPTH_TEST);
        camera(); // remet la caméra par défaut
        imageMode(CORNER); // coin supérieur gauche
        image(screamerImg, 0, 0, width, height);

        long elapsed = millis() - screamerStartTime;

        if (flash) {
            // alterne la nuit toutes les 20 ms
            int interval = 20;
            isNight = (elapsed / interval) % 2 == 0;
        } else {
            // désactive la nuit toute la durée du screamer
            isNight = false;
        }

        // Fin du screamer
        if (elapsed >= screamerDuration) {
            screamerActive = false;
            screamer = false;
            active = false; // freddy disparait après le screamer
            cooldown = cooldownMax;
            isNight = true; // réactive la nuit dans les deux cas
        }

        hint(ENABLE_DEPTH_TEST);
    }

    public void triggerScreamer() {
        screamerActive = true;
        screamerStartTime = millis();
    }

    public boolean isScreamer() {
        return screamer;
    }

    public void reset() {
        active = false;
        attacking = false;
        screamer = false;
        cooldown = cooldownMax;
    }
}