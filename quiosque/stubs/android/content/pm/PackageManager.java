package android.content.pm;
public abstract class PackageManager {
    public abstract void setComponentEnabledSetting(android.content.ComponentName c, int state, int flags);
    public abstract int getComponentEnabledSetting(android.content.ComponentName c);
    public abstract void clearPackagePreferredActivities(String pkg);
    public abstract ResolveInfo resolveActivity(android.content.Intent i, int flags);
}
