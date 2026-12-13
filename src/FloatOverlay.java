import java.lang.reflect.*;
import java.util.List;

/** Root app_process helper. AZF3 only; avoids shell CLI's integer-only validator. */
public class FloatOverlay {
  static Object call(Object obj, String name, Class<?>[] types, Object... args) throws Exception {
    return obj.getClass().getMethod(name, types).invoke(obj, args);
  }
  public static void main(String[] args) {
    try { run(args); }
    catch (Throwable failure) { failure.printStackTrace(System.err); System.exit(1); }
  }
  static void run(String[] args) throws Exception {
    Class<?> vm = Class.forName("dalvik.system.VMRuntime");
    Object runtime = vm.getDeclaredMethod("getRuntime").invoke(null);
    vm.getDeclaredMethod("setHiddenApiExemptions", String[].class).invoke(runtime, (Object)new String[]{"L"});
    if(args.length < 2 || !args[1].matches("GxrBoundary[A-Za-z0-9]+")) throw new IllegalArgumentException("bad overlay name");
    String name=args[1];
    Class<?> builder=Class.forName("android.content.om.OverlayManagerTransaction$Builder");
    Object transaction=builder.getConstructor().newInstance();
    if(args[0].equals("register")) {
      if(args.length!=3) throw new IllegalArgumentException("float bits required");
      int bits=(int)Long.parseLong(args[2],16);
      float radius=Float.intBitsToFloat(bits);
      if(Float.isNaN(radius) || radius<0.5f || radius>10f) throw new IllegalArgumentException("radius out of range");
      Class<?> fabBuilder=Class.forName("android.content.om.FabricatedOverlay$Builder");
      Object fb=fabBuilder.getConstructor(String.class,String.class,String.class).newInstance("com.android.shell",name,"com.android.systemui");
      fabBuilder.getMethod("setResourceValue",String.class,int.class,int.class).invoke(fb,"com.android.systemui:dimen/config_largeBoundaryRadius",16,bits);
      Object overlay=fabBuilder.getMethod("build").invoke(fb);
      Field f=overlay.getClass().getDeclaredField("mOverlay"); f.setAccessible(true);
      Object internal=f.get(overlay);
      Object entries=internal.getClass().getField("entries").get(internal);
      Object entry=((List<?>)entries).get(0);
      entry.getClass().getField("dataType").setInt(entry,4);
      builder.getMethod("registerFabricatedOverlay",Class.forName("android.content.om.FabricatedOverlay")).invoke(transaction,overlay);
    } else if(args[0].equals("clear")) {
      Class<?> identifier=Class.forName("android.content.om.OverlayIdentifier");
      Object id=identifier.getConstructor(String.class,String.class).newInstance("com.android.shell",name);
      builder.getMethod("unregisterFabricatedOverlay",identifier).invoke(transaction,id);
    } else throw new IllegalArgumentException("register or clear required");
    Class<?> sm=Class.forName("android.os.ServiceManager"), binder=Class.forName("android.os.IBinder");
    Object service=sm.getMethod("getService",String.class).invoke(null,"overlay");
    Class<?> stub=Class.forName("android.content.om.IOverlayManager$Stub");
    Object om=stub.getMethod("asInterface",binder).invoke(null,service);
    Class<?> tx=Class.forName("android.content.om.OverlayManagerTransaction");
    Class.forName("android.content.om.IOverlayManager").getMethod("commit",tx).invoke(om,builder.getMethod("build").invoke(transaction));
    System.out.println("OK "+args[0]);
  }
}
