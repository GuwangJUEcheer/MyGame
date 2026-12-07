package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;

   /** The 八门 panel's 一键开启 button: on a gate's tab it opens that gate's points in order, on the overview tab every gate's; the server takes each point's 查克拉精华. */
   public class OpenAllMaiPoints
   {

      private static const LABEL:String = "一键开启";

      private static const BUTTON_CLASS:String = "MButtonF";

      private static const OTHER_PLAYER_WINDOW:String = "CharOtherJinmaiWindow";

      private static const BUTTON_X:int = 11;

      private static const BUTTON_Y:int = 245;

      private static const ALL_POINTS:int = -1;

      private static const ALL_GATES:int = -1;

      private static const NO_HELPER_ITEMS:int = 0;

      public static function attach(panel:Sprite) : void
      {
         var buttonClass:Class = null;
         var button:Object = null;
         if(getQualifiedClassName(panel.parent).indexOf(OTHER_PLAYER_WINDOW) >= 0)
         {
            return;
         }
         buttonClass = getDefinitionByName(BUTTON_CLASS) as Class;
         button = new buttonClass();
         button.text = LABEL;
         button.x = BUTTON_X;
         button.y = BUTTON_Y;
         button.addEventListener(MouseEvent.CLICK,function(event:MouseEvent):void
         {
            openAll(panel);
         });
         panel.addChild(button as Sprite);
      }

      private static function openAll(panel:Sprite) : void
      {
         var tab:int = int(Object(panel).tabBar.selectedIndex);
         API.client.requestMaiExplode(tab > 0 ? tab - 1 : ALL_GATES,ALL_POINTS,NO_HELPER_ITEMS);
      }
   }
}
