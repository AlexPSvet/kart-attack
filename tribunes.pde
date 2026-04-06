class Tribune {
    PVector pos;
    float rotationY;

    float width = 400;
    float height = 200;
    float depth = 300;
    int steps = 8;

    PShape tribuneShape;
    PImage tex;

    Terrain terrain;

    Tribune(Track track, Terrain terrain, int index, float offsetDist) {
        this.terrain = terrain;

        PVector[] frame = track.getFrameAt(index);

        PVector center = frame[0];
        PVector dir = frame[1];
        PVector normal = frame[2];

        // Position sur le côté de la piste
        pos = PVector.add(center, normal.copy().mult(offsetDist));

        // Ajustement hauteur terrain
        float groundY = terrain.getHeightAt(pos.x, pos.z);
        pos.y = groundY - 4.0;

        // Orientation vers la piste
        PVector toTrack = PVector.sub(center, pos).normalize();
        rotationY = atan2(toTrack.x, toTrack.z);

        tex = generateTexture(256, 256);
        tribuneShape = buildTribune();
    }

    PImage generateTexture(int w, int h) {
        PImage img = createImage(w, h, RGB);
        img.loadPixels();

        for (int y = 0; y < h; y++) {
            for (int x = 0; x < w; x++) {

                // bandes = rangées
                if ((y / 12) % 2 == 0) {
                    img.pixels[y*w + x] = color(180, 180, 200);
                } else {
                    img.pixels[y*w + x] = color(130, 130, 160);
                }

                // foule (pixels aléatoires)
                if (random(1) < 0.08) {
                    img.pixels[y*w + x] = color(
                        random(80,255),
                        random(80,255),
                        random(80,255)
                    );
                }
            }
        }

        img.updatePixels();
        return img;
    }

    PShape buildTribune() {
        PShape group = createShape(GROUP);
        textureMode(NORMAL);

        float stepH = height / steps;
        float stepD = depth / steps;

        // ===== GRADINS =====
        for (int i = 0; i < steps; i++) {
            float y = -i * stepH;
            float z = -i * stepD;

            PShape step = createShape();
            step.beginShape(QUADS);
            step.texture(tex);
            step.noStroke();

            // dessus
            step.vertex(-width/2, y, z, 0, 0);
            step.vertex(width/2, y, z, 1, 0);
            step.vertex(width/2, y, z - stepD, 1, 1);
            step.vertex(-width/2, y, z - stepD, 0, 1);

            // face avant
            step.vertex(-width/2, y, z, 0, 0);
            step.vertex(width/2, y, z, 1, 0);
            step.vertex(width/2, y + stepH, z, 1, 1);
            step.vertex(-width/2, y + stepH, z, 0, 1);

            step.endShape();
            group.addChild(step);
        }

        // ===== MUR ARRIÈRE =====
        PShape backWall = createShape(BOX, width, height, 20);
        backWall.setFill(color(90, 90, 100));
        backWall.translate(0, -height/2, -depth - 10);
        group.addChild(backWall);

        // ===== MURS LATÉRAUX =====
        for (int i = -1; i <= 1; i += 2) {
            PShape sideWall = createShape(BOX, 20, height, depth);
            sideWall.setFill(color(100, 100, 110));
            sideWall.translate(i * (width/2 + 10), -height/2, -depth/2);
            group.addChild(sideWall);
        }

        // ===== PLATEFORME HAUTE =====
        PShape topPlatform = createShape(BOX, width, 10, depth/4);
        topPlatform.setFill(color(120));
        topPlatform.translate(0, -height, -depth);
        group.addChild(topPlatform);

        // ===== TOIT =====
        float roofHeight = height + 80;

        PShape roof = createShape();
        roof.beginShape(QUADS);
        roof.fill(60);
        roof.noStroke();

        roof.vertex(-width/2, -roofHeight, 20);
        roof.vertex(width/2, -roofHeight, 20);
        roof.vertex(width/2, -roofHeight, -depth);
        roof.vertex(-width/2, -roofHeight, -depth);

        roof.endShape();
        group.addChild(roof);

        // ===== PILIERS TOIT =====
        for (int i = -1; i <= 1; i += 2) {
            PShape pillar = createShape(BOX, 10, roofHeight, 10);
            pillar.setFill(color(80));
            pillar.translate(i * width/2, -roofHeight/2, -depth/2);
            group.addChild(pillar);
        }

        // ===== PUBLIC (SPHÈRES) =====
        addCrowd(group);

        return group;
    }

    void addCrowd(PShape group) {
        int peoplePerRow = 20;

        float stepH = height / steps;
        float stepD = depth / steps;

        for (int i = 0; i < steps; i++) {

            float y = -i * stepH - 10;
            float z = -i * stepD - stepD/2;

            for (int j = 0; j < peoplePerRow; j++) {

                float x = map(j, 0, peoplePerRow-1, -width/2 + 20, width/2 - 20);

                // taille aléatoire
                float size = random(6, 10);

                PShape person = createShape(BOX, size);

                person.setFill(color(
                    random(100,255),
                    random(100,255),
                    random(100,255)
                ));
                person.setStroke(false);

                // on stocke position de base via translate
                person.translate(x, y, z);

                group.addChild(person);
            }
        }
    }

    void drawCrowdAnimated() {
        int peoplePerRow = 20;

        float stepH = height / steps;
        float stepD = depth / steps;

        pushMatrix();
        translate(pos.x, pos.y - 5, pos.z);
        rotateY(rotationY);

        for (int i = 0; i < steps; i++) {

            float baseY = -i * stepH - 10;
            float z = -i * stepD - stepD/2;

            for (int j = 0; j < peoplePerRow; j++) {

                float x = map(j, 0, peoplePerRow-1, -width/2 + 20, width/2 - 20);

                // animation verticale (effet vivant)
                float animY = baseY + sin(frameCount * 0.1 + j + i) * 3;

                pushMatrix();
                translate(x, animY, z);

                fill(
                    150 + 100*sin(j),
                    150 + 100*sin(i),
                    150 + 100*cos(j)
                );
                noStroke();

                float size = 6 + abs(sin(j * 3.1 + i)) * 4;

                box(12, 20, 12);

                popMatrix();
            }
        }

        popMatrix();
    }

    void draw() {
        pushMatrix();

        translate(pos.x, pos.y - 5, pos.z);
        rotateY(rotationY);

        if (isNight) tint(120,120,160);
        else noTint();

        shape(tribuneShape);

        popMatrix();

        drawCrowdAnimated();
    }
}

class TribunesManager {
    ArrayList<Tribune> tribunes = new ArrayList<Tribune>();

    TribunesManager(Track track, Terrain terrain, int count, float offset) {

        int step = track.getTrackPoints().size() / count;

        for (int i = 0; i < count; i++) {
            int index = i * step;

            // alterner gauche / droite
            float side = (i % 2 == 0) ? offset : -offset;

            tribunes.add(new Tribune(track, terrain, index, side));
        }
    }

    void draw() {
        for (Tribune t : tribunes) {
            t.draw();
        }
    }
}