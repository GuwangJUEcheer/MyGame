package
{
   import com.mxw.net.client.handlers.channel.SageProcessor;
   import com.mxw.uifl.controls.sage.SageButton;
   import com.mxw.uifl.controls.sage.SageManager;
   import com.mxw.uifl.controls.sage.SagePanel;
   import flash.display.Sprite;
   
   public class SageModule extends Sprite
   {
      
      public static const CLASSES:Array = [SageProcessor,SageManager,SageButton,SagePanel];
      
      public function SageModule()
      {
         super();
      }
   }
}

