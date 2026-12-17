package org.godotengine.godot.plugin;
public abstract class GodotPlugin {
    public GodotPlugin(org.godotengine.godot.Godot g) {}
    protected android.app.Activity getActivity() { return null; }
    public abstract String getPluginName();
    public java.util.List<String> getPluginMethods() { return null; }
}
