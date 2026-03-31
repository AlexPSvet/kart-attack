PImage groundTex;

class Environment {
    private PImage envTexture;
    private PImage envTexNight;
    private PShape envDay;
    private PShape envNight;
    private float length = 4000;

    public Environment() {
        envTexture = loadImage("ressources/desert.png");
        envTexNight = envTexture;
        // construit deux PShapes, un pour le jour et un pour la nuit
        envNight = build(envTexNight, true);
        envDay = build(envTexture, false);
    }

    public PShape build(PImage envTex, boolean isNight) {
        PShape env = createShape(GROUP);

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

        groundTex = bottomImg;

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

        return env;
    }

    public void draw(PVector posCam) {
        /* dessin des montagnes dans le fond */
        hint(DISABLE_DEPTH_TEST); // sinon on ne les voit pas
        pushMatrix();
        // on place l'environnement par rapport à la caméra
        translate(posCam.x, posCam.y, posCam.z);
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
    private PShape terrainShape;
    private PShape terrainShapeNight;
    
    public Terrain() {
        cols = w / scl;
        rows = h / scl;
        terrain = new float[cols][rows];
        generateTerrain();
        terrainShape = buildShape(groundTex, false);
        terrainShapeNight = buildShape(groundTex, true);
        cactus = loadShape("ressources/cactus/Cactus.obj");
    }
    
    public Terrain(int width, int height, int scale, float noiseScale, float amplitude) {
        this.w = width;
        this.h = height;
        this.scl = scale;
        this.noiseScale = noiseScale;
        this.amplitude = amplitude;
        cols = w / scl;
        rows = h / scl;
        terrain = new float[cols][rows];
        generateTerrain();
        terrainShape = buildShape(groundTex, false);
        terrainShapeNight = buildShape(groundTex, true);
        cactus = loadShape("ressources/cactus/cactus.obj");
        cactus.scale(30);
        cactus.rotateZ(PI);
    }
    
    // Generate terrain heights using Perlin noise
    private void generateTerrain() {
        float yoff = 0;
        for (int y = 0; y < rows; y++) {
            float xoff = 0;
            for (int x = 0; x < cols; x++) {
                terrain[x][y] = map(noise(xoff, yoff), 0, 1, -amplitude, amplitude);
                xoff += noiseScale;
            }
            yoff += noiseScale;
        }
    }
    
    // Build the PShape from terrain data
    private PShape buildShape(PImage tex, boolean isNight) {
        PShape terr = createShape(GROUP);
        
        textureMode(NORMAL);
        
        for (int y = 0; y < rows - 1; y++) {
            PShape strip = createShape();
            strip.beginShape(TRIANGLE_STRIP);
            strip.texture(tex);
            strip.noStroke(); // no Stroke
            if (isNight) {
                strip.tint(25, 25, 112);
            } else {
                strip.noTint();
            }
            
            for (int x = 0; x < cols; x++) {
                float x1 = x * scl - w/2;
                float z1 = y * scl - h/2;
                float z2 = (y+1) * scl - h/2;
                
                float u = map(x, 0, cols - 1, 0, 1);
                float v1 = map(y, 0, rows - 1, 0, 1);
                float v2 = map(y + 1, 0, rows - 1, 0, 1);
                
                strip.vertex(x1, terrain[x][y], z1, u, v1);
                strip.vertex(x1, terrain[x][y+1], z2, u, v2);
            }
            strip.endShape();
            terr.addChild(strip);
        }
        return terr;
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
    
    public void draw() {
        if (isNight) {
            shape(terrainShapeNight);
        } else {
            shape(terrainShape);
        }
        drawRandomCactus(50);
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