package com.mxw.uifl.keyboard
{
   import com.mxw.data.keymap.CocoKeyBinding;
   import flash.utils.Dictionary;
   
   public class CocoKeyBindingDecorator extends CocoKeyBinding
   {
      
      public function CocoKeyBindingDecorator(param1:Object)
      {
         super();
         this.action = param1.action;
         this.type = param1.type;
      }
      
      public static function convert2CocokeyBinding(param1:Dictionary) : Dictionary
      {
         var _loc2_:* = undefined;
         for(_loc2_ in param1)
         {
            if(param1[_loc2_])
            {
               param1[_loc2_] = param1[_loc2_];
            }
            else
            {
               delete param1[_loc2_];
            }
         }
         return param1;
      }
   }
}

