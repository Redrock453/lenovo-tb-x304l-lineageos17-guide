// Установка заставки (рабочий стол + экран блокировки) через WallpaperManager.
// Сборка (на ПК, нужны JDK и Android SDK build-tools): javac --release 8 -cp android.jar SetWp.java && d8 --lib android.jar --output . SetWp.class
// Запуск на планшете (типовой способ; нужен root):
//   adb push classes.dex /data/local/tmp/
//   adb shell "su -c 'app_process -Djava.class.path=/data/local/tmp/classes.dex /system/bin SetWp /sdcard/Pictures/image.jpg'"
// Необязательные аргументы 2..5: crop left top right bottom.
import android.app.WallpaperManager;
import android.content.Context;
import android.graphics.Rect;
import java.io.FileInputStream;
import java.lang.reflect.Method;

public class SetWp {
    public static void main(String[] args) throws Exception {
        try {
            Class<?> looper = Class.forName("android.os.Looper");
            looper.getMethod("prepareMainLooper").invoke(null);
        } catch (Throwable t) { System.out.println("looper: " + t); }
        Class<?> at = Class.forName("android.app.ActivityThread");
        Object thread = at.getMethod("systemMain").invoke(null);
        Context ctx = (Context) at.getMethod("getSystemContext").invoke(thread);
        WallpaperManager wm = (WallpaperManager) ctx.getSystemService(Context.WALLPAPER_SERVICE);
        if (wm == null) wm = WallpaperManager.getInstance(ctx);
        Rect crop = null;
        if (args.length >= 5) {
            crop = new Rect(Integer.parseInt(args[1]), Integer.parseInt(args[2]), Integer.parseInt(args[3]), Integer.parseInt(args[4]));
        }
        FileInputStream in = new FileInputStream(args[0]);
        int which = WallpaperManager.FLAG_SYSTEM | WallpaperManager.FLAG_LOCK;
        int id = wm.setStream(in, crop, true, which);
        in.close();
        System.out.println("setStream id=" + id + " crop=" + crop);
        System.out.println("systemId=" + wm.getWallpaperId(WallpaperManager.FLAG_SYSTEM) + " lockId=" + wm.getWallpaperId(WallpaperManager.FLAG_LOCK));
        System.exit(0);
    }
}
