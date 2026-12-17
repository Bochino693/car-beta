package br.com.lazersport.kids;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;

// Tela inicial da TV Box (modo quiosque): so abre o jogo e some.
// Fica ligada ou desligada pela opcao QUIOSQUE nas configuracoes do jogo.
public class Inicio extends Activity {
    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        try {
            Intent i = new Intent("android.intent.action.MAIN");
            i.addCategory("android.intent.category.LAUNCHER");
            i.setClassName(getPackageName(), "com.godot.game.GodotApp");
            // nova tarefa + mesma atividade no topo: traz o jogo que ja esta aberto (nunca abre um segundo)
            i.addFlags(0x10000000 | 0x20000000 | 0x00200000);
            startActivity(i);
            overridePendingTransition(0, 0);
        } catch (Exception e) {
        }
        finish();
    }
}
