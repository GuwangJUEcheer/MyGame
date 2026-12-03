package com.mxw.uifl.keyboard
{
   import com.mxw.data.keymap.CocoKeyChange;
   import com.mxw.data.keymap.CocoKeyChangeList;
   import flash.utils.Dictionary;
   
   public class ShortCutFacotry
   {
      
      public function ShortCutFacotry()
      {
         super();
      }
      
      public static function convert2CocoKeyChange(param1:Dictionary) : CocoKeyChangeList
      {
         var _loc3_:CocoKeyChange = null;
         var _loc4_:* = undefined;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:CocoKeyChangeList = new CocoKeyChangeList();
         for(_loc4_ in param1)
         {
            if(param1[_loc4_])
            {
               _loc5_ = int(param1[_loc4_].type);
               _loc6_ = int(param1[_loc4_].action);
               _loc3_ = new CocoKeyChange(_loc4_,_loc5_,_loc6_);
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      public static function createNewKeyMap(param1:Dictionary, param2:Dictionary) : Dictionary
      {
         var _loc3_:* = undefined;
         for(_loc3_ in param2)
         {
            if(param2[_loc3_].type == 0)
            {
               param1[_loc3_] = null;
               delete param1[_loc3_];
            }
            else
            {
               param1[_loc3_] = param2[_loc3_];
            }
         }
         return CocoKeyBindingDecorator.convert2CocokeyBinding(param1);
      }
   }
}

