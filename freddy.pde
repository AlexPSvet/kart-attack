class Freddy {
    private PApplet sketch;
    private PShape model;
    private PImage screamerImg;
    private SoundFile jumpscareSound;

    private Track track;

    private boolean active = false;
    private boolean attacking = false;
    private boolean screamer = false;

    private boolean flash = menu.flash;

    private PVector position;

    private float speed = 26;
    private float triggerDistance = 3000;
    private float killDistance = 150;

    private int cooldown = 0;
    private int cooldownMax = 500; // frames

    private boolean screamerActive = false;
    private long screamerStartTime = 0;
    private int screamerDuration = 3000; // durée en millisecondes (3 secondes)

    public Freddy(PApplet sketch, Track track) {
        this.sketch = sketch;
        this.track = track;
        model = loadShape("ressources/freddy/freddy.obj");
        model.scale(20);
        screamerImg = loadImage("ressources/freddy/screamer.png");
        jumpscareSound = new SoundFile(sketch, "ressources/audio/freddyJumpscare.mp3");
    }

    public void update(Joueur joueur, boolean isNight, boolean freddyEnabled) {
        if (!isNight || !freddyEnabled || isCountingDown) return;

        if (cooldown > 0) {
            cooldown--;
            return;
        }
        float randomValue = random(1);
        // println("Freddy spawn chance: " + randomValue);
        if (!active && randomValue < 0.1) {
            spawn();
        }

        if (!active) return;

        // Get player display position
        PVector playerPos = joueur.getDisplayPos();
        float dist = PVector.dist(position, playerPos);

        if (attacking) {
            // Move towards player with frame rate adjustment
            float frameAdjust = 60.0 / Math.max(1, frameRate);
            float movementThisFrame = speed * frameAdjust;
            
            PVector direction = PVector.sub(playerPos, position);
            direction.y = 0; // Only move on XZ plane
            direction.normalize();
            
            // Update position
            position.add(PVector.mult(direction, movementThisFrame));
            
            // Keep freddy at terrain height
            float terrainHeight = terrain.getHeightAt(position.x, position.z);
            position.y = terrainHeight;
        }

        // Check distance for screamer
        if (dist < killDistance && !screamerActive) {
            screamer = true;
            triggerScreamer();
        }
    }

    private void spawn() {
        // Random position anywhere on the terrain
        float randomX = random(-12500, 12500);
        float randomZ = random(-12500, 12500);
        position = new PVector(randomX, 0, randomZ);

        active = true;
        attacking = true;
        screamer = false;
    }

    public void draw(Joueur joueur) {
        if (!active || screamerActive) return;

        // Get player display position
        PVector playerPos = joueur.getDisplayPos();
        
        // Calculate direction towards player
        PVector dir = PVector.sub(playerPos, position);
        dir.normalize();

        // Get terrain height at current position
        float offsetY = -145;
        float terrainHeight = terrain.getHeightAt(position.x, position.z) + offsetY;

        // Draw freddy model
        pushMatrix();
        // println("Drawing Freddy at: " + position + " with terrain height: " + terrainHeight);
        translate(position.x, terrainHeight, position.z);
        rotateZ(PI);
        rotateY(atan2(dir.x, dir.z));
        shader.setup(3, false);
        shape(model);
        resetShader();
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
        // Play jumpscare sound
        if (jumpscareSound != null) {
            jumpscareSound.play();
        }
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