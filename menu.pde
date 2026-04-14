class Menu {
    private final PApplet sketch;
    private final PVector camPos;
    private final PVector focusPos;

    private PShape mapShape;
    private PShape carShape;
    private PShape freddy;
    public boolean freddyEnabled = false;
    public boolean flash = false;
    
    // Audio
    private SoundFile mainTheme;
    private SoundFile freddyTheme;
    private SoundFile currentTheme;
    private SoundFile freddyGame;
    private SoundFile mainGame;
    private SoundFile gameMusic;
    
    // Listes de boutons
    private ArrayList<MenuButton> buttons;
    private ArrayList<MenuButton> settingsButtons;
    private ArrayList<MenuButton> trackButtons;
    
    // État du menu
    private float menuAlpha = 0;
    private boolean isTransitioning = false;
    private float transitionProgress = 0;
    private boolean showSettings = false;
    private boolean showTrackSelection = false;
    private GameMode pendingMode = null;

    // Positionnement
    private float menuX;
    private float menuY;
    private final float MENU_OFFSET_X = -220; 
    
    // Couleurs thématiques
    private final int TITLE_COLOR = color(255, 215, 0); // Or
    private final int TITLE_FREDDY_COLOR = color(255, 20, 30);
    private final int BG_COLOR = color(15, 15, 25, 220);
    private final int ACCENT_COLOR = color(255, 100, 0); // Orange Racing

    public Menu(PApplet sketch, PVector camPos, PVector focusPos) {
        this.sketch = sketch;
        this.camPos = camPos;
        this.focusPos = focusPos;
        carShape = loadShape("ressources/car/car.obj");
        carShape.scale(60);
        mapShape = loadShape("ressources/garage/Garage.obj");
        mapShape.scale(70);
        freddy = loadShape("ressources/freddy/freddy.obj");
        freddy.scale(40);
        
        // Load audio files
        mainTheme = new SoundFile(sketch, "ressources/audio/mainTheme.mp3");
        freddyTheme = new SoundFile(sketch, "ressources/audio/freddyTheme.mp3");
        
        // Start with main theme
        currentTheme = mainTheme;
        resumeMusic();
        
        setupMenu();
        setupPanels();
    }

    /* Audio management */
    
    private void switchTheme() {
        if (freddyEnabled && currentTheme != freddyTheme) {
            // Switch to freddy theme
            if (currentTheme != null && currentTheme.isPlaying()) {
                currentTheme.stop();
            }
            currentTheme = freddyTheme;
            currentTheme.loop(1, 0.2f);
        } else if (!freddyEnabled && currentTheme != mainTheme) {
            // Switch to main theme
            if (currentTheme != null && currentTheme.isPlaying()) {
                currentTheme.stop();
            }
            currentTheme = mainTheme;
            currentTheme.loop(1, 0.2f);
        }
    }
    
    public void stopMusic() {
        if (currentTheme != null && currentTheme.isPlaying()) {
            currentTheme.stop();
        }
    }
    
    public void resumeMusic() {
        if (currentTheme != null && !currentTheme.isPlaying()) {
            println("Resuming music: " + (freddyEnabled ? "Freddy Theme" : "Main Theme"));
            currentTheme.loop(1, 0.2f);
        }
    }
    
    public void startGameMusic() {
        // Stop menu music
        stopMusic();
        
        // Start appropriate game music based on freddy mode
        if (freddyEnabled) {
            gameMusic = new SoundFile(sketch, "ressources/audio/freddyGameAudio.mp3");
        } else {
            gameMusic = new SoundFile(sketch, "ressources/audio/mainTheme.mp3");
        }
        
        if (gameMusic != null) {
            gameMusic.loop(1, 0.4f);
        }
    }
    
    public void stopGameMusic() {
        if (gameMusic != null && gameMusic.isPlaying()) {
            gameMusic.stop();
        }
    }

    /* Création des boutons pour le menu et les sous-menus */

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

    private void setupPanels() {
        settingsButtons = new ArrayList<MenuButton>();
        // Les couleurs par défaut ici seront écrasées par la logique dans MenuButton
        settingsButtons.add(new MenuButton(
            0, -80, 200, 50,
            "FREDDY MODE",
            0, 0, 0,
            null
        ));

        settingsButtons.add(new MenuButton(
            0, 0, 200, 50,
            "FLASH",
            0, 0, 0,
            null
        ));

        settingsButtons.add(new MenuButton(
            0, 100, 200, 50,
            "CLOSE",
            color(200, 50, 50),
            color(150, 30, 30),
            color(255, 80, 80),
            null
        ));

        trackButtons = new ArrayList<MenuButton>();
        trackButtons.add(new MenuButton(
            0, -40, 220, 60,
            "CURVE",
            color(0, 150, 255),
            color(0, 100, 180),
            color(100, 200, 255),
            null
        ));

        trackButtons.add(new MenuButton(
            0, 40, 220, 60,
            "BEZIER",
            color(255, 150, 0),
            color(200, 120, 0),
            color(255, 200, 120),
            null
        ));

        trackButtons.add(new MenuButton(
            0, 140, 220, 60,
            "BACK",
            color(200, 50, 50),
            color(150, 30, 30),
            color(255, 80, 80),
            null
        ));
    }

    /* Utilitaires pour les listes de boutons */

    private void updateButtons(ArrayList<MenuButton> list) {
        for (MenuButton b : list) b.update(menuX, menuY);
    }

    private void drawButtons(ArrayList<MenuButton> list) {
        for (MenuButton b : list) b.draw();
    }

    private void resetButtons(ArrayList<MenuButton> list) {
        for (MenuButton b : list) b.reset();
    }

    /* Dessin des menus */

    public void update() {
        // Update menu position
        menuX = width / 2 + MENU_OFFSET_X;
        menuY = height / 2;
        
        // Fade in animation
        if (menuAlpha < 255) {
            menuAlpha = lerp(menuAlpha, 255, 0.05);
        }
        
        // Handle theme switching
        switchTheme();
        
        // Update uniquement le menu actif
        if (showSettings) {
            updateButtons(settingsButtons);
        } else if (showTrackSelection) {
            updateButtons(trackButtons);
        } else {
            updateButtons(buttons);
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
        
        // Set lighting based on freddy mode
        if (freddyEnabled) {
            // Dark, eerie lighting for freddy mode
            lights();
            ambientLight(5, 1, 1);
        }
        
        drawMap();
        drawCar();
        if (freddyEnabled) {
            drawFreddy();
        }
        
        update(); // Mise à jour des positions et animations
        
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
        
        if (showSettings) {
            drawSubMenuTitle("SETTINGS");
            drawButtons(settingsButtons);
        } else if (showTrackSelection) {
            drawSubMenuTitle("SELECT TRACK");
            drawButtons(trackButtons);
        } else {
            // Draw title with glow effect
            drawTitle();
            drawButtons(buttons);
            startGame();
        }

        popMatrix();
        hint(ENABLE_DEPTH_TEST);
    }
    
    private void drawMenuBackground() {
        pushStyle();
        
        // Shadow effect when freddy mode is on
        if (freddyEnabled) {
            noStroke();
            fill(0, 0, 0, menuAlpha * 0.5);
            rectMode(CENTER);
            // Multiple shadow layers for depth
            rect(menuX + 8, menuY + 8, 380, 450, 15);
            rect(menuX + 6, menuY + 6, 380, 450, 15);
            rect(menuX + 4, menuY + 4, 380, 450, 15);
        }
        
        // Main background
        fill(BG_COLOR, menuAlpha * 0.9);
        noStroke();
        rectMode(CENTER);
        rect(menuX, menuY, 380, 450, 15);
        
        // Border glow effect
        noFill();
        strokeWeight(3);
        stroke(freddyEnabled ? color(200, 0, 0) : ACCENT_COLOR, menuAlpha * 0.3);
        rect(menuX, menuY, 380, 450, 15);
        
        strokeWeight(1);
        stroke(freddyEnabled ? color(255, 0, 0) : ACCENT_COLOR, menuAlpha * 0.6);
        rect(menuX, menuY, 385, 455, 15);
        
        popStyle();
    }
    
    private void drawTitle() {
        pushStyle();
        
        // Title glow effect
        textAlign(CENTER, CENTER);
        textSize(56);
        
        int titleColor = freddyEnabled ? TITLE_FREDDY_COLOR : TITLE_COLOR;

        // Outer glow
        fill(titleColor, menuAlpha * 0.3);
        String title = freddyEnabled ? "KART.EXE" : "KART ATTACK";
        for (int i = 0; i < 3; i++) {
            text(title, menuX, menuY - 180 + i);
        }
        
        // Main title
        fill(titleColor, menuAlpha);
        text(title, menuX, menuY - 180);
        
        // Subtitle with animation
        textSize(16);
        float pulseAlpha = map(sin(frameCount * 0.05), -1, 1, 100, 200);
        fill(255, pulseAlpha);
        text("SELECT YOUR MODE", menuX, menuY - 130);
        
        popStyle();
    }

    private void drawMap() {
        pushMatrix();
        pushStyle();
        
        // Tint darker when freddy mode is on
        if (freddyEnabled) {
            tint(60, 60, 70);
        }
        
        translate(focusPos.x, focusPos.y + 15, focusPos.z);
        rotateZ(PI);
        shape(mapShape);
        
        popStyle();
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

    // Pour afficher un titre simple dans les sous-menus
    private void drawSubMenuTitle(String txt) {
        pushStyle();
        textAlign(CENTER, CENTER);
        fill(255, menuAlpha);
        textSize(32);
        text(txt, menuX, menuY - 180);
        popStyle();
    }

    private void drawCar() {
        pushMatrix();
        pushStyle();
        
        // Tint darker when freddy mode is on
        if (freddyEnabled) {
            tint(50, 50, 60);
        }
        
        translate(focusPos.x, focusPos.y, focusPos.z);
        rotateZ(PI);
        
        // More dramatic bobbing animation
        float bob = sin(frameCount * 0.02) * 5;
        translate(0, bob, 0);
        
        rotateY(map(sin(frameCount * 0.01f), -1, 1, -PI/8, PI/8));
        shape(carShape);
        
        popStyle();
        popMatrix();
    }

    private void drawFreddy() {
        pushMatrix();
        pushStyle();
        
        // Add red point light to illuminate freddy
        pointLight(255, 0, 0, focusPos.x - 100, focusPos.y - 50, focusPos.z - 500);
        pointLight(200, 50, 50, focusPos.x - 150, focusPos.y + 100, focusPos.z - 400);
        
        // Freddy has a slight red tint
        tint(120, 60, 60);
        
        rotateZ(PI);
        rotateY(-PI/4);
        translate(-300, 300, -900);
        shape(freddy);
        
        popStyle();
        popMatrix();
    }

    /* S'occupe des clics fait par le joueur */

    /**
    * Gère les clics pour les menus settings et de sélection de circuit.
    * @return true si un menu était actif et a consommé le clic, false sinon.
    */
    private boolean handleSubMenus() {
        if (showSettings) {
            for (MenuButton b : settingsButtons) {
                if (b.isHovered) {
                    if (b.label.equals("FREDDY MODE")) {
                        freddyEnabled = !freddyEnabled;
                        if (!freddyEnabled) flash = false;
                    } else if (b.label.equals("FLASH") && freddyEnabled) {
                        flash = !flash;
                    } else if (b.label.equals("CLOSE")) {
                        showSettings = false;
                    }
                }
            }
            return true;
        }

        if (showTrackSelection) {
            for (MenuButton b : trackButtons) {
                if (b.isHovered) {
                    if (b.label.equals("CURVE")) {
                        pts = build1stTrackcurvePoint();
                        useBezier = false;
                        showTrackSelection = false;
                        startTransition();
                    } else if (b.label.equals("BEZIER")) {
                        pts = build1stTrack();
                        useBezier = true;
                        showTrackSelection = false;
                        startTransition();
                    } else if (b.label.equals("BACK")) {
                        showTrackSelection = false;
                    }
                }
            }
            return true;
        }
        return false;
    }

    /**
    * Gère les clics sur les boutons standards du menu principal.
    */
    private void handleMainMenuButtons() {
        for (MenuButton btn : buttons) {
            if (btn.isHovered) {
                if (btn.label.equals("SETTINGS")) {
                    showSettings = true;
                    return;
                }

                if (btn.mode != null) {
                    btn.onClick();
                    pendingMode = btn.mode;
                    showTrackSelection = true;
                    return;
                }
            }
        }
    }

    public void handleMouseClick() {
        if (handleSubMenus()) {
            return;
        }
        // Si aucun sous-menu n'était actif, on gère les boutons du menu principal
        handleMainMenuButtons();
    }

    /* Démarrer et réinitialiser la partie */

    public void startGame() {
        if (transitionProgress >= 1.0) {
            gameMode = pendingMode;
            isNight = freddyEnabled; // Start with night mode if freddy is enabled
            fog = freddyEnabled; // Start with fog if freddy is enabled
            startGameMusic(); // Start game music instead of just stopping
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
        isNight = freddyEnabled; // Reset to freddy mode state
        fog = freddyEnabled; // Reset to freddy mode state
        cameraMode = 0;

        // Countdown
        countdownTimer = 0;
        isCountingDown = false;
        raceStartTime = 0;

        // Reset menu animation
        menuAlpha = 0;
        isTransitioning = false;
        transitionProgress = 0;
        resetButtons(buttons);
        resetButtons(settingsButtons);
        resetButtons(trackButtons);
        
        // Stop game music and resume menu music
        stopGameMusic();
        resumeMusic();
    }
    
    // Pour les transitions

    private void startTransition() {
        isTransitioning = true;
        transitionProgress = 0;
    }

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
        
        void reset() {
            currentScale = 1.0; targetScale = 1.0; glowIntensity = 0; hoverProgress = 0; isHovered = false;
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
            
            int finalBaseColor = defaultColor;
            int finalHoverColor = hoverColor;
            boolean ignoreHoverLerp = false;

            // Logique spécifique Freddy Mode
            if (label.equals("FREDDY MODE")) {
                finalBaseColor = freddyEnabled ? color(0, 200, 0) : color(200, 0, 0);
                ignoreHoverLerp = true; // Garde la couleur fixe
            }
            // Logique spécifique Flash
            else if (label.equals("FLASH")) {
                if (!freddyEnabled) {
                    finalBaseColor = color(100); // gris si freddy est désactivé
                } else {
                    finalBaseColor = flash ? color(0, 200, 0) : color(200, 0, 0);
                }
                ignoreHoverLerp = true;
            }
            // Si freddy mode est activé, tous les autres boutons deviennent rouges
            else if (freddyEnabled) {
                finalBaseColor = color(150, 0, 0);
                finalHoverColor = color(200, 0, 0);
            }

            // Interpolate color based on hover
            int currentColor = ignoreHoverLerp ? finalBaseColor : lerpColor(finalBaseColor, finalHoverColor, hoverProgress);
            
            // Lueur
            if (glowIntensity > 5 && (freddyEnabled || !label.equals("FLASH"))) {
                noStroke();
                fill(label.equals("CLOSE") || label.equals("BACK") ? activeColor : currentColor, glowIntensity * 0.3);
                rectMode(CENTER);
                rect(0, 0, width + 20, height + 20, 12);
            }
            
            // Draw button background
            rectMode(CENTER);
            noStroke();

            fill(currentColor, menuAlpha);
            rect(0, 0, width, height, 10);
            
            // Draw button border
            strokeWeight(2);
            stroke(255, menuAlpha * (0.3 + hoverProgress * 0.4));
            noFill();
            rect(0, 0, width, height, 10);
            
            // Draw Label
            textAlign(CENTER, CENTER);
            textSize(label.length() > 10 ? 18 : 22);
            fill(255, menuAlpha);
            text(label, 0, 0);
            
            // Lignes de vitesse au survol (sauf si flash n'est pas activé)
            if (isHovered && (!label.equals("FLASH") || freddyEnabled)) {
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