class MiniMap {
    float size;      // taille de la mini-map
    float padding;   // distance depuis le coin haut-gauche
    Terrain terrain;
    PVector[] playerPos;
    float[] playerAngle; // orientation de la voiture en radians

    MiniMap(Terrain terrain, float size, float padding) {
        this.terrain = terrain;
        this.size = size;
        this.padding = padding;
        playerPos = new PVector[2];
        playerAngle = new float[2];
    }

    void setPlayer(PVector pos, float angle, int index) {
        this.playerPos[index] = pos;
        this.playerAngle[index] = angle;
    }

    void draw(ArrayList<PVector> roadPoints, float trackWidth) {
        // 2D overlay
        hint(DISABLE_DEPTH_TEST);
        noLights();
        pushMatrix();
        translate(padding + size/2, padding + size/2); // placer en haut à gauche

        // Dessiner le terrain
        fill(50, 50, 50, 200);
        noStroke();
        for (int y = 0; y < terrain.rows; y += 4) {
            for (int x = 0; x < terrain.cols; x += 4) {
                float px = map(x * terrain.scl - terrain.w/2, -terrain.w/2, terrain.w/2, -size/2, size/2);
                float pz = map(y * terrain.scl - terrain.h/2, -terrain.h/2, terrain.h/2, -size/2, size/2);
                ellipse(px, pz, 2, 2);
            }
        }

        // Dessiner la route avec sa largeur
        noStroke();
        if (isNight) {
            fill(20, 20, 40, 220); // route nuit (bleutée sombre)
        } else {
            fill(50, 50, 50, 200); // route jour
        }
        for (int i = 0; i < roadPoints.size() - 1; i++) {
            PVector p1 = roadPoints.get(i);
            PVector p2 = roadPoints.get(i + 1);

            // vecteur direction
            PVector dir = PVector.sub(p2, p1).normalize();
            PVector up = new PVector(0, 1, 0);
            PVector right = dir.cross(up).normalize().mult(trackWidth/2);

            // coins du quad de la route
            PVector p1Left = PVector.add(p1, right);
            PVector p1Right = PVector.sub(p1, right);
            PVector p2Left = PVector.add(p2, right);
            PVector p2Right = PVector.sub(p2, right);

            // mapper les positions sur la mini-map
            float x1L = map(p1Left.x, -terrain.w/2, terrain.w/2, -size/2, size/2);
            float z1L = map(p1Left.z, -terrain.h/2, terrain.h/2, -size/2, size/2);

            float x1R = map(p1Right.x, -terrain.w/2, terrain.w/2, -size/2, size/2);
            float z1R = map(p1Right.z, -terrain.h/2, terrain.h/2, -size/2, size/2);

            float x2L = map(p2Left.x, -terrain.w/2, terrain.w/2, -size/2, size/2);
            float z2L = map(p2Left.z, -terrain.h/2, terrain.h/2, -size/2, size/2);

            float x2R = map(p2Right.x, -terrain.w/2, terrain.w/2, -size/2, size/2);
            float z2R = map(p2Right.z, -terrain.h/2, terrain.h/2, -size/2, size/2);

            beginShape(QUADS);
            vertex(x1L, z1L);
            vertex(x1R, z1R);
            vertex(x2R, z2R);
            vertex(x2L, z2L);
            endShape();
        }

        // Dessiner la voiture du joueur
        for (int i = 0; menu.freddyEnabled ? i < 1 : i < playerPos.length; i++) {
            pushMatrix();
            PVector pos = playerPos[i];
            float carX = map(pos.x, -terrain.w/2, terrain.w/2, -size/2, size/2);
            float carZ = map(pos.z, -terrain.h/2, terrain.h/2, -size/2, size/2);
            translate(carX, carZ);
            rotate(-playerAngle[i]); // orientation
            // si c'est pas un bot alors flèche verte sinon flèche rouge
            int arrow_color =  (i != 0) ? color(255, 0, 0) : color(0, 255, 0); 
            fill(arrow_color);
            noStroke();
            triangle(-5, -8, 5, -8, 0, 8);
            popMatrix();
        }

        popMatrix();
        hint(ENABLE_DEPTH_TEST);
    }
}