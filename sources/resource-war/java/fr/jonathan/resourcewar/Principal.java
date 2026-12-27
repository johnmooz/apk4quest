package fr.jonathan.resourcewar;
import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.*;
import android.view.*;
import android.webkit.*;
import java.util.Locale;

/** Resource War dans un grand écran du casque : le jeu est contenu dans l'application et s'affiche dans une WebView. */
public class Principal extends Activity {
    private static Serveur serveur;
    private WebView vue;
    private float jx, jy;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        if (serveur == null) {
            final android.content.res.AssetManager a = getApplicationContext().getAssets();
            serveur = new Serveur(new Serveur.Source() {
                public java.io.InputStream ouvrir(String c) throws java.io.IOException { return a.open("jeu" + c, android.content.res.AssetManager.ACCESS_STREAMING); }
            });
        }
        creer();
    }
    private void creer() {
        final String adr = "http://127.0.0.1:" + serveur.port + "/";
        final WebView v = vue = new WebView(this);
        v.setBackgroundColor(0xff05080f);
        v.setFocusable(true); v.setFocusableInTouchMode(true);
        WebSettings s = v.getSettings();
        s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true); s.setDatabaseEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setAllowFileAccess(false); s.setAllowContentAccess(false);
        s.setTextZoom(100); s.setSupportZoom(false); s.setUseWideViewPort(true);
        v.setHapticFeedbackEnabled(false);
        v.addJavascriptInterface(new Pont(), "casqueApp");
        v.setWebChromeClient(new WebChromeClient());
        v.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView w, String u) {
                if (u.startsWith(adr)) return false;
                try { startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(u))); } catch (Exception e) { }
                return true;
            }
            // mémoire du casque épuisée : on relance la page au lieu de fermer l'application
            public boolean onRenderProcessGone(WebView w, RenderProcessGoneDetail d) {
                if (w == vue) { ((ViewGroup) w.getParent()).removeView(w); w.destroy(); vue = null; creer(); }
                return true;
            }
        });
        setContentView(v);
        v.loadUrl(adr + "?casque");
        v.requestFocus();
    }
    private void js(String f) { if (vue != null) vue.evaluateJavascript("window." + f.substring(0, f.indexOf('(')) + "&&" + f, null); }

    private class Pont {
        @JavascriptInterface public void quitter() { runOnUiThread(new Runnable() { public void run() { finish(); } }); }
    }
    /** Joystick d'une manette de jeu (ou des manettes du casque si le système le transmet ainsi). */
    @Override public boolean dispatchGenericMotionEvent(MotionEvent e) {
        if ((e.getSource() & InputDevice.SOURCE_CLASS_JOYSTICK) != 0 && e.getAction() == MotionEvent.ACTION_MOVE) {
            float x = e.getAxisValue(MotionEvent.AXIS_X), y = e.getAxisValue(MotionEvent.AXIS_Y);
            if (Math.abs(x) < .18f && Math.abs(y) < .18f) { x = e.getAxisValue(MotionEvent.AXIS_Z); y = e.getAxisValue(MotionEvent.AXIS_RZ); }
            if (Math.abs(x - jx) > .02f || Math.abs(y - jy) > .02f) { jx = x; jy = y; js(String.format(Locale.US, "casqueStick(%.2f,%.2f)", x, y)); }
            return true;
        }
        return super.dispatchGenericMotionEvent(e);
    }
    @Override public boolean dispatchKeyEvent(KeyEvent e) {
        int k = e.getKeyCode();
        if (k == KeyEvent.KEYCODE_BACK || k == KeyEvent.KEYCODE_BUTTON_B || k == KeyEvent.KEYCODE_BUTTON_Y || k == KeyEvent.KEYCODE_BUTTON_START) {
            if (e.getAction() == KeyEvent.ACTION_UP && !e.isCanceled()) js("casqueRetour()");
            return true;
        }
        return super.dispatchKeyEvent(e);
    }
    @Override public void onBackPressed() { js("casqueRetour()"); }
    @Override protected void onPause() { js("casqueStick(0,0)"); js("casqueDort()"); super.onPause(); }
    @Override protected void onResume() { super.onResume(); js("casqueReveil()"); if (vue != null) vue.requestFocus(); }
    @Override protected void onDestroy() { if (vue != null) { vue.destroy(); vue = null; } super.onDestroy(); }
}
