package fr.jonathan.jeuxvr;
import android.app.*;
import android.content.*;
import android.content.res.AssetManager;
import android.os.*;
import java.io.*;
import java.net.*;
import java.util.concurrent.*;

/** Donne au navigateur du casque les fichiers du jeu contenus dans l'application.
 *  L'écoute se limite à l'appareil : rien n'est accessible depuis le réseau. */
public class Serveur extends Service {
    static final int PORT = 8600;
    static volatile boolean pret = false;
    private ServerSocket prise;
    private final ExecutorService fils = Executors.newCachedThreadPool();

    @Override public IBinder onBind(Intent i) { return null; }
    @Override public int onStartCommand(Intent i, int f, int n) {
        if (i != null && "stop".equals(i.getAction())) { stopForeground(true); stopSelf(); return START_NOT_STICKY; }
        PendingIntent retour = PendingIntent.getActivity(this, 0, new Intent(this, Principal.class), 0x04000000);
        startForeground(1, new Notification.Builder(this).setSmallIcon(android.R.drawable.ic_media_play)
            .setContentTitle("Jeux VR").setContentText("Le menu et les jeux sont ouverts").setContentIntent(retour).build());
        if (prise == null) demarrer(getAssets(), PORT);
        return START_NOT_STICKY;
    }
    private void demarrer(final AssetManager a, final int port) {
        fils.execute(new Runnable() { public void run() {
            try {
                ServerSocket p = new ServerSocket();
                prise = p;
                p.setReuseAddress(true);
                p.bind(new InetSocketAddress(InetAddress.getByName("127.0.0.1"), port), 32);
                pret = true;
                while (!p.isClosed()) {
                    final Socket s = p.accept();
                    fils.execute(new Runnable() { public void run() { repondre(a, s); } });
                }
            } catch (IOException e) { pret = false; prise = null; }
        } });
    }
    private static String type(String c) {
        if (c.endsWith(".html")) return "text/html; charset=utf-8";
        if (c.endsWith(".js")) return "text/javascript; charset=utf-8";
        if (c.endsWith(".css")) return "text/css; charset=utf-8";
        if (c.endsWith(".json")) return "application/json; charset=utf-8";
        if (c.endsWith(".woff2")) return "font/woff2";
        if (c.endsWith(".webp")) return "image/webp";
        return "application/octet-stream";
    }
    private static void repondre(AssetManager a, Socket s) {
        try {
            s.setSoTimeout(15000);
            BufferedReader r = new BufferedReader(new InputStreamReader(s.getInputStream(), "ISO-8859-1"));
            String l = r.readLine();
            if (l == null) return;
            String x;
            while ((x = r.readLine()) != null && x.length() > 0) { }
            String[] p = l.split(" ");
            String c = p.length > 1 ? p[1] : "/";
            int q = c.indexOf('?');
            if (q >= 0) c = c.substring(0, q);
            c = URLDecoder.decode(c, "UTF-8");
            if (c.equals("/")) c = "/menu/";
            if (c.endsWith("/")) c += "index.html";
            byte[] d = null;
            if (!c.contains("..")) try {
                InputStream e = a.open("jeu" + c);
                ByteArrayOutputStream t = new ByteArrayOutputStream(1 << 16);
                byte[] b = new byte[65536];
                int n;
                while ((n = e.read(b)) > 0) t.write(b, 0, n);
                e.close();
                d = t.toByteArray();
            } catch (IOException e) { }
            OutputStream o = new BufferedOutputStream(s.getOutputStream(), 65536);
            String t;
            if (d != null) t = "200 OK\r\nContent-Type: " + type(c) + "\r\nCache-Control: no-cache";
            else if (c.endsWith(".html") && c.matches("[/A-Za-z0-9._-]+")) t = "302 Ailleurs\r\nLocation: https://johnmooz.github.io/news" + c;
            else t = "404 Absent";
            o.write(("HTTP/1.1 " + t + "\r\nContent-Length: " + (d == null ? 0 : d.length) + "\r\nConnection: close\r\n\r\n").getBytes("ISO-8859-1"));
            if (d != null && !"HEAD".equals(p[0])) o.write(d);
            o.flush();
        } catch (Exception e) { }
        finally { try { s.close(); } catch (IOException e) { } }
    }
    @Override public void onDestroy() {
        pret = false;
        try { if (prise != null) prise.close(); } catch (IOException e) { }
        prise = null;
        fils.shutdownNow();
        super.onDestroy();
    }
}
