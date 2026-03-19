class Track {
    private ArrayList<PVector> Points;
    private PShape trackShape;
    private PImage trackTex;
    private int trackWidth;
    private int segments = 50;

    public Track(ArrayList<PVector> points, int width) {
        Points = points;
        trackWidth = width;
        trackTex = buildTex(200, 200);
        build_trackShape();
    }

    public PImage buildTex(int w, int h) {
        PImage tx = createImage(w, h, RGB);
        tx.loadPixels();
        for (int j = 0; j < h; j++) {
            // On définit la couleur alternée selon la ligne 'j'
            // On divise h en sections (par exemple 4 sections)
            int sections = 4;
            int sideWidth = 15;
            int alternance = (j / (h/4)) % 2; 
            int sideColor = (alternance == 0) ? color(255, 0, 0) : color(255, 255, 255);
            for (int i = 0; i < w; i++) {
                if (i < sideWidth || i >= w - sideWidth) { 
                    // Bord gauche (alterné)
                    tx.pixels[j * w + i] = sideColor; 
                } else {
                    // Milieu (bitume gris)
                    tx.pixels[j * w + i] = color(50); 
                }
            }
        }
        tx.updatePixels();
        return tx;
    }

    public void build_trackShape() {
        int n = Points.size();
        trackShape = createShape(GROUP);
        textureMode(NORMAL);
        for (int i = 0; i < n ; i++) {
            PVector p0 = Points.get(i%n);
            PVector p1 = Points.get((i+1)%n);
            PVector p2 = Points.get((i+2)%n);
            PVector p3 = Points.get((i+3)%n);

            for (int s = 0; s < segments; s++) {
                float t0 = s/(float)segments;
                float t1 = (s+1)/(float)segments;
                // Points sur la courbe de Bézier
                PVector pt0 = new PVector(bezierPoint(p0.x, p1.x, p2.x, p3.x, t0), 0, bezierPoint(p0.y, p1.y, p2.y, p3.y, t0));
                PVector pt1 = new PVector(bezierPoint(p0.x, p1.x, p2.x, p3.x, t1), 0, bezierPoint(p0.y, p1.y, p2.y, p3.y, t1));
            
                // vecteur perpendiculaire pour la largeur de la piste (technique du prof)
                PVector dir = PVector.sub(pt1, pt0).normalize();
                PVector perp = new PVector(-dir.z, 0, dir.x).mult(trackWidth/2);

                // pour les triangles
                PVector v0 = PVector.add(pt0, perp);
                PVector v1 = PVector.sub(pt0, perp);
                PVector v2 = PVector.sub(pt1, perp);
                PVector v3 = PVector.add(pt1, perp);

                PShape triangles = createShape();
                triangles.beginShape(TRIANGLES);
                // on fait avec deux triangles (quad faisait un résultat étrange, peut être qu'on y reviendra)
                triangles.noStroke();
                triangles.texture(trackTex);
                triangles.vertex(v0.x, v0.y, v0.z, 0, 0);
                triangles.vertex(v1.x, v1.y, v1.z, 1, 0);
                triangles.vertex(v2.x, v2.y, v2.z, 1, 1);

                triangles.vertex(v0.x, v0.y, v0.z, 0, 0);
                triangles.vertex(v2.x, v2.y, v2.z, 1, 1);
                triangles.vertex(v3.x, v3.y, v3.z, 0, 1);

                triangles.endShape();
                trackShape.addChild(triangles);
            }
        }
    }

    public void draw() {
        pushMatrix();
        translate(0, -5, 0);
        shape(trackShape);
        popMatrix();
    }
}

ArrayList<PVector> buildCircularTrack(float radius, int numPoints) {
    ArrayList<PVector> points = new ArrayList<PVector>();
    for (int i = 0; i < numPoints; i++) {
        float angle = TWO_PI * i / numPoints;
        float x = radius * cos(angle);
        float y = radius * sin(angle);
        points.add(new PVector(x, y, 0)); // piste plate en 2D
    }
    return points;
}


