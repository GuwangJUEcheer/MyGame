package com.mxw.uifl.controls.char
{
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   
   public class CharCombatExtraAttrWindow extends UIWindow
   {
      
      private static var _instance:CharCombatExtraAttrWindow;
      
      private var pane:CharCombatExtraAttrPane;
      
      public function CharCombatExtraAttrWindow()
      {
         super(184,290,true);
         this.init();
      }
      
      public static function show(param1:Object, param2:Number, param3:Number) : void
      {
         if(!_instance)
         {
            _instance = new CharCombatExtraAttrWindow();
         }
         _instance.setData(param1);
         _instance.x = param2;
         _instance.y = param3;
         PopUpMananger.showWindow(_instance,false);
      }
      
      private function init() : void
      {
         title = "战斗属性";
         this.pane = new CharCombatExtraAttrPane();
         this.pane.x = 14;
         this.pane.y = 40;
         addChild(this.pane);
      }
      
      public function setData(param1:Object) : void
      {
         this.pane.setData(param1);
      }
   }
}

