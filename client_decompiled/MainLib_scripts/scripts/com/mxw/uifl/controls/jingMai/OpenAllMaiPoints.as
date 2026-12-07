package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   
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
      
      public function OpenAllMaiPoints()
      {
         super();
      }
      
      public static function attach(param1:Sprite) : void
      {
         var panel:Sprite = param1;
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
         button.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            openAll(panel);
         });
         panel.addChild(button as Sprite);
      }
      
      private static function openAll(param1:Sprite) : void
      {
         var _loc2_:int = int(Object(param1).tabBar.selectedIndex);
         API.client.requestMaiExplode(_loc2_ > 0 ? _loc2_ - 1 : ALL_GATES,ALL_POINTS,NO_HELPER_ITEMS);
      }
   }
}

