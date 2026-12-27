package fr.jonathan.jeuxvr;
import android.app.*;
import android.content.*;
import android.content.pm.*;
import android.graphics.Color;
import android.net.Uri;
import android.os.*;
import android.view.*;
import android.webkit.*;
import android.widget.*;
import java.io.*;
import java.net.*;

/** Une seule application pour tous les petits jeux VR.
 *  Affiche le menu (menu/index.html) puis ouvre le jeu choisi dans le navigateur du casque, seul capable d'afficher
 *  la réalité virtuelle d'une page web. Avec internet : la page en ligne (records, réseau) ; sinon la copie contenue ici.
 *  Une icône de jeu ajoutée au casque est une mini-application (voir raccourci/) qui rappelle celle-ci avec « jeu ». */
public class Principal extends Activity {
    private static final String NAV = "com.oculus.browser", SITE = "https://johnmooz.github.io/news/", LOCAL = "http://localhost:" + Serveur.PORT;
    private static final String FINI = "fr.jonathan.jeuxvr.ICONE";
    private final Handler h = new Handler();
    private WebView vue;
    private volatile boolean enLigne;
    private String attendu; // jeu demandé par une icône

    private final BroadcastReceiver suite = new BroadcastReceiver() { @Override public void onReceive(Context c, Intent i) { installation(i); } };

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        registerReceiver(suite, new IntentFilter(FINI));
        startService(new Intent(this, Serveur.class));
        FrameLayout f = new FrameLayout(this);
        f.setBackgroundColor(0xff1b1730);
        TextView t = new TextView(this);
        t.setText("Jeux VR"); t.setTextSize(34); t.setTextColor(0xfff2b566); t.setGravity(Gravity.CENTER);
        f.addView(t, new FrameLayout.LayoutParams(-1, -1));
        setContentView(f);
        try {
            vue = new WebView(this);
            vue.setBackgroundColor(Color.TRANSPARENT);
            WebSettings s = vue.getSettings();
            s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true); s.setAllowFileAccess(false);
            vue.setWebChromeClient(new WebChromeClient());
            vue.setWebViewClient(new WebViewClient() { // le menu ne quitte jamais l'application
                @Override public boolean shouldOverrideUrlLoading(WebView v, String u) { return !u.startsWith(LOCAL + "/menu/"); }
            });
            vue.addJavascriptInterface(new Appli(), "Appli");
            f.addView(vue, new FrameLayout.LayoutParams(-1, -1));
        } catch (RuntimeException e) { vue = null; } // pas d'affichage web : le menu s'ouvrira dans le navigateur
        attendu = b == null ? demande(getIntent()) : null;
        tester(new Runnable() { public void run() { pret(0); } });
    }
    @Override protected void onNewIntent(Intent i) {
        super.onNewIntent(i);
        setIntent(i);
        String j = demande(i);
        if (j != null) jouer(j);
    }
    /** Nom de page reçu d'une icône : accepté seulement si ce jeu est dans l'application. */
    private String demande(Intent i) {
        String j = null;
        try { j = i == null ? null : i.getStringExtra("jeu"); } catch (RuntimeException e) { }
        return connu(j) ? j : null;
    }
    private boolean connu(String j) {
        if (j == null || !j.matches("[A-Za-z0-9_-]+\\.html")) return false;
        try { getAssets().open("jeu/" + j).close(); return true; } catch (IOException e) { return false; }
    }
    private void pret(final int n) {
        if (isFinishing()) return;
        if (!Serveur.pret) {
            if (n < 60) h.postDelayed(new Runnable() { public void run() { pret(n + 1); } }, 100);
            else dire("Le menu n'a pas pu démarrer. Ferme l'application puis relance-la.");
            return;
        }
        if (vue != null) vue.loadUrl(LOCAL + "/menu/");
        else if (attendu == null) ouvrir(LOCAL + "/menu/");
        if (attendu != null) { String j = attendu; attendu = null; lancer(j); }
    }
    /** Vérifie que le site des jeux répond, puis continue. */
    private void tester(final Runnable apres) {
        new Thread(new Runnable() { public void run() {
            boolean ok = false;
            try {
                HttpURLConnection c = (HttpURLConnection) new URL(SITE + "quitter-vr.js").openConnection();
                c.setRequestMethod("HEAD"); c.setConnectTimeout(3000); c.setReadTimeout(3000);
                ok = c.getResponseCode() == 200 && c.getURL().getHost().equals("johnmooz.github.io");
                c.disconnect();
            } catch (Exception e) { }
            enLigne = ok;
            h.post(new Runnable() { public void run() { if (!isFinishing()) { script("window.connexion&&connexion(" + enLigne + ")"); apres.run(); } } });
        } }).start();
    }
    private void jouer(final String j) { tester(new Runnable() { public void run() { lancer(j); } }); }
    private void lancer(String j) {
        if (!enLigne) startService(new Intent(this, Serveur.class));
        ouvrir((enLigne ? SITE : LOCAL + "/") + j + "?menu-vr=1");
    }
    private void ouvrir(String adr) {
        Intent i = new Intent(Intent.ACTION_VIEW, Uri.parse(adr)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try { startActivity(new Intent(i).setPackage(NAV)); }
        catch (ActivityNotFoundException e) {
            try { startActivity(i); } catch (ActivityNotFoundException x) { dire("Aucun navigateur trouvé."); }
        }
    }
    private void dire(String t) { Toast.makeText(this, t, Toast.LENGTH_LONG).show(); }
    private void script(String s) { if (vue != null) vue.evaluateJavascript(s, null); }

    /** Ce que le menu peut demander à l'application. */
    private class Appli {
        @JavascriptInterface public boolean enLigne() { return enLigne; }
        @JavascriptInterface public void jouer(final String j) { h.post(new Runnable() { public void run() { if (connu(j)) Principal.this.jouer(j); } }); }
        @JavascriptInterface public boolean iconePresente(String id) {
            if (!id.matches("[a-z0-9]+")) return false;
            try { return getPackageManager().getPackageInfo("fr.jonathan.jeux." + id, 0).versionCode >= 3; } catch (PackageManager.NameNotFoundException e) { return false; }
        }
        @JavascriptInterface public void ajouterIcone(final String id) { if (id.matches("[a-z0-9]+")) new Thread(new Runnable() { public void run() { installer(id); } }).start(); }
        @JavascriptInterface public void quitter() { h.post(new Runnable() { public void run() {
            startService(new Intent(Principal.this, Serveur.class).setAction("stop"));
            finishAndRemoveTask();
        } }); }
    }

    /* ---------- icônes : installe la mini-application du jeu, avec l'accord du joueur ---------- */
    private void installer(String id) {
        try {
            PackageInstaller p = getPackageManager().getPackageInstaller();
            PackageInstaller.SessionParams r = new PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL);
            r.setAppPackageName("fr.jonathan.jeux." + id);
            int n = p.createSession(r);
            PackageInstaller.Session s = p.openSession(n);
            InputStream e = getAssets().open("icones/" + id + ".apk");
            OutputStream o = s.openWrite("icone", 0, -1);
            byte[] b = new byte[65536];
            int k;
            while ((k = e.read(b)) > 0) o.write(b, 0, k);
            s.fsync(o); o.close(); e.close();
            Intent i = new Intent(FINI).setPackage(getPackageName()).putExtra("id", id);
            s.commit(PendingIntent.getBroadcast(this, n, i, PendingIntent.FLAG_UPDATE_CURRENT).getIntentSender());
            s.close();
        } catch (final Exception e) { h.post(new Runnable() { public void run() { finie("", "L’icône n’a pas pu être ajoutée."); } }); }
    }
    private void installation(Intent i) {
        String id = i.getStringExtra("id");
        int etat = i.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE);
        if (etat == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            Intent accord = i.getParcelableExtra(Intent.EXTRA_INTENT);
            try { startActivity(accord); } catch (RuntimeException e) { finie(id, "Le casque ne permet pas d’ajouter l’icône d’ici. Installe le raccourci depuis un ordinateur : il est sur la page apk4quest."); }
        } else if (etat == PackageInstaller.STATUS_SUCCESS) finie(id, "Icône ajoutée. Elle est dans la bibliothèque du casque, rubrique « Sources inconnues ».");
        else if (etat == PackageInstaller.STATUS_FAILURE_ABORTED) finie(id, "Icône non ajoutée. Si le casque l’a bloquée, autorise « Jeux VR » à installer des applications, puis recommence.");
        else finie(id, "Le casque a refusé l’icône. Tu peux installer le raccourci depuis un ordinateur : il est sur la page apk4quest.");
    }
    private void finie(String id, String m) { script("window.iconeFinie&&iconeFinie('" + (id == null ? "" : id.replaceAll("[^a-z0-9]", "")) + "','" + m.replace("'", "\\'") + "')"); }

    @Override protected void onResume() { super.onResume(); if (vue != null) vue.onResume(); }
    @Override protected void onDestroy() { unregisterReceiver(suite); if (vue != null) vue.destroy(); super.onDestroy(); }
}
