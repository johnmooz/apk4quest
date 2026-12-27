package fr.jonathan.resourcewar;
import java.io.*;
import java.net.*;
import java.util.concurrent.*;

/** Donne à la page les fichiers du jeu contenus dans l'application. L'écoute se limite à l'appareil. */
public class Serveur implements Runnable {
    public interface Source { InputStream ouvrir(String chemin) throws IOException; }
    private static final int PORT = 8720;
    public final int port;
    private final ServerSocket prise;
    private final Source source;
    private final ExecutorService fils = Executors.newCachedThreadPool();

    public Serveur(Source s) {
        source = s;
        ServerSocket p = null;
        int n = PORT;
        // toujours le même port si possible : les sauvegardes sont rangées par adresse
        try {
            InetAddress ici = InetAddress.getByName("127.0.0.1");
            for (int i = 0; p == null && i < 20; i++) {
                ServerSocket q = new ServerSocket();
                try { q.setReuseAddress(true); q.bind(new InetSocketAddress(ici, PORT + i), 128); p = q; n = PORT + i; } catch (IOException e) { q.close(); }
            }
        } catch (IOException e) { }
        if (p == null) throw new RuntimeException("aucun port libre");
        prise = p; port = n;
        Thread t = new Thread(this, "serveur"); t.setDaemon(true); t.start();
    }
    public void run() {
        while (true) try {
            final Socket s = prise.accept();
            fils.execute(new Runnable() { public void run() { servir(s); } });
        } catch (IOException e) { if (prise.isClosed()) return; }
    }
    static String type(String c) {
        String x = c.substring(c.lastIndexOf('.') + 1);
        switch (x) {
            case "html": return "text/html; charset=utf-8";
            case "js": case "mjs": return "text/javascript; charset=utf-8";
            case "css": return "text/css; charset=utf-8";
            case "json": return "application/json; charset=utf-8";
            case "wasm": return "application/wasm";
            case "woff2": return "font/woff2";
            case "webp": case "avif": case "png": return "image/" + x;
            case "jpg": return "image/jpeg";
            case "svg": return "image/svg+xml";
            case "ogg": return "audio/ogg";
        }
        return "application/octet-stream";
    }
    private void servir(Socket s) {
        try {
            s.setSoTimeout(15000); s.setTcpNoDelay(true);
            BufferedReader r = new BufferedReader(new InputStreamReader(s.getInputStream(), "ISO-8859-1"));
            OutputStream o = new BufferedOutputStream(s.getOutputStream(), 65536);
            String l;
            // connexion gardée ouverte : des centaines de petits fichiers sont lus au lancement
            while ((l = r.readLine()) != null) {
                String x; boolean fin = false;
                while ((x = r.readLine()) != null && x.length() > 0) if (x.equalsIgnoreCase("connection: close")) fin = true;
                String[] p = l.split(" ");
                if (p.length < 2 || !p[0].equals("GET") && !p[0].equals("HEAD")) break;
                String c = p[1]; int q = c.indexOf('?');
                if (q >= 0) c = c.substring(0, q);
                c = URLDecoder.decode(c, "UTF-8");
                if (c.equals("/")) c = "/index.html";
                byte[] d = null;
                if (!c.contains("..")) try {
                    InputStream e = source.ouvrir(c);
                    try {
                        ByteArrayOutputStream t = new ByteArrayOutputStream(Math.max(8192, e.available()));
                        byte[] b = new byte[65536]; int n;
                        while ((n = e.read(b)) > 0) t.write(b, 0, n);
                        d = t.toByteArray();
                    } finally { e.close(); }
                } catch (IOException e) { }
                o.write(((d == null ? "HTTP/1.1 404 Absent" : "HTTP/1.1 200 OK\r\nContent-Type: " + type(c) + "\r\nCache-Control: no-cache")
                    + "\r\nContent-Length: " + (d == null ? 0 : d.length) + "\r\nConnection: " + (fin ? "close" : "keep-alive") + "\r\n\r\n").getBytes("ISO-8859-1"));
                if (d != null && !p[0].equals("HEAD")) o.write(d);
                o.flush();
                if (fin) break;
            }
        } catch (Exception e) { }
        finally { try { s.close(); } catch (IOException e) { } }
    }
}
