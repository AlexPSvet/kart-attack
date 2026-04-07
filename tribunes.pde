class Tribune {
    PVector pos;     // Position de la tribune
    float rotationY; // Rotation de la tribune pour orienter vers la piste

     // Dimensions de la tribune
    float width = 400;
    float height = 200;
    float depth = 300;
    int steps = 8;  // Nombre de gradins

    PShape tribuneShape; // Forme 3D globale de la tribune
    PImage tex; // Texture pour les gradins

    int[] pplPerRowList;

    PVector PointForShaders;

    Terrain terrain; // Référence au terrain pour ajuster les murs et position

    Tribune(Track track, Terrain terrain, int index, float offsetDist) {
        this.terrain = terrain;
        PointForShaders = new PVector();

        PVector[] frame = track.getFrameAt(index);

        PVector center = frame[0];
        // on utilise pas la direction car on s'en occupe avec atan2 après
        PVector normal = frame[2];

        /*  Positionnement de la tribune sur le côté de la piste
            On se décale de "offsetDist" le long du vecteur normal pour être sur le côté
        */
        pos = PVector.add(center, normal.copy().mult(offsetDist));

        /*  Ajustement vertical pour coller au terrain
            On récupère la hauteur du terrain sous cette position 
        */
        float groundY = terrain.getHeightAt(pos.x, pos.z);
        // On descend un peu pour que la tribune "s'enfonce" légèrement dans le sol
        pos.y = groundY - 4.0;

        /*  Orientation de la tribune vers la piste 
            Calcul du vecteur vers le centre de la piste 
        */
        PVector toTrack = PVector.sub(center, pos).normalize();
        // Conversion en angle Y pour orienter la tribune correctement
        rotationY = atan2(toTrack.x, toTrack.z);

        // Génération de la texture et construction des tribunes
        tex = generateTexture(256, 256);
        loadCrowdAnimated();
        tribuneShape = buildTribune();
    }

    PImage generateTexture(int w, int h) {
        PImage img = createImage(w, h, RGB);
        img.loadPixels();

        for (int y = 0; y < h; y++) {
            for (int x = 0; x < w; x++) {

                /* Création des bandes horizontales pour simuler les rangées de gradins */
                if ((y / 12) % 2 == 0) {
                    img.pixels[y*w + x] = color(180, 180, 200); // couleur claire
                } else {
                    img.pixels[y*w + x] = color(130, 130, 160); // couleur plus sombre
                }

                /* Ajout d'une foule aléatoire avec des pixels colorés */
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

    // Construit tous les éléments de la tribune et les assemble dans un PShape GROUP 
    PShape buildTribune() {
        PShape group = createShape(GROUP);
        group.textureMode(NORMAL);

        float stepH = height / steps;
        float stepD = depth / steps;

        /* Création des gradins */
        for (int i = 0; i < steps; i++) {
            float y = -i * stepH; // hauteur du gradin actuel
            float z = -i * stepD; // profondeur du gradin actuel

            PShape step = createShape();
            step.beginShape(QUADS);
            step.texture(tex);
            step.textureMode(NORMAL);
            step.noStroke();


            PVector frontUp1 = new PVector(-width/2, y, z);
            PVector backUp1 = new PVector(width/2, y, z-stepD);
            PVector fst_for_normal = backUp1.sub(frontUp1);
            PVector frontUp2 = new PVector(width/2, y, z);
            PVector backUp2 = new PVector(-width/2, y, z - stepD);
            PVector snd_for_normal = backUp2.sub(frontUp2);
            
            PVector normal1 = fst_for_normal.cross(snd_for_normal).normalize();
            
            step.normal(normal1.x, normal1.y, normal1.z);
            // dessus
            step.vertex(-width/2, y, z, 0, 0);
            step.vertex(width/2, y, z, 1, 0);
            step.vertex(width/2, y, z - stepD, 1, 1);
            step.vertex(-width/2, y, z - stepD, 0, 1);

            frontUp1.set(-width/2, y, z);
            backUp1.set(width/2, y, z-stepH);
            fst_for_normal = backUp1.sub(frontUp1);
            frontUp2.set(width/2, y, z);
            backUp2.set(-width/2, y, z - stepH);
            snd_for_normal = backUp2.sub(frontUp2);

            PVector normal2 = fst_for_normal.cross(snd_for_normal).normalize();
            step.normal(normal2.x, normal2.y, normal2.z);
            // face avant
            step.vertex(-width/2, y, z, 0, 0);
            step.vertex(width/2, y, z, 1, 0);
            step.vertex(width/2, y + stepH, z, 1, 1);
            step.vertex(-width/2, y + stepH, z, 0, 1);

            step.endShape();
            group.addChild(step);
        }

        /* Création des murs latéraux qui plongent dans le sol */
        for (int i = -1; i <= 1; i += 2) { // côté gauche / droit
            for (int s = 0; s < steps; s++) {
                float yTop = -s * stepH;       // sommet du gradin
                float zStart = -s * stepD;     // devant du gradin
                float zEnd = zStart - stepD;   // derrière du gradin

                // On force le mur à plonger dans le sol
                float deepOffset = 200;            // profondeur sous le terrain
                float wallH = yTop - deepOffset;   // hauteur totale du mur

                PShape sideWall = createShape(BOX, 20, wallH, stepD);
                sideWall.setFill(color(100, 100, 110));
                sideWall.textureMode(NORMAL);
                sideWall.setStroke(false);

                // On centre le mur sur sa hauteur totale
                float midY = yTop - wallH / 2;
                float midZ = (zStart + zEnd) / 2;

                sideWall.translate(i * (width/2 + 10), midY, midZ);
                group.addChild(sideWall);
            }
        }

        /* Mur arrière qui plonge dans le sol */
        float backWallH = 400;
        PShape backWall = createShape(BOX, width, backWallH, 20);
        backWall.setFill(color(90, 90, 100));
        backWall.setStroke(false);
        backWall.textureMode(NORMAL);

        // On centre le mur sur sa hauteur pour que le haut soit au niveau du bas des gradins
        backWall.translate(0, height -backWallH/2, -depth - 10);
        group.addChild(backWall);

        // Plateforme haute
        PShape topPlatform = createShape(BOX, width, 10, depth/4);
        topPlatform.setFill(color(120));
        topPlatform.textureMode(NORMAL);
        topPlatform.translate(0, -height, -depth);
        group.addChild(topPlatform);

        // toit
        float roofHeight = height + 80;
        float roofFrontY = -height - 50;  // sommet devant (au-dessus gradin devant)
        float roofBackY  = -height - 10;  // sommet arrière un peu plus haut

        PShape roof = createShape();
        roof.beginShape(QUADS);
        roof.fill(60);
        roof.noStroke();
        roof.textureMode(NORMAL);
        // Le toit part légèrement plus bas et remonte vers l'avant
        roof.vertex(-width/2, roofFrontY, 20);   // avant gauche
        roof.vertex(width/2, roofFrontY, 20);    // avant droite
        roof.vertex(width/2, roofBackY, -depth); // arrière droite
        roof.vertex(-width/2, roofBackY, -depth); // arrière gauche

        roof.endShape();
        group.addChild(roof);
        // Piliers pour le toit
        for (int i = -1; i <= 1; i += 2) {
            PShape pillar = 
            createShape(BOX, 5, 
                        (roofFrontY + roofBackY)/2.4, /* ce 2.4 est du tatonnage */
                        10
            );
            pillar.setFill(color(80));
            pillar.translate(i * width/2, -roofHeight/2, -depth/3);
            pillar.setStroke(false);
            group.addChild(pillar);
        }

        return group;
    }

    private void loadCrowdAnimated() {
        pplPerRowList = new int[steps];
        for (int i = 0; i < steps; i++) {
            int peoplePerRow = (int)random(10, 26);
            pplPerRowList[i] = peoplePerRow;
        }
    }

    // Anime le public avec un léger mouvement vertical pour simuler de la vie 
    void drawCrowdAnimated() {
        // Hauteur et profondeur d'un gradin
        float stepH = height / steps;
        float stepD = depth / steps;

        // On positionne le repère au centre de la tribune et on applique sa rotation
        pushMatrix();
        translate(pos.x, pos.y - 5, pos.z);
        rotateY(rotationY);

        for (int i = 0; i < steps; i++) {
            // nombre aléatoire par rangée
            int peoplePerRow = pplPerRowList[i];

            // Position de base en hauteur et profondeur pour cette rangée
            float baseY = -i * stepH - 10;
            float z = -i * stepD - stepD/2;

            for (int j = 0; j < peoplePerRow; j++) {

                // Position horizontale de la personne dans la rangée
                float x = map(j, 0, peoplePerRow-1, -width/2 + 20, width/2 - 20);

                // animation verticale (effet vivant)
                float animY = baseY + sin(frameCount * 0.1 + j + i) * 3;

                pushMatrix();
                translate(x, animY, z);

                // couleur dynamique
                fill(
                    150 + 100*sin(j), // variation selon la position dans la rangée
                    150 + 100*sin(i), // variation selon le gradin
                    150 + 100*cos(j) // variation alternative pour créer du relief
                );
                noStroke();
                // Taille de la personne variable pour plus de réalisme
                float size = 20 + abs(sin(j * 3.1 + i)) * 4;

                box(12, size, 12);
                // On revient au repère du gradin pour la prochaine personne
                popMatrix();
                if (i == steps-1 && j == peoplePerRow/2) {
                    /*pushMatrix();
                    translate(0, baseY-20, z+200);
                    sphere(20);
                    popMatrix();*/
                    PointForShaders.set(0.0, baseY-20, z+200);
                }
            }
        }

        // On revient au repère global après avoir dessiné tout le public
        popMatrix();
    }

    void draw() {
        pushMatrix();

        translate(pos.x, pos.y - 5, pos.z);
        rotateY(rotationY);

        // if (isNight) tint(120,120,160);
        // else noTint();

        shape(tribuneShape);

        popMatrix();

        drawCrowdAnimated();
    }
}

class TribunesManager {
    ArrayList<Tribune> tribunes = new ArrayList<Tribune>();
    ArrayList<PVector> PointsForShaders = new ArrayList<PVector>();

    /**
     * Constructeur du gestionnaire de tribunes
     * 
     * @param track  Référence à la piste pour positionner les tribunes
     * @param terrain Référence au terrain pour ajuster la hauteur
     * @param count  Nombre total de tribunes à placer
     * @param offset Distance latérale par rapport à la piste
     */
    TribunesManager(Track track, Terrain terrain, int count, float offset) {
        // intervalle entre les tribunes sur la piste
        int step = track.getTrackPoints().size() / count;

        // création et positionnement de chaque tribune (face à face)
        for (int i = 0; i < count; i++) {
            int index = i * step;

            // alterner gauche / droite
            float side = (i % 2 == 0) ? offset : -offset;

            tribunes.add(new Tribune(track, terrain, index, side));
        }
    }

    void draw() {
        shader.setup(3);
        for (Tribune t : tribunes) {
            PointsForShaders.add(t.PointForShaders);
            t.draw();
        }
        resetShader();
    }
}