package android.content;
public abstract class Context {
    public abstract android.content.pm.PackageManager getPackageManager();
    public abstract String getPackageName();
    public abstract void startActivity(Intent i);
}
