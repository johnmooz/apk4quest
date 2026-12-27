package fr.jonathan.raccourci;
import android.app.*;
import android.content.*;
import android.content.pm.PackageManager;
import android.os.Bundle;

/** Icône d'un jeu dans la bibliothèque du casque : ouvre directement ce jeu dans l'application « Jeux VR ». */
public class Icone extends Activity {
    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        try {
            String page = getPackageManager().getApplicationInfo(getPackageName(), PackageManager.GET_META_DATA).metaData.getString("jeu.page");
            startActivity(new Intent().setClassName("fr.jonathan.jeuxvr", "fr.jonathan.jeuxvr.Principal").putExtra("jeu", page).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
            finish();
        } catch (Exception e) {
            new AlertDialog.Builder(this).setTitle("Installe d'abord « Jeux VR »").setMessage("Cette icône ouvre un jeu de l'application Jeux VR. Télécharge-la sur johnmooz.github.io/apk4quest")
                .setPositiveButton("Fermer", null).setOnDismissListener(new DialogInterface.OnDismissListener() { public void onDismiss(DialogInterface d) { finish(); } }).show();
        }
    }
}
