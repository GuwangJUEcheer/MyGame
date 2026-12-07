package com.mxw.uifl.controls.equip
{
   public class MythTabRemover
   {
      
      private static const MYTH_TABS:Array = ["神话属性锻造","神话重置"];
      
      public function MythTabRemover()
      {
         super();
      }
      
      public static function remove(param1:Array, param2:Array) : void
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         for each(_loc3_ in MYTH_TABS)
         {
            _loc4_ = param1.indexOf(_loc3_);
            if(_loc4_ >= 0)
            {
               param1.splice(_loc4_,1);
               param2.splice(_loc4_,1);
            }
         }
      }
   }
}

