PImage groundTex;

class Environment {
    private PImage envTexture;
    private PImage envTexNight;
    private PShape envDay;
    private PShape envNight;
    private float length = 300;

    public Environment() {
        envTexture = loadImage("ressources/desert.png");
        envTexNight = envTexture;
        // construit deux PShapes, un pour le jour et un pour la nuit
        envNight = build(envTexNight, true);
        envDay = build(envTexture, false);
    }

    public PShape build(PImage envTex, boolean isNight) {
        PShape env = createShape(GROUP);
        noLights();
        textureMode(NORMAL); // obligatoire pour utiliser u,v de 0 à 1

        if (isNight) {
            tint(25, 25, 112);
        } else {
            noTint();
        }

        int faceWidth  = envTex.width / 4;
        int faceHeight = envTex.height / 3;

        // Extraire chaque face
        PImage topImg = envTex.get(faceWidth, 0, faceWidth, faceHeight);
        PImage bottomImg = envTex.get(faceWidth, 2*faceHeight, faceWidth, faceHeight);
        PImage leftImg = envTex.get(0, faceHeight, faceWidth, faceHeight);
        PImage frontImg = envTex.get(faceWidth, faceHeight, faceWidth, faceHeight);
        PImage rightImg = envTex.get(2*faceWidth, faceHeight, faceWidth, faceHeight);
        PImage backImg = envTex.get(3*faceWidth, faceHeight, faceWidth, faceHeight);

        // FACE AVANT
        PShape front = createShape();
        front.setStroke(false);
        front.beginShape(QUADS);
        front.texture(frontImg);
        front.vertex(-length, -length,  length, 0, 0);
        front.vertex( length, -length,  length, 1, 0);
        front.vertex( length,  length,  length, 1, 1);
        front.vertex(-length,  length,  length, 0, 1);
        front.endShape();
        env.addChild(front);

        // FACE ARRIERE
        PShape back = createShape();
        back.setStroke(false);
        back.beginShape(QUADS);
        back.texture(backImg);
        back.vertex( length, -length, -length, 0, 0);
        back.vertex(-length, -length, -length, 1, 0);
        back.vertex(-length,  length, -length, 1, 1);
        back.vertex( length,  length, -length, 0, 1);
        back.endShape();
        env.addChild(back);

        // FACE GAUCHE
        PShape left = createShape();
        left.setStroke(false);
        left.beginShape(QUADS);
        left.texture(leftImg);
        left.vertex(-length, -length, -length, 0, 0);
        left.vertex(-length, -length,  length, 1, 0);
        left.vertex(-length,  length,  length, 1, 1);
        left.vertex(-length,  length, -length, 0, 1);
        left.endShape();
        env.addChild(left);

        // FACE DROITE
        PShape right = createShape();
        right.setStroke(false);
        right.beginShape(QUADS);
        right.texture(rightImg);
        right.vertex(length, -length,  length, 0, 0);
        right.vertex(length, -length, -length, 1, 0);
        right.vertex(length,  length, -length, 1, 1);
        right.vertex(length,  length,  length, 0, 1);
        right.endShape();
        env.addChild(right);

        // FACE HAUT
        PShape top = createShape();
        top.setStroke(false);
        top.beginShape(QUADS);
        top.texture(topImg);
        top.vertex(-length, -length, -length, 0, 0);
        top.vertex( length, -length, -length, 1, 0);
        top.vertex( length, -length,  length, 1, 1);
        top.vertex(-length, -length,  length, 0, 1);
        top.endShape();
        env.addChild(top);

        // FACE BAS
        PShape bottom = createShape();
        bottom.setStroke(false);
        bottom.beginShape(QUADS);
        bottom.texture(bottomImg);
        bottom.vertex(-length, length,  length, 0, 0);
        bottom.vertex( length, length,  length, 1, 0);
        bottom.vertex( length, length, -length, 1, 1);
        bottom.vertex(-length, length, -length, 0, 1);
        bottom.endShape();
        env.addChild(bottom);

        groundTex = bottomImg;

        return env;
    }

    public void draw(PVector cameraPos) {
        /* dessin des montagnes dans le fond */
        hint(DISABLE_DEPTH_TEST); // sinon on ne les voit pas
        pushMatrix();
        // on place l'environnement par rapport à la caméra
        translate(cameraPos.x, cameraPos.y, cameraPos.z);
        if (isNight) {
            shape(envNight);
        } else {
            shape(envDay);
        }
        popMatrix();
        hint(ENABLE_DEPTH_TEST);

        /* dessin du sol physique */
        pushMatrix();
        rotateX(HALF_PI);
        noStroke();
        textureMode(NORMAL);
        float size = 10000; // taille du sol physique
        
        /*
        beginShape();
        texture(groundTex);
        if (isNight) {
            tint(25, 25, 112);
        } else {
            noTint();
        }
        vertex(-size, -size, 0, 0, 0);
        vertex(size, -size, 0, 1, 0);
        vertex(size, size, 0, 1, 1);
        vertex(-size, size, 0, 0, 1);
        endShape();
        */
        popMatrix();
        hint(ENABLE_DEPTH_TEST);
    }
}

class Terrain {
    private int cols, rows;
    private int scl = 10; // scale - distance between each vertex
    private int w = 2000; // width of terrain
    private int h = 2000; // height of terrain
    private float[][] terrain;
    private float noiseScale = 0.1;
    private float amplitude = 100;
    private PShape cactus;
    private int nbCactus = 30;
    private PShape terrainShape;
    private PShape terrainShapeNight;
    private GameMode mode;
    
    // Shaders du terrain
    private PShader terrainShader;
    private PVector sunDirection = new PVector(1, -1, 0.5);
    private PVector moonOffset = new PVector(-800, -600, -400);
    
    public Terrain() {
        cols = w / scl;
        rows = h / scl;
        terrain = new float[cols][rows];
        generateTerrain();
        terrainShape = buildShape(groundTex, false);
        terrainShapeNight = buildShape(groundTex, true);
        cactus = loadShape("ressources/cactus/Cactus.obj");
        terrainShader = loadShader("shaders/terrain/terrain.frag", "shaders/terrain/terrain.vert");

        println("Terrain shader loaded: " + (terrainShader != null));
    }
    
    public Terrain(int width, int height, int scale, float noiseScale, float amplitude, GameMode mode) {
        this.w = width;
        this.h = height;
        this.scl = scale;
        this.noiseScale = noiseScale;
        this.amplitude = amplitude;
        this.mode = mode;
        cols = w / scl;
        rows = h / scl;
        terrain = new float[cols][rows];
        generateTerrain();

        terrainShape = buildShape(groundTex, false);
        terrainShapeNight = buildShape(groundTex, true);

        cactus = loadShape("ressources/cactus/cactus.obj");
        cactus.scale(30);
        cactus.rotateZ(PI);

        terrainShader = loadShader("ressources/shaders/terrain/terrain.frag", "ressources/shaders/terrain/terrain.vert");
        println("Terrain shader loaded: " + (terrainShader != null));
    }
    
    // Generate terrain heights using Perlin noise
    private void generateTerrain() {
        float yoff = 0;
        for (int y = 0; y < rows; y++) {
            float xoff = 0;
            for (int x = 0; x < cols; x++) {
                if (mode == GameMode.MODE_2D) {
                    terrain[x][y] = 0; // monde plat
                } else {
                    terrain[x][y] = map(noise(xoff, yoff), 0, 1, -amplitude, amplitude);
                }
                xoff += noiseScale;
            }
            yoff += noiseScale;
        }
    }
    
    // Build the PShape from terrain data
    private PShape buildShape(PImage tex, boolean nightMode) {
        PShape terr = createShape(GROUP);
        textureMode(NORMAL);
        
        for (int y = 0; y < rows - 1; y++) {
            PShape strip = createShape();
            strip.beginShape(TRIANGLE_STRIP);
            strip.texture(tex);
            strip.noStroke();
            
            for (int x = 0; x < cols; x++) {
                float x1 = x * scl - w/2;
                float z1 = y * scl - h/2;
                float z2 = (y+1) * scl - h/2;
                
                float u = map(x, 0, cols - 1, 0, 1);
                float v1 = map(y, 0, rows - 1, 0, 1);
                float v2 = map(y + 1, 0, rows - 1, 0, 1);
                
                PVector normal1 = calculateNormal(x, y);
                PVector normal2 = calculateNormal(x, y + 1);
                
                strip.normal(normal1.x, normal1.y, normal1.z);
                strip.vertex(x1, terrain[x][y], z1, u, v1);
                
                strip.normal(normal2.x, normal2.y, normal2.z);
                strip.vertex(x1, terrain[x][y+1], z2, u, v2);
            }
            strip.endShape();
            terr.addChild(strip);
        }
        return terr;
    }

    PVector calculateNormal(int x, int y) {
        // Get heights of neighboring vertices
        float hL = (x > 0) ? terrain[x-1][y] : terrain[x][y];        // Left
        float hR = (x < cols-1) ? terrain[x+1][y] : terrain[x][y];   // Right
        float hD = (y > 0) ? terrain[x][y-1] : terrain[x][y];        // Down
        float hU = (y < rows-1) ? terrain[x][y+1] : terrain[x][y];   // Up
        
        // Calculate vectors along the surface
        // Horizontal vector (left to right in X direction)
        float dx = 2.0 * scl;  // Distance between left and right points
        PVector vecX = new PVector(dx, hR - hL, 0);
        
        // Vertical vector (back to front in Z direction)
        float dz = 2.0 * scl;  // Distance between down and up points
        PVector vecZ = new PVector(0, hU - hD, dz);
        
        // Normal is the cross product of these two vectors
        PVector normal = vecX.cross(vecZ);
        normal.normalize();
        
        return normal;
    }
    
    public float getHeightAt2(float x, float z) {
        // Convert world coordinates to grid coordinates
        int col = int(map(x, -w/2, w/2, 0, cols-1));
        int row = int(map(z, -h/2, h/2, 0, rows-1));
        
        // Bounds checking
        if (col >= 0 && col < cols && row >= 0 && row < rows) {
            return terrain[col][row];
        }
        return 0;
    }

    public float getHeightAt(float x, float z) {
        float fx = map(x, -w/2, w/2, 0, cols-1);
        float fz = map(z, -h/2, h/2, 0, rows-1);

        fx = constrain(fx, 0, cols - 1);
        fz = constrain(fz, 0, rows - 1);

        int x0 = floor(fx);
        int x1 = min(x0 + 1, cols - 1);
        int z0 = floor(fz);
        int z1 = min(z0 + 1, rows - 1);

        float tx = fx - x0;
        float tz = fz - z0;

        float h00 = terrain[x0][z0];
        float h10 = terrain[x1][z0];
        float h01 = terrain[x0][z1];
        float h11 = terrain[x1][z1];

        float h0 = lerp(h00, h10, tx);
        float h1 = lerp(h01, h11, tx);

        return lerp(h0, h1, tz);
    }

    private void setupTerrainShader() {
        // Sun/Moon
        sunDirection.normalize();
        PVector moonPos = moonOffset;
        
        terrainShader.set("isNight", isNight);
        terrainShader.set("sunDirection", sunDirection.x, sunDirection.y, sunDirection.z);
        terrainShader.set("moonPosition", moonPos.x, moonPos.y, moonPos.z);
        
        // Headlights
        if (joueur != null && isNight) {
            terrainShader.set("headlightsOn", true);
            
            // Car position in world space
            PVector carPos = joueur.getPos();
            carPos.y += 75; // Ajustement pour que les phares soient légèrement au-dessus du sol
            
            // Car rotation (full 3D)
            PVector carRot = joueur.getRotation();
            
            // Headlight positions (world space)
            terrainShader.set("headlightPos1", carPos.x, carPos.y, carPos.z);
            terrainShader.set("headlightPos2", carPos.x, carPos.y, carPos.z);
            
            // Direction rotates based on car rotation (world space, all 3 axes)
            // Apply rotations in SAME ORDER as car rendering:
            // rotateY(rotation.y + PI), rotateX(rotation.x + PI), rotateZ(rotation.z)
            PVector localDir = new PVector(0, -0.2, 1);
            PVector headlightDir = rotateDirection3D(localDir, carRot);
            headlightDir.normalize();
            
            terrainShader.set("headlightDir", headlightDir.x, headlightDir.y, headlightDir.z);
            terrainShader.set("headlightAngle", PI/4);
            terrainShader.set("headlightConcentration", 10.0);
        } else {
            terrainShader.set("headlightsOn", false);
        }
    }

    // Rotate direction through all 3 axes (matching car rotation order)
    private PVector rotateDirection3D(PVector dir, PVector rotation) {
        PVector result = dir.copy();
        
        // Apply rotations in same order as car rendering:
        // 1. rotateY(rotation.y + PI)
        // 2. rotateX(rotation.x + PI)
        // 3. rotateZ(rotation.z)
        
        result = rotateY(result, rotation.y);
        result = rotateX(result, rotation.x);
        result = rotateZ(result, rotation.z);
        
        return result;
    }

    // Rotate vector around X axis
    private PVector rotateX(PVector v, float angle) {
        float y = v.y * cos(angle) - v.z * sin(angle);
        float z = v.y * sin(angle) + v.z * cos(angle);
        return new PVector(v.x, y, z);
    }

    // Rotate vector around Y axis
    private PVector rotateY(PVector v, float angle) {
        float x = v.x * cos(angle) + v.z * sin(angle);
        float z = -v.x * sin(angle) + v.z * cos(angle);
        return new PVector(x, v.y, z);
    }

    // Rotate vector around Z axis
    private PVector rotateZ(PVector v, float angle) {
        float x = v.x * cos(angle) - v.y * sin(angle);
        float y = v.x * sin(angle) + v.y * cos(angle);
        return new PVector(x, y, v.z);
    }
    
    public void draw() {
        setupTerrainShader();
        shader(terrainShader);
        if (isNight) {
            shape(terrainShapeNight);
        } else {
            shape(terrainShape);
        }
        resetShader();
        drawRandomCactus(nbCactus);
    }

    private void drawRandomCactus(int amount) {
        randomSeed(42); // pour que les cactus soient toujours au même endroit
        for (int i = 0; i < amount; i++) {
            pushMatrix();
            int x = int(random(-w/2, w/2));
            int z = int(random(-h/2, h/2));
            float y = getHeightAt(x, z);
            translate(x, y, z);
            shape(cactus);
            popMatrix();
        }
    }
}

/* Arche pour le départ avec les feux pour commencer la course */
class Arche {
    PVector pos;
    PVector dir;
    float rotation;
    float trackWidth;
    float ArcheHeight = 200;
    float thickness = 10;

    Arche(Track track, int pointIndex) {
        ArrayList<PVector> pts = track.getTrackPoints();
        
        // On s'assure de ne pas dépasser la taille de la liste avec un modulo
        int targetIdx = pointIndex % pts.size();
        this.pos = pts.get(targetIdx).copy();
        this.trackWidth = track.getTrackWidth();
        
        // Pour la direction, on regarde un peu plus loin pour stabiliser l'orientation
        int nextIdx = (targetIdx + 10) % pts.size(); 
        PVector nextPos = pts.get(nextIdx);
        
        this.dir = PVector.sub(nextPos, pos).normalize();
        this.rotation = atan2(dir.x, dir.z)+PI;
    }

    void draw() {
        pushMatrix();
        // On s'aligne sur la piste
        noLights();
        translate(pos.x, pos.y - 5, pos.z); 
        rotateY(rotation);

        fill(isNight ? 30 : 60);
        noStroke();

        // Pilier Gauche (on le fait descendre de 500 pour qu'il s'ancre dans le terrain)
        pushMatrix();
        translate(-trackWidth/2 - 15, -ArcheHeight/2 + 200, 0); 
        box(thickness, ArcheHeight + 400, thickness); 
        popMatrix();

        // Pilier Droit
        pushMatrix();
        translate(trackWidth/2 + 15, -ArcheHeight/2 + 200, 0);
        box(thickness, ArcheHeight + 400, thickness);
        popMatrix();

        // Traverse haute
        pushMatrix();
        translate(0, -ArcheHeight, 0);
        box(trackWidth + 60, thickness, thickness);
        popMatrix();

        popMatrix();
    }

    public void drawCountdown() {
        long elapsed = millis() - raceStartTime;
        // comprendre floor(secondes restantes)
        int seconds = 3 - (int)(elapsed / 1000);
        
        float s = 0.25; 
        float spacing = 80 * s; 
        
        pushMatrix();

        // c'est notre rectangle sur lequel on va poser les ampoules base.
        rectMode(CENTER);
        fill(20); 
        noStroke();
        rect(0, 0, 300 * s, 100 * s, 10 * s); 

        // On avance de 1 pixel pour que tout ce qui suit soit devant le boîtier noir
        translate(0, 0, 1);

        for (int i = 0; i < 3; i++) {
            float xPos = (i - 1) * spacing;
            color c = color(40);
            boolean isOn = false;

            // Logique des couleurs
            if (seconds == 3) {
                if (i == 0) { 
                    // rouge | éteint | éteint
                    c = color(255, 0, 0); isOn = true; 
                }
            } else if (seconds == 2) {
                // orange | orange | éteint
                if (i == 0 || i == 1) { 
                    c = color(255, 150, 0); isOn = true; 
                }
            } else if (seconds == 1) {
                // orange | orange | orange
                c = color(255, 150, 0); isOn = true;
            } else if (seconds == 0) {
                // tout en vert 
                c = color(0, 255, 0); isOn = true;
            } else {
                // la course a démarrée, on retire le countdown
                isCountingDown = false;
                popMatrix();
                return;
            }

            pushMatrix();
            translate(xPos, 0, 0);

            // Pour dessiner le glow on avance encore de 1 pixel pour que le glow soit devant le boîtier
            if (isOn) { // donc que si il est allumé poru le glow
                pushMatrix();
                translate(0, 0, 1); 
                drawGlow(0, 0, 20 * s, c);
                popMatrix();
            }

            // Pour dessiner les ampoules on avance encore de 2 pixels pour que l'ampoule soit devant le glow
            pushMatrix();
            translate(0, 0, 2);
            fill(c);
            noStroke();
            ellipse(0, 0, 60 * s, 60 * s);
            popMatrix();

            popMatrix();
        }
        
        popMatrix();
    }

    public void drawStartLine() {
        float lineLength = track.getTrackWidth();
        float lineDepth = 40;     // Largeur de la bande au sol
        int numSquaresX = 20;     // Nombre de carrés sur la largeur
        float sqW = lineLength / numSquaresX;
        float sqH = lineDepth / 2; // On fait 2 rangées de carrés
        float trackSurfaceY = this.pos.y - 0.5; // -0.5 pour être au dessus de la piste

        pushMatrix();
        // On applique le même décalage Y que dans track.draw() pour être pile dessus
        translate(this.pos.x, trackSurfaceY, this.pos.z); 
        rotateY(this.rotation);

        noStroke();
        beginShape(QUADS);

        for (int i = 0; i < numSquaresX; i++) {
            float x = -lineLength/2 + i * sqW;

            // 1ère rangée
            if (i % 2 == 0) fill(0); else fill(255);
            vertex(x, 0, -lineDepth/2);        // Haut Gauche
            vertex(x + sqW, 0, -lineDepth/2);  // Haut Droite
            vertex(x + sqW, 0, 0);             // Bas Droite
            vertex(x, 0, 0);                   // Bas Gauche

            // 2eme rangée
            if (i % 2 == 0) fill(255); else fill(0);
            vertex(x, 0, 0);                   // Haut Gauche
            vertex(x + sqW, 0, 0);             // Haut Droite
            vertex(x + sqW, 0, sqH);           // Bas Droite
            vertex(x, 0, sqH);                 // Bas Gauche
        }
        
        endShape();
        popMatrix();
    }

    // helper privé pour dessiner le glow
    private void drawGlow(float x, float y, float size, color c) {
        noStroke();
        // On dessine 7 cercles concentriques de plus en plus grands
        for (int r = 1; r < 8; r++) {
            /* calcul de alpha :
            Plus le cercle est grand, plus il est transparent.
            - r=1 : alpha = 26 (assez visible)
            - r=7 : alpha = 2  (presque invisible, fondu dans le décor)
            */
            fill(red(c), green(c), blue(c), 30 - r*4); 
            // À chaque étape, le cercle s'agrandit de 10 pixels (dégradé de couleur assez sympa).
            ellipse(x, y, size + r*10, size + r*10);
        }
    }
}