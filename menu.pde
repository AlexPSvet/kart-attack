class Menu {
    private final PVector camPos;
    private final PVector focusPos;

    private PShape mapShape;
    private PShape carShape;
    private PShape freddy;
    public boolean freddyEnabled = false;
    public boolean flash = false;
    
    // Menu buttons
    private ArrayList<MenuButton> buttons;
    
    // Menu state
    private float menuAlpha = 0;
    private boolean isTransitioning = false;
    private float transitionProgress = 0;
    private boolean showSettings = false;

    // Menu positioning (center-left)
    private float menuX;
    private float menuY;
    private final float MENU_OFFSET_X = -220; // Offset from center to place at center-left
    
    // Colors - Racing game theme
    private final int TITLE_COLOR = color(255, 215, 0); // Gold
    private final int BG_COLOR = color(15, 15, 25, 220);
    private final int ACCENT_COLOR = color(255, 100, 0); // Racing orange

    // Paramètres du panneau setting
    float panelWidth = 450;
    float panelHeight = 400;
    float panelCenterX = width / 2;
    float panelCenterY = height / 2;

    // paramètres pour les boutons dans setting 
    float buttonWidth = 140;
    float buttonHeight = 50;
    float spacing = 80;

    // positionnement haut/bas dans le panneau setting
    float freddyY = height / 2 - 50;
    float flashY = freddyY + spacing;
    float closeY = panelCenterY + panelHeight / 2 - 50;

    public Menu(PVector camPos, PVector focusPos) {
        this.camPos = camPos;
        this.focusPos = focusPos;
        carShape = loadShape("ressources/car/car.obj");
        carShape.scale(60);
        mapShape = loadShape("ressources/garage/Garage.obj");
        mapShape.scale(70);
        freddy = loadShape("ressources/freddy/freddy.obj");
        freddy.scale(40);
        setupMenu();
    }

    private void setupMenu() {
        buttons = new ArrayList<MenuButton>();
        
        // Create menu buttons with configurations
        buttons.add(new MenuButton(
            0, -60, 320, 70,
            "RACE 2D",
            color(229, 82, 18),
            color(179, 62, 11),
            color(255, 120, 40),
            GameMode.MODE_2D
        ));
        
        buttons.add(new MenuButton(
            0, 40, 320, 70,
            "RACE 3D",
            color(232, 145, 58),
            color(194, 115, 37),
            color(255, 180, 100),
            GameMode.MODE_3D
        ));
        
        buttons.add(new MenuButton(
            0, 140, 320, 60,
            "SETTINGS",
            color(100, 100, 120),
            color(70, 70, 90),
            color(140, 140, 160),
            null
        ));
    }

    public void update() {
        // Update menu position
        menuX = width / 2 + MENU_OFFSET_X;
        menuY = height / 2;
        
        // Fade in animation
        if (menuAlpha < 255) {
            menuAlpha = lerp(menuAlpha, 255, 0.05);
        }
        
        // Update all buttons
        for (MenuButton btn : buttons) {
            btn.update(menuX, menuY);
        }
        
        // Handle transition
        if (isTransitioning) {
            transitionProgress += 0.03;
            if (transitionProgress >= 1.0) {
                transitionProgress = 1.0;
            }
        }
    }

    public void draw() {
        setCamera();
        drawMap();
        drawCar();
        if (freddyEnabled) {
            drawFreddy();
        }
        if (showSettings) {
            drawSettings();
        }
        else {
            update();
            drawMainMenu();
            startGame();
        }
    }

    private void drawMap() {
        pushMatrix();
        translate(focusPos.x, focusPos.y + 15, focusPos.z);
        rotateZ(PI);
        shape(mapShape);
        popMatrix();
    }

    private void setCamera() {
        camPos.x = (cos(frameCount * 0.01f) + 1) * 150 + focusPos.x + 200;
        camPos.y = -250;
        camPos.z = (sin(frameCount * 0.01f) + 1) * 150 + focusPos.z + 200;
        camera(
            camPos.x, camPos.y, camPos.z,
            focusPos.x - 250, focusPos.y, focusPos.z,
            0, 1, 0
        );
    }

    private void drawMainMenu() {
        hint(DISABLE_DEPTH_TEST);
        pushMatrix();
        camera();
        
        // Apply transition effect
        if (isTransitioning) {
            float slideOut = easeInOutCubic(transitionProgress) * width;
            translate(-slideOut, 0);
        }

        // Draw background panel
        drawMenuBackground();
        
        // Draw title with glow effect
        drawTitle();
        
        // Draw all buttons
        for (MenuButton btn : buttons) {
            btn.draw();
        }

        popMatrix();
        hint(ENABLE_DEPTH_TEST);
    }
    
    private void drawMenuBackground() {
        pushStyle();
        
        // Main background
        fill(BG_COLOR, menuAlpha * 0.9);
        noStroke();
        rectMode(CENTER);
        rect(menuX, menuY, 380, 450, 15);
        
        // Border glow effect
        noFill();
        strokeWeight(3);
        stroke(ACCENT_COLOR, menuAlpha * 0.3);
        rect(menuX, menuY, 380, 450, 15);
        
        strokeWeight(1);
        stroke(ACCENT_COLOR, menuAlpha * 0.6);
        rect(menuX, menuY, 385, 455, 15);
        
        popStyle();
    }
    
    private void drawTitle() {
        pushStyle();
        
        // Title glow effect
        textAlign(CENTER, CENTER);
        textSize(56);
        
        // Outer glow
        fill(TITLE_COLOR, menuAlpha * 0.3);
        for (int i = 0; i < 3; i++) {
            text("KART ATTACK", menuX, menuY - 180 + i);
        }
        
        // Main title
        fill(TITLE_COLOR, menuAlpha);
        text("KART ATTACK", menuX, menuY - 180);
        
        // Subtitle with animation
        textSize(16);
        float pulseAlpha = map(sin(frameCount * 0.05), -1, 1, 100, 200);
        fill(255, pulseAlpha);
        text("SELECT YOUR MODE", menuX, menuY - 130);
        
        popStyle();
    }

    private void drawCar() {
        pushMatrix();
        translate(focusPos.x, focusPos.y, focusPos.z);
        rotateZ(PI);
        
        // More dramatic bobbing animation
        float bob = sin(frameCount * 0.02) * 5;
        translate(0, bob, 0);
        
        rotateY(map(sin(frameCount * 0.01f), -1, 1, -PI/8, PI/8));
        shape(carShape);
        popMatrix();
    }

    private void drawFreddy() {
        pushMatrix();
        rotateZ(PI);
        rotateY(-PI/4);
        translate(-300, 300, -900);
        shape(freddy);
        popMatrix();
    }

    private void drawSettings() {
        hint(DISABLE_DEPTH_TEST);
        camera();
        // overlay pour le background
        pushStyle();
        rectMode(CENTER);
        fill(0, 180);
        rect(panelCenterX, panelCenterY, width, height);
        popStyle();

        // Panel principal
        rectMode(CENTER);
        fill(20, 20, 30, 240);
        rect(panelCenterX, panelCenterY, panelWidth, panelHeight, 15);

        // Titre
        fill(255);
        textAlign(CENTER, CENTER);
        textSize(32);
        text("SETTINGS", panelCenterX, panelCenterY - panelHeight / 2 + 50);

        // Freddy Mode
        textSize(20);
        text("Freddy Mode", panelCenterX, freddyY - buttonHeight / 2 - 10); // texte juste au-dessus du bouton
        fill(freddyEnabled ? color(0, 200, 0) : color(200, 0, 0));
        rect(panelCenterX, freddyY, buttonWidth, buttonHeight, 12);
        fill(255);
        text(freddyEnabled ? "ON" : "OFF", panelCenterX, freddyY); // centré dans le bouton

        // flash screamer
        text("Flash Screamer", panelCenterX, flashY - buttonHeight / 2 - 10); // texte juste au-dessus du bouton
        fill(freddyEnabled ? (flash ? color(0, 200, 0) : color(200, 0, 0)) : color(120)); // gris si Freddy off
        rect(panelCenterX, flashY, buttonWidth, buttonHeight, 12);
        fill(255);
        text(flash ? "YES" : "NO", panelCenterX, flashY); // centré dans le bouton

        // Close
        fill(200, 50, 50);
        rect(panelCenterX, closeY, buttonWidth, buttonHeight, 12);
        fill(255);
        text("CLOSE", panelCenterX, closeY);

        hint(ENABLE_DEPTH_TEST);
    }

    private void handleSettingsClick() {
        // Freddy Mode
        if (mouseX > panelCenterX - buttonWidth / 2 && mouseX < panelCenterX + buttonWidth / 2 &&
            mouseY > freddyY - buttonHeight / 2 && mouseY < freddyY + buttonHeight / 2) {
            freddyEnabled = !freddyEnabled;
            if (!freddyEnabled) flash = false; // désactive flash si freddy est désactivé
        }

        // Flash Screamer
        if (freddyEnabled) { // cliquable seulement si Freddy activé
            if (mouseX > panelCenterX - buttonWidth / 2 && mouseX < panelCenterX + buttonWidth / 2 &&
                mouseY > flashY - buttonHeight / 2 && mouseY < flashY + buttonHeight / 2) {
                flash = !flash;
            }
        }

        // Close
        if (mouseX > panelCenterX - buttonWidth / 2 && mouseX < panelCenterX + buttonWidth / 2 &&
            mouseY > closeY - buttonHeight / 2 && mouseY < closeY + buttonHeight / 2) {
            showSettings = false;
        }
    }

    public void handleMouseClick() {
        if (showSettings) {
            handleSettingsClick(); // gère seulement les clics dans le panneau
            return; // on sort, pas de clic sur le menu principal
        }

        for (MenuButton btn : buttons) {
            if (btn.isHovered) {
                if (btn.label.equals("SETTINGS")) {
                    showSettings = true;
                    return;
                }

                if (btn.mode != null) {
                    btn.onClick();
                    gameMode = btn.mode;
                    startTransition();
                    return;
                }
            }
        }
    }
    
    private void startTransition() {
        isTransitioning = true;
        transitionProgress = 0;
    }

    public void startGame() {
        if (transitionProgress >= 1.0) {
            isNight = false;
            initGameObjects();
            showMenu = false;
            isCountingDown = true;
            raceStartTime = millis();
            transitionProgress = 0;
            isTransitioning = false;
        }
    }
    
    public void resetGame() {
        // Inputs
        forward = backward = left = right = drift = false;

        // Modes
        isNight = false;
        fog = false;
        cameraMode = 0;

        // Countdown
        countdownTimer = 0;
        isCountingDown = false;
        raceStartTime = 0;

        // Reset menu animation
        menuAlpha = 0;
        isTransitioning = false;
        transitionProgress = 0;

        // Reset boutons (IMPORTANT)
        for (MenuButton btn : buttons) {
            btn.currentScale = 1.0;
            btn.targetScale = 1.0;
            btn.glowIntensity = 0;
            btn.hoverProgress = 0;
            btn.isHovered = false;
        }
    }
    
    // Easing function for smooth transitions
    private float easeInOutCubic(float t) {
        return t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2;
    }

    // Inner class for menu buttons
    class MenuButton {
        float x, y, width, height;
        String label;
        int defaultColor, hoverColor, activeColor;
        GameMode mode;
        
        // Animation states
        boolean isHovered = false;
        float currentScale = 1.0;
        float targetScale = 1.0;
        float glowIntensity = 0;
        float hoverProgress = 0;
        
        MenuButton(float x, float y, float w, float h, String label, 
                   int hoverCol, int defaultCol, int activeCol, GameMode mode) {
            this.x = x;
            this.y = y;
            this.width = w;
            this.height = h;
            this.label = label;
            this.defaultColor = defaultCol;
            this.hoverColor = hoverCol;
            this.activeColor = activeCol;
            this.mode = mode;
        }
        
        void update(float menuX, float menuY) {
            // Check hover state
            float btnX = menuX + x;
            float btnY = menuY + y;
            
            boolean wasHovered = isHovered;
            isHovered = isMouseOver(btnX, btnY);
            
            // Update hover animation
            if (isHovered) {
                hoverProgress = lerp(hoverProgress, 1.0, 0.15);
                targetScale = 1.08;
                glowIntensity = lerp(glowIntensity, 255, 0.1);
            } else {
                hoverProgress = lerp(hoverProgress, 0.0, 0.15);
                targetScale = 1.0;
                glowIntensity = lerp(glowIntensity, 0, 0.1);
            }
            
            // Smooth scale animation
            currentScale = lerp(currentScale, targetScale, 0.2);
        }
        
        void draw() {
            pushStyle();
            pushMatrix();
            
            translate(menuX + x, menuY + y);
            scale(currentScale);
            
            // Draw glow effect when hovered
            if (glowIntensity > 5) {
                noStroke();
                fill(activeColor, glowIntensity * 0.3);
                rectMode(CENTER);
                rect(0, 0, width + 20, height + 20, 12);
            }
            
            // Draw button background
            rectMode(CENTER);
            noStroke();
            
            // Interpolate color based on hover
            int currentColor = lerpColor(defaultColor, hoverColor, hoverProgress);
            fill(currentColor, menuAlpha);
            rect(0, 0, width, height, 10);
            
            // Draw button border
            strokeWeight(2);
            stroke(255, menuAlpha * (0.3 + hoverProgress * 0.4));
            noFill();
            rect(0, 0, width, height, 10);
            
            // Draw racing stripe accent
            if (isHovered) {
                strokeWeight(4);
                stroke(TITLE_COLOR, menuAlpha * 0.8);
                line(-width/2 + 10, -height/2 + 5, width/2 - 10, -height/2 + 5);
            }
            
            // Draw label
            textAlign(CENTER, CENTER);
            textSize(24);
            fill(255, menuAlpha);
            text(label, 0, 2);
            
            // Draw speed lines when hovered
            if (isHovered) {
                drawSpeedLines();
            }
            
            popMatrix();
            popStyle();
        }
        
        void drawSpeedLines() {
            stroke(255, menuAlpha * 0.4 * hoverProgress);
            strokeWeight(2);
            float lineY = height/2 - 10;
            for (int i = 0; i < 3; i++) {
                float offset = (frameCount * 3 + i * 20) % (width + 40) - width/2 - 20;
                line(offset, lineY, offset + 15, lineY);
            }
        }
        
        boolean isMouseOver(float btnX, float btnY) {
            return mouseX > btnX - width/2 && mouseX < btnX + width/2 &&
                   mouseY > btnY - height/2 && mouseY < btnY + height/2;
        }
        
        void onClick() {
            // Punch animation
            targetScale = 0.95;
        }
    }
}