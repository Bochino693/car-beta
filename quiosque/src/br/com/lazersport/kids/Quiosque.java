package br.com.lazersport.kids;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.content.pm.PackageManager;
import java.util.Arrays;
import java.util.List;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;

// Modo quiosque ligado/desligado pelas configuracoes do jogo (um APK so).
public class Quiosque extends GodotPlugin {
    public Quiosque(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "LazerQuiosque";
    }

    @Override
    public List<String> getPluginMethods() {
        return Arrays.asList("definir", "e_inicio", "escolher_inicio");
    }

    private ComponentName inicio(Activity a) {
        return new ComponentName(a.getPackageName(), "br.com.lazersport.kids.Inicio");
    }

    // liga: o jogo pode ser a tela inicial da TV Box; desliga: volta a ser um app comum
    public void definir(boolean ligado) {
        Activity a = getActivity();
        if (a == null) {
            return;
        }
        try {
            PackageManager pm = a.getPackageManager();
            int agora = pm.getComponentEnabledSetting(inicio(a));
            boolean esta = agora != 2 && agora != 3 && agora != 4;      // 0 = padrao do manifesto (ligado)
            if (ligado != esta) {
                pm.setComponentEnabledSetting(inicio(a), ligado ? 1 : 2, 1);      // 1 = sem fechar o jogo
            }
            if (!ligado) {
                pm.clearPackagePreferredActivities(a.getPackageName());
            }
        } catch (Exception e) {
        }
    }

    // o jogo ja abre sozinho quando liga a TV Box?
    public boolean e_inicio() {
        Activity a = getActivity();
        return a != null && a.getPackageName().equals(Escolha.inicio_atual(a));
    }

    // mostra a escolha de tela inicial do Android (o operador marca o jogo e "Sempre")
    public void escolher_inicio() {
        final Activity a = getActivity();
        if (a == null) {
            return;
        }
        a.runOnUiThread(new Escolha(a));
    }
}
