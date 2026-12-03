package
{
   import com.mxw.net.client.handlers.channel.ByakuganProcessor;
   import com.mxw.uifl.controls.byakugan.ByakuganManager;
   import com.mxw.uifl.controls.byakugan.ByakuganPanel;
   import flash.display.Sprite;
   
   public class ByakuganModule extends Sprite
   {
      
      public static const CLASSES:Array = [ByakuganProcessor,ByakuganManager,ByakuganPanel];
      
      public function ByakuganModule()
      {
         super();
      }
   }
}

