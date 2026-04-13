class Track {
    private ArrayList<PVector> points;
    private ArrayList<PVector> trackPoints; 
    private PShape trackShapeDay;
    private PShape trackShapeNight;

    private PImage trackTexDay;
    private PImage trackTexNight;
    private float trackTexWide = 4.0;
    private int texHeight = 200;
    private int texWidth = 200;

    private float trackWidth;
    private int segments = 300;
    private Terrain terrain; // Reference to terrain for height adjustment
    private float heightOffset = -50; // Offset above terrain - negative Y is up

    boolean useBezier;

    public Track(ArrayList<PVector> points, float width, Terrain terrain, boolean useBezier) {
        this.points = points;
        trackWidth = width;
        this.terrain = terrain;
        trackPoints = new ArrayList<PVector>();
        trackTexDay = buildTex(texWidth, texHeight, false);
        trackTexNight = buildTex(texWidth, texHeight, true);
        if (useBezier) {
            trackShapeDay = build_trackShape2(trackTexDay);
            trackShapeNight = build_trackShape2(trackTexNight);
        } else {
            trackShapeDay = build_trackShape(trackTexDay);
            trackShapeNight = build_trackShape(trackTexNight);
        }
    }

    public float getTrackWidth() { return trackWidth; }

    public PImage buildTex(int w, int h, boolean isNight) {
        PImage tx = createImage(w, h, RGB);
        int sideColor;
        int asphaltColor = 50; // gris de l'asphalt
        int sections = 8;  // nombre de sections dans un segment de route
        int sideWidth = 15; // sideWidth = largeur des bords du circuit 
        tx.loadPixels();
        for (int j = 0; j < h; j++) {
            /** On définit la couleur alternée selon la ligne 'j'
                On divise h = longueur d'un segment de route, en sections  
                alternance : naturellement h/sections donne la hauteur d'une section
                et on a que j/(h/sections) donne alors la section dans laquelle on se
                trouve, puis le modulo permet de prendre la parité pour avoir la couleur du côté.
                l'expression en dessous est totalement équivalente avec un peu de maths, juste plus
                simple à lire.
            */
            int alternance = (j*sections/h) % 2; 
            if (isNight) {
                // globalement on fait une couleur plus sombre
                sideColor = (alternance == 0) ? color(100, 0, 0) : color(95);
            } else {
                sideColor = (alternance == 0) ? color(255, 0, 0) : color(255, 255, 255);
            }
            for (int i = 0; i < w; i++) {
                if (i < sideWidth || i >= w - sideWidth) { 
                    // Bord gauche et droit qui alterne
                    tx.pixels[j * w + i] = sideColor; 
                } else {
                    // Milieu (bitume gris)
                    if (isNight) {
                        asphaltColor = 45;
                    }
                    tx.pixels[j * w + i] = color(asphaltColor); 
                }
            }
        }
        tx.updatePixels();
        return tx;
    }


    /** Construit le circuit selon les points de contrôle donnés à la construction.
        On choisit TRIANGLE_STRIP pour les deux raisons suivantes: 
            - TRIANGLES n'est pas très efficace en terme de mémoire, et en terme de lecture, avec une arête commune 
              on envoie deux fois les mêmes points un peu lourdement (personnellement j'ai du mal à le lire avec triangles à postériori)
              et avec un dessin je trouve que TRIANGLE_STRIP ne nécessite que n+2 points alors que TRIANGLES en a besoin de 3n
            - QUADS c'est deux triangles en réalité, donc même si c'est que quatre points à donner, le découpage
              interne (très probablement arbitraire) fait par la machine peut être étrange en 3D.
    * version de build_trackShape() avec curvePoint permettant d'éviter un effet d'escalier */
    public PShape build_trackShape(PImage tex) {
        int n = points.size();
        PVector vec_sky = new PVector(0, 1, 0);

        PShape trackShape = createShape();
        trackShape.beginShape(TRIANGLE_STRIP);
        trackShape.noStroke();
        trackShape.texture(tex);
        textureWrap(REPEAT);
        trackShape.textureMode(NORMAL);

        int subDivisions = 3;

        for (int i = 0; i < n; i++) {
            PVector p0 = points.get((n+i-1) % n);
            PVector p1 = points.get((i) % n);
            PVector p2 = points.get((i + 1) % n);
            PVector p3 = points.get((i + 2) % n);

            for (int s = 0; s < segments; s++) {
                float t = s / (float)segments;

                for (int ss = 0; ss < subDivisions; ss++) {
                    float tt = t + ss / (float)(segments * subDivisions);
                    float x = curvePoint(p0.x, p1.x, p2.x, p3.x, tt);
                    float y = curvePoint(p0.y, p1.y, p2.y, p3.y, tt);
                    float z = curvePoint(p0.z, p1.z, p2.z, p3.z, tt);

                    if (terrain != null) {
                        float terrainHeight = terrain.getHeightAt(x, z);
                        float targetY = terrainHeight + heightOffset;
                        if (!trackPoints.isEmpty()) {
                            y = lerp(trackPoints.get(trackPoints.size() - 1).y, targetY, 0.5f);
                        } else {
                            y = targetY;
                        }
                    }

                    PVector pos = new PVector(x, y, z);
                    trackPoints.add(pos);

                    // Tangent vector (forward direction)
                    float dirx = curveTangent(p0.x, p1.x, p2.x, p3.x, tt);
                    float diry = curveTangent(p0.y, p1.y, p2.y, p3.y, tt);
                    float dirz = curveTangent(p0.z, p1.z, p2.z, p3.z, tt);
                    PVector tangent = new PVector(dirx, diry, dirz).normalize();

                    // Perpendicular vector (lateral direction - left to right)
                    PVector perp = tangent.cross(vec_sky).normalize();
                    perp.mult(trackWidth / 2.0f);

                    PVector vLeft = PVector.add(pos, perp);
                    PVector vRight = PVector.sub(pos, perp);

                    float vTex = (i + tt) * trackTexWide;

                    PVector normal = tangent.cross(perp).normalize();
                    
                    // S'assurer que la normale pointe vers le haut
                    if (normal.y > 0) {
                        normal.mult(-1);
                    }

                    trackShape.normal(normal.x, normal.y, normal.z);
                    trackShape.vertex(vLeft.x, vLeft.y, vLeft.z, 0, vTex);
                    trackShape.normal(normal.x, normal.y, normal.z);
                    trackShape.vertex(vRight.x, vRight.y, vRight.z, 1, vTex);
                }
            }
        }

        trackShape.endShape();
        return trackShape;
    }

    /** version avec Bézier */
    public PShape build_trackShape2(PImage tex) {
        int n = points.size();
        PVector vec_sky = new PVector(0, -1, 0);

        PShape trackShape = createShape();
        trackShape.beginShape(TRIANGLE_STRIP);
        trackShape.noStroke();
        trackShape.texture(tex);
        textureWrap(REPEAT);
        trackShape.textureMode(NORMAL);

        for (int i = 0; i < n; i+=3) {
            PVector p0 = points.get(i % n);
            PVector p1 = points.get((i+1) % n);
            PVector p2 = points.get((i + 2) % n);
            PVector p3 = points.get((i + 3) % n);

            for (int s = 0; s < segments; s++) {
                float t = s / (float)segments;

                float x = bezierPoint(p0.x, p1.x, p2.x, p3.x, t);
                float y = bezierPoint(p0.y, p1.y, p2.y, p3.y, t);
                float z = bezierPoint(p0.z, p1.z, p2.z, p3.z, t);

                // Ajuster la hauteur par rapport au terrain
                if (terrain != null) {
                    float terrainHeight = terrain.getHeightAt(x, z);
                    float targetY = terrainHeight + heightOffset;
                    if (!trackPoints.isEmpty()) {
                        y = lerp(trackPoints.get(trackPoints.size() - 1).y, targetY, 0.5f);
                    } else {
                        y = targetY;
                    }
                }

                PVector pos = new PVector(x, y, z);
                trackPoints.add(pos);

                // Vecteur directeur (tangente)
                float dirx = bezierTangent(p0.x, p1.x, p2.x, p3.x, t);
                float diry = bezierTangent(p0.y, p1.y, p2.y, p3.y, t);
                float dirz = bezierTangent(p0.z, p1.z, p2.z, p3.z, t);
                PVector dir = new PVector(dirx, diry, dirz);
                dir.normalize();

                // Vecteur perpendiculaire pour la largeur
                PVector perp = dir.cross(vec_sky);
                perp.normalize();
                perp.mult(trackWidth / 2.0f);

                PVector vLeft = PVector.add(pos, perp);
                PVector vRight = PVector.sub(pos, perp);

                PVector normal = dir.cross(perp.copy().normalize());
                normal.normalize();
                
                // S'assurer que la normale pointe vers le haut
                if (normal.y > 0) {
                    normal.mult(-1);
                }

                float vTex = (i/3.0f + t) * trackTexWide;

                // Appliquer la normale aux deux vertices
                trackShape.normal(normal.x, normal.y, normal.z);
                trackShape.vertex(vLeft.x, vLeft.y, vLeft.z, 0, vTex);
                
                trackShape.normal(normal.x, normal.y, normal.z);
                trackShape.vertex(vRight.x, vRight.y, vRight.z, 1, vTex);
            }
        }

        trackShape.endShape();
        return trackShape;
    }

    public void draw() {
        pushMatrix();
        shader.setup(1, true);
        if (isNight) {
            shape(trackShapeNight);
        } else {
            shape(trackShapeDay);
        }
        resetShader();
        popMatrix();
    }
    
    public ArrayList<PVector> getTrackPoints() {
        return trackPoints;
    }

    public PVector[] getFrameAt(int index) {
        int n = trackPoints.size();

        PVector p = trackPoints.get(index % n);
        PVector next = trackPoints.get((index + 1) % n);

        // direction de la route
        PVector dir = PVector.sub(next, p).normalize();

        // vecteur perpendiculaire (droite/gauche)
        PVector normal = dir.cross(new PVector(0, 1, 0)).normalize();

        return new PVector[]{p, dir, normal};
    }
}

/** pour les tests de construction de circuit
*/
ArrayList<PVector> buildCircularTrack(float radius, int numPoints) {
    ArrayList<PVector> points = new ArrayList<PVector>();
    for (int i = 0; i < numPoints; i++) {
        float angle = TWO_PI * i / numPoints;
        float x = radius * cos(angle);
        float y = (sin(angle) + 1) * 25;
        float z = radius * sin(angle);
        points.add(new PVector(x, y, z)); // piste 3d circulaire
    }
    return points;
}

ArrayList<PVector> build3DTrack() {
    ArrayList<PVector> points = new ArrayList<PVector>();
    // PVector(x, altitude, z)
    /*
    points.add(new PVector(0, -190, 0));
    points.add(new PVector(400, -150, 50));
    points.add(new PVector(800, 0, 300));
    points.add(new PVector(600, -100, 600));
    points.add(new PVector(200, -300, 800));
    points.add(new PVector(-200, -200, 400));
    */
    points.add(new PVector(0, -190, 0));
    points.add(new PVector(200, -170, 50));
    points.add(new PVector(400, -150, 100));
    points.add(new PVector(600, -50, 200));
    points.add(new PVector(800, 0, 300));

    points.add(new PVector(900, -50, 450));
    points.add(new PVector(800, -100, 600));
    points.add(new PVector(700, -150, 700));
    points.add(new PVector(600, -100, 800));

    points.add(new PVector(400, -200, 900));
    points.add(new PVector(200, -300, 800));
    points.add(new PVector(0, -250, 700));

    points.add(new PVector(-200, -200, 600));
    points.add(new PVector(-400, -150, 500));
    points.add(new PVector(-500, -100, 400));

    points.add(new PVector(-400, -150, 250));
    points.add(new PVector(-300, -200, 150));
    points.add(new PVector(-200, -220, 50));

    // Nurburging 
    /*
    points.add(new PVector(0, -150, 0));       
    points.add(new PVector(100, -140, 50));    
    points.add(new PVector(250, -160, 150));   

    points.add(new PVector(500, -200, 250));   
    points.add(new PVector(700, -220, 450));  
    points.add(new PVector(850, -180, 600));  

    points.add(new PVector(800, -100, 800));
    points.add(new PVector(700, -50, 1000));
    points.add(new PVector(550, -20, 1200));
    points.add(new PVector(400, 50, 1400));
    points.add(new PVector(200, 80, 1500));

    points.add(new PVector(0, 30, 1600));
    points.add(new PVector(-200, -100, 1550));
    points.add(new PVector(-400, -250, 1400));

    points.add(new PVector(-550, -350, 1200));
    points.add(new PVector(-600, -380, 1000));
    points.add(new PVector(-500, -450, 850));

    points.add(new PVector(-300, -350, 700));
    points.add(new PVector(-150, -300, 600));
    points.add(new PVector(-50, -250, 450));

    points.add(new PVector(-100, -200, 200));
    points.add(new PVector(-75, -175, 100));*/

    for (PVector p : points) {
        p.mult(5);
    }
    return points;
}

ArrayList<PVector> build1stTrack() {
    ArrayList<PVector> points = new ArrayList<PVector>();
    points.add(new PVector(0, 0, 0));
    points.add(new PVector(445, 0, -200));
    points.add(new PVector(550, 0, -300));
    points.add(new PVector(590, 0, -420));
    points.add(new PVector(600, 0, -600));
    points.add(new PVector(700, 0, -625));

    points.add(new PVector(1000, 0, -700));
    points.add(new PVector(1050, 0, -780));
    points.add(new PVector(1100, 0, -825));
    points.add(new PVector(1050, 0, -900));
    points.add(new PVector(1010, 0, -990));

    points.add(new PVector(400, 0, -1400));
    points.add(new PVector(250, 0, -1550));
    points.add(new PVector(100, 0, -1750));

    points.add(new PVector(-90, 0, -2190));
    points.add(new PVector(-110, 0, -2300));
    points.add(new PVector(-125, 0, -2350));
    points.add(new PVector(-175, 0, -2300));
    points.add(new PVector(-210, 0, -2200));

    points.add(new PVector(-325, 0, -1900));
    points.add(new PVector(-375, 0, -1800));
    points.add(new PVector(-320, 0, -1710));
    points.add(new PVector(-310, 0, -1625));
    points.add(new PVector(-290, 0, -1500));

    points.add(new PVector(-590, 0, 0));
    points.add(new PVector(-600, 0, 100));
    points.add(new PVector(-650, 0, 150));

    points.add(new PVector(-950, 0, 375));
    points.add(new PVector(-1025, 0, 390));
    points.add(new PVector(-1075, 0, 375));

    points.add(new PVector(-1150, 0, 370));
    points.add(new PVector(-1270, 0, 390));
    points.add(new PVector(-1325, 0, 500));
    points.add(new PVector(-1390, 0, 640));
    points.add(new PVector(-1410, 0, 975));
    points.add(new PVector(-1325, 0, 1200));
    points.add(new PVector(-1130, 0, 1300));
    points.add(new PVector(-900, 0, 1330));
    points.add(new PVector(-800, 0, 1330));
    points.add(new PVector(-680, 0, 1300));

    points.add(new PVector(190, 0, 900));

    points.add(new PVector(1050, 0, -175));
    points.add(new PVector(1090, 0, -210));
    points.add(new PVector(1025, 0, -300));

    points.add(new PVector(700, 0, -200));
    points.add(new PVector(600, 0, -50));
    points.add(new PVector(500, 0, 75));

    points.add(new PVector(-300, 0, 510));
    points.add(new PVector(-350, 0, 620));
    points.add(new PVector(-375, 0, 775));
    points.add(new PVector(-400, 0, 800));

    points.add(new PVector(-880, 0, 1000));
    points.add(new PVector(-950, 0, 990));
    points.add(new PVector(-1050, 0, 850));
    points.add(new PVector(-1010, 0, 700));
    points.add(new PVector(-990, 0, 600));
    points.add(new PVector(-925, 0, 610));
    points.add(new PVector(-850, 0, 680));
    points.add(new PVector(-775, 0, 700));
    points.add(new PVector(-750, 0, 650));
    points.add(new PVector(-650, 0, 590));

    points.add(new PVector(-300, 0, 200));
    points.add(new PVector(0,0,0));

    for (PVector p : points) {
        p.mult(4);
    }

    return points;
}

ArrayList<PVector> build1stTrackcurvePoint() {
    ArrayList<PVector> points = new ArrayList<PVector>();
    
    points.add(new PVector(0, 0, 0));
    points.add(new PVector(450, 0, -200));
    points.add(new PVector(650, 0, -600)); 
    
    points.add(new PVector(1000, 0, -750));
    points.add(new PVector(1150, 0, -850)); 
    points.add(new PVector(1000, 0, -1100));
    
    points.add(new PVector(300, 0, -1600));
    
    points.add(new PVector(-100, 0, -2200)); 
    points.add(new PVector(-250, 0, -2450)); 
    points.add(new PVector(-400, 0, -2200)); 

    points.add(new PVector(-350, 0, -1700));
    points.add(new PVector(-600, 0, 0));

    points.add(new PVector(-900, 0, 350));
    points.add(new PVector(-1400, 0, 800)); 
    points.add(new PVector(-1200, 0, 1300));
    points.add(new PVector(-700, 0, 1200));
    
    points.add(new PVector(200, 0, 900));
    points.add(new PVector(1050, 0, -250));
    points.add(new PVector(600, 0, 0));

    points.add(new PVector(-350, 0, 650));
    points.add(new PVector(-1000, 0, 850));
    points.add(new PVector(-850, 0, 600));

    points.add(new PVector(-300, 0, 200));

    // Mise à l'échelle
    for (PVector p : points) {
        p.mult(4);
    }

    return points;
}