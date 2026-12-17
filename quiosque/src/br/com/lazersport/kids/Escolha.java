package br.com.lazersport.kids;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.ResolveInfo;

// abre a escolha de tela inicial do Android (roda na linha da interface)
class Escolha implements Runnable {
    private final Activity a;

    Escolha(Activity a) {
        this.a = a;
    }

    static String inicio_atual(Activity a) {
        try {
            Intent home = new Intent("android.intent.action.MAIN");
            home.addCategory("android.intent.category.HOME");
            ResolveInfo ri = a.getPackageManager().resolveActivity(home, 0x00010000);
            if (ri != null && ri.activityInfo != null && ri.activityInfo.packageName != null) {
                return ri.activityInfo.packageName;
            }
        } catch (Exception e) {
        }
        return "";
    }

    @Override
    public void run() {
        try {
            String atual = inicio_atual(a);
            if (a.getPackageName().equals(atual)) {
                return;
            }
            if (atual.length() == 0 || "android".equals(atual)) {      // ninguem fixo ainda: o Android pergunta
                Intent home = new Intent("android.intent.action.MAIN");
                home.addCategory("android.intent.category.HOME");
                home.addFlags(0x10000000);
                a.startActivity(home);
            } else {      // outra tela inicial esta fixa: abre a escolha de tela inicial
                Intent s = new Intent("android.settings.HOME_SETTINGS");
                s.addFlags(0x10000000);
                a.startActivity(s);
            }
        } catch (Exception e) {
        }
    }
}
