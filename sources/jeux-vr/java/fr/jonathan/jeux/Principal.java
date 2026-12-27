package fr.jonathan.jeux;
import android.app.*;
import android.content.*;
import android.content.pm.PackageManager;
import android.graphics.*;
import android.net.Uri;
import android.os.*;
import android.view.*;
import android.webkit.*;
import android.widget.*;
import java.net.*;

/** Ouvre le jeu dans le navigateur du casque, seul capable d'afficher la réalité virtuelle d'une page web.
 *  Avec internet : la page en ligne (records, parties gardées, dernière version).
 *  Sans internet : la copie du jeu contenue dans l'application, servie par Serveur.
 *  Sur un téléphone Android : le jeu s'affiche dans l'application, en plein écran. */
public class Principal extends Activity {
    private static final String NAV = "com.oculus.browser", SITE = "https://johnmooz.github.io/news/";
    private static final int FOND = 0xff1b1730, SABLE = 0xfff2b566, DOUX = 0xffbfb4d8;
    private final Handler h = new Handler();
    private WebView vue;
    private TextView etat;
    private boolean casque;
    private String nom, page;
    private int port;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        Bundle m = infos(this);
        nom = m.getString("jeu.nom"); page = m.getString("jeu.page"); port = m.getInt("jeu.port");
        startService(new Intent(this, Serveur.class));
        try { getPackageManager().getPackageInfo(NAV, 0); casque = true; } catch (PackageManager.NameNotFoundException e) { casque = false; }
        if (casque) accueil(); else telephone();
        if (b == null || !casque) choisir();
    }
    static Bundle infos(Context c) {
        try { return c.getPackageManager().getApplicationInfo(c.getPackageName(), PackageManager.GET_META_DATA).metaData; }
        catch (PackageManager.NameNotFoundException e) { throw new RuntimeException(e); }
    }
    /** Essaie la page en ligne ; si elle ne répond pas, prend la copie de l'application. */
    private void choisir() {
        dire("Recherche d'internet…");
        new Thread(new Runnable() { public void run() {
            boolean ok = false;
            try {
                HttpURLConnection c = (HttpURLConnection) new URL(SITE + page).openConnection();
                c.setRequestMethod("HEAD"); c.setConnectTimeout(3500); c.setReadTimeout(3500);
                ok = c.getResponseCode() == 200 && c.getURL().getHost().equals("johnmooz.github.io");
                c.disconnect();
            } catch (Exception e) { }
            final boolean enLigne = ok;
            h.post(new Runnable() { public void run() { if (isFinishing()) return; if (enLigne) enLigne(); else local(); } });
        } }).start();
    }
    private void enLigne() { dire("Version en ligne ouverte."); ouvrir(SITE + page); }
    private void local() {
        startService(new Intent(this, Serveur.class));
        h.postDelayed(new Runnable() { int n = 0; public void run() {
            if (isFinishing()) return;
            if (Serveur.pret) { dire("Version sans internet ouverte."); ouvrir("http://localhost:" + port + "/"); }
            else if (n++ < 60) h.postDelayed(this, 150);
            else dire("Le jeu n'a pas pu démarrer. Ferme l'application puis relance-la.");
        } }, 100);
    }
    private void ouvrir(String adr) {
        if (vue != null) { vue.loadUrl(adr); return; }
        Intent i = new Intent(Intent.ACTION_VIEW, Uri.parse(adr)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try { startActivity(new Intent(i).setPackage(NAV)); }
        catch (ActivityNotFoundException e) {
            try { startActivity(i); } catch (ActivityNotFoundException x) { dire("Aucun navigateur trouvé. Ouvre " + adr); }
        }
    }
    private void dire(String t) { if (etat != null) etat.setText(t); }

    private TextView texte(String t, int taille, int couleur) {
        TextView v = new TextView(this);
        v.setText(t); v.setTextSize(taille); v.setTextColor(couleur); v.setPadding(0, 10, 0, 10);
        return v;
    }
    private void bouton(LinearLayout l, String t, int fond, int encre, View.OnClickListener f) {
        Button v = new Button(this);
        v.setText(t); v.setTextSize(21); v.setAllCaps(false); v.setTextColor(encre); v.setBackgroundColor(fond);
        v.setPadding(40, 28, 40, 28); v.setOnClickListener(f);
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(-1, -2);
        p.setMargins(0, 20, 0, 0);
        l.addView(v, p);
    }
    private void accueil() {
        LinearLayout l = new LinearLayout(this);
        l.setOrientation(LinearLayout.VERTICAL); l.setPadding(70, 50, 70, 50);
        l.addView(texte(nom, 38, SABLE));
        l.addView(texte("Le jeu s'ouvre dans le navigateur du casque. Appuie ensuite sur le bouton VR du jeu. Pour quitter pendant la partie : maintiens B ou Y une seconde.", 20, 0xfff3eefb));
        l.addView(etat = texte("", 17, DOUX));
        bouton(l, "Jouer en ligne (records et multijoueur)", SABLE, 0xff2a1a05, new View.OnClickListener() { public void onClick(View v) { enLigne(); } });
        bouton(l, "Jouer sans internet", 0xff3f3763, Color.WHITE, new View.OnClickListener() { public void onClick(View v) { local(); } });
        bouton(l, "Fermer", 0xff272142, Color.WHITE, new View.OnClickListener() { public void onClick(View v) { arreter(); finish(); } });
        ScrollView s = new ScrollView(this);
        s.setBackgroundColor(FOND); s.addView(l); setContentView(s);
    }
    private void telephone() {
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        vue = new WebView(this);
        vue.setBackgroundColor(FOND);
        WebSettings s = vue.getSettings();
        s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true); s.setMediaPlaybackRequiresUserGesture(false);
        vue.setWebViewClient(new WebViewClient()); vue.setWebChromeClient(new WebChromeClient());
        setContentView(vue);
    }
    private void arreter() { startService(new Intent(this, Serveur.class).setAction("stop")); }
    @Override public void onWindowFocusChanged(boolean f) {
        super.onWindowFocusChanged(f);
        if (f && vue != null) vue.setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
            | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
    }
    @Override protected void onPause() { super.onPause(); if (vue != null) vue.onPause(); }
    @Override protected void onResume() { super.onResume(); if (vue != null) vue.onResume(); }
    @Override public void onBackPressed() { if (vue != null && vue.canGoBack()) vue.goBack(); else super.onBackPressed(); }
    @Override protected void onDestroy() { if (vue != null) { vue.destroy(); arreter(); } super.onDestroy(); }
}
