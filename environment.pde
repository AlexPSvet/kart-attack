class Environment {

    private PImage envTexture;
    private PShape env;
    private PImage groundTex;
    private float length = 4000;

    public Environment() {
        envTexture = loadImage("ressources/desert.png");
        build(); // construits les faces du cube pour l'environnement
    }

    public void build() {
        env = createShape(GROUP);

        textureMode(NORMAL); // obligatoire pour utiliser u,v de 0 à 1

        int faceWidth  = envTexture.width / 4;
        int faceHeight = envTexture.height / 3;

        // Extraire chaque face
        PImage topImg = envTexture.get(faceWidth, 0, faceWidth, faceHeight);
        PImage bottomImg = envTexture.get(faceWidth, 2*faceHeight, faceWidth, faceHeight);
        PImage leftImg = envTexture.get(0, faceHeight, faceWidth, faceHeight);
        PImage frontImg = envTexture.get(faceWidth, faceHeight, faceWidth, faceHeight);
        PImage rightImg = envTexture.get(2*faceWidth, faceHeight, faceWidth, faceHeight);
        PImage backImg = envTexture.get(3*faceWidth, faceHeight, faceWidth, faceHeight);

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
    }

    public void draw(PVector posCam) {
        /* dessin des montagnes dans le fond */
        hint(DISABLE_DEPTH_TEST); // sinon on ne les voit pas
        pushMatrix();
        // on place l'environnement par rapport à la caméra
        translate(posCam.x, posCam.y, posCam.z);
        shape(env);
        popMatrix();
        hint(ENABLE_DEPTH_TEST);

        /* dessin du sol physique */
        pushMatrix();

        translate(0, 0, 0); // au même niveau que la voiture
        rotateX(HALF_PI);
        noStroke();
        textureMode(NORMAL);
        float size = 10000; // taille du sol physique
        
        beginShape();
        texture(groundTex);
        vertex(-size, -size, 0, 0, 0);
        vertex(size, -size, 0, 1, 0);
        vertex(size, size, 0, 1, 1);
        vertex(-size, size, 0, 0, 1);
        endShape();

        popMatrix();
    }
}